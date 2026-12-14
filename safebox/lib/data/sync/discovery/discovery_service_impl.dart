import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:safebox/core/crypto/sync_crypto.dart';
import 'package:safebox/core/error/sync_exception.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/core/platform/multicast_lock.dart';
import 'package:safebox/data/mappers/sync_protocol_dto.dart';
import 'package:safebox/data/sync/transport/sync_protocol.dart';
import 'package:safebox/domain/entities/peer.dart';
import 'package:safebox/domain/repositories/paired_devices_repository.dart';
import 'package:safebox/domain/sync/discovery_service.dart';

/// UDP multicast 224.0.0.167:53317 + limited-broadcast fallback.
/// Анонс каждые 3 с, пир без пакетов 10 с — удаляется.
/// Свой пакет фильтруется по fingerprint (не по IP: два инстанса на хосте).
final class DiscoveryServiceImpl implements DiscoveryService {
  DiscoveryServiceImpl({
    required SyncCrypto crypto,
    required PairedDevicesRepository paired,
    required String Function() alias,
    required int Function() port,
    MulticastLock? multicastLock,
  }) : _crypto = crypto,
       _paired = paired,
       _alias = alias,
       _port = port,
       _multicastLock = multicastLock ?? MulticastLock() {
    _controller.onListen = _emitForce;
  }

  final SyncCrypto _crypto;
  final PairedDevicesRepository _paired;
  final String Function() _alias;
  final int Function() _port;
  final MulticastLock _multicastLock;

  final _controller = StreamController<List<Peer>>.broadcast();
  final _entries = <String, _PeerEntry>{};

  RawDatagramSocket? _socket;
  StreamSubscription<RawSocketEvent>? _subscription;
  Timer? _announceTimer;
  Timer? _sweepTimer;
  SyncIdentity? _identity;
  bool _running = false;
  List<Peer>? _last;
  Future<void> _emitChain = Future<void>.value();

  @override
  Stream<List<Peer>> get peers => _controller.stream;

  @override
  Future<void> start() async {
    if (_running) return;
    _identity = await _crypto.identity();
    await _multicastLock.acquire();

    final RawDatagramSocket socket;
    try {
      socket = await RawDatagramSocket.bind(
        InternetAddress.anyIPv4,
        SyncProtocol.discoveryPort,
        reuseAddress: true,
        reusePort: false,
      );
    } on SocketException catch (e) {
      await _multicastLock.release();
      AppLogger.error('Discovery bind failed (${e.osError?.errorCode})');
      throw const SyncNetworkException();
    }

    socket.broadcastEnabled = true;
    socket.multicastHops = 4;
    socket.multicastLoopback = true;

    final interfaces = await NetworkInterface.list(
      type: InternetAddressType.IPv4,
      includeLoopback: false,
      includeLinkLocal: false,
    );

    // Диагностика: логируем все активные IPv4 интерфейсы для понимания топологии
    final StringBuffer ipLog = StringBuffer('Active IPv4 interfaces:');
    for (final iface in interfaces) {
      for (final addr in iface.addresses) {
        ipLog.write(' [${iface.name}: ${addr.address}]');
      }
    }
    AppLogger.info(ipLog.toString());

    final group = InternetAddress(SyncProtocol.multicastGroup);
    try {
      socket.joinMulticast(group);
      AppLogger.debug('Joined default multicast ${group.address}');
    } catch (e) {
      AppLogger.warning('Discovery: default join failed (${e.runtimeType})');
    }

    for (final iface in interfaces) {
      try {
        socket.joinMulticast(group, iface);
        AppLogger.debug('Joined multicast on ${iface.name}');
      } catch (_) {
        // Интерфейс без поддержки multicast (некоторые VPN/loopback) — пропускаем.
      }
    }

    _socket = socket;
    _subscription = socket.listen(
      _onEvent,
      onError: (Object e) =>
          AppLogger.warning('Discovery socket error (${e.runtimeType})'),
      cancelOnError: false,
    );
    _announceTimer = Timer.periodic(
      SyncProtocol.announceInterval,
      (_) => _announce(),
    );
    _sweepTimer = Timer.periodic(SyncProtocol.sweepInterval, (_) => _sweep());
    _running = true;

    _announce();
    _emit();
    AppLogger.info('Discovery started on port ${SyncProtocol.discoveryPort}');
  }

  @override
  Future<void> stop() async {
    _announceTimer?.cancel();
    _announceTimer = null;
    _sweepTimer?.cancel();
    _sweepTimer = null;
    await _subscription?.cancel();
    _subscription = null;
    try {
      _socket?.close();
    } catch (_) {
      // best effort
    }
    _socket = null;
    _entries.clear();
    _running = false;
    await _multicastLock.release();
    _emit();
  }

  /// Для ref.onDispose: закрывает контроллер.
  Future<void> dispose() async {
    await stop();
    await _controller.close();
  }

  void _onEvent(RawSocketEvent event) {
    if (event != RawSocketEvent.read) return;

    final socket = _socket;
    if (socket == null) return;

    for (Datagram? d = socket.receive(); d != null; d = socket.receive()) {
      if (d.data.length > SyncProtocol.maxDatagramBytes) continue;
      _handleDatagram(d);
    }
  }

  void _handleDatagram(Datagram datagram) {
    try {
      final dto = DiscoveryAnnouncementDto.fromJson(
        syncJsonMap(jsonDecode(utf8.decode(datagram.data))),
      );

      final self = _identity;
      if (self == null) return;

      if (dto.fingerprint == self.fingerprint) return;
      if (!SyncProtocol.isValidFingerprint(dto.fingerprint)) return;
      if (!SyncProtocol.isValidPort(dto.port)) return;
      if (!dto.version.startsWith('1.')) return;
      // AppLogger.debug('Discovery rx: ${datagram.address.address}:${dto.port}');
      _upsert(dto, datagram.address.address);
    } catch (_) {
      // Мусор в multicast-группе — молча игнорируем, не логируем содержимое.
    }
  }

  void _upsert(DiscoveryAnnouncementDto dto, String ip) {
    final existing = _entries[dto.fingerprint];
    if (existing == null && _entries.length >= SyncProtocol.maxPeers) return;

    final alias = SyncProtocol.sanitizeAlias(dto.alias);
    final changed =
        existing == null ||
        existing.alias != alias ||
        existing.ip != ip ||
        existing.port != dto.port;

    _entries[dto.fingerprint] = _PeerEntry(
      alias: alias,
      ip: ip,
      port: dto.port,
      fingerprint: dto.fingerprint,
      lastSeen: DateTime.now(),
    );
    if (changed) _emit();
  }

  void _sweep() {
    final now = DateTime.now();
    final dead = <String>[];

    _entries.forEach((key, entry) {
      if (now.difference(entry.lastSeen) > SyncProtocol.peerTimeout) {
        dead.add(key);
      }
    });

    for (final key in dead) {
      _entries.remove(key);
    }

    _emit();
  }

  void _announce() {
    final socket = _socket;
    final identity = _identity;
    final port = _port();

    if (socket == null || identity == null) return;
    if (!SyncProtocol.isValidPort(port)) return;

    final payload = utf8.encode(
      jsonEncode(
        DiscoveryAnnouncementDto(
          alias: SyncProtocol.sanitizeAlias(_alias()),
          version: SyncProtocol.version,
          port: port,
          fingerprint: identity.fingerprint,
        ).toJson(),
      ),
    );

    try {
      socket.send(
        payload,
        InternetAddress(SyncProtocol.multicastGroup),
        SyncProtocol.discoveryPort,
      );
    } catch (_) {
      // Интерфейс мог уйти.
    }
    try {
      socket.send(
        payload,
        InternetAddress(SyncProtocol.broadcastAddress),
        SyncProtocol.discoveryPort,
      );
    } catch (_) {
      // Broadcast запрещён в сети — multicast остаётся.
    }
  }

  void _emit() {
    _emitChain = _emitChain.then((_) => _publish()).catchError((Object e) {
      AppLogger.warning('Discovery publish failed (${e.runtimeType})');
    });
  }

  void _emitForce() {
    _emitChain = _emitChain
        .then((_) => _publish(force: true))
        .catchError(
          (Object e) =>
              AppLogger.warning('Discovery publish failed (${e.runtimeType})'),
        );
  }

  Future<void> _publish({bool force = false}) async {
    if (_controller.isClosed) return;
    var trusted = const <String>{};
    try {
      trusted = (await _paired.getAll()).map((d) => d.fingerprint).toSet();
    } on SyncException catch (e) {
      AppLogger.warning(
        'Discovery: trusted list unavailable (${e.runtimeType})',
      );
    }
    final list =
        _entries.values
            .map(
              (e) => Peer(
                alias: e.alias,
                ip: e.ip,
                port: e.port,
                fingerprint: e.fingerprint,
                isPaired: trusted.contains(e.fingerprint),
              ),
            )
            .toList()
          ..sort((a, b) => a.alias.compareTo(b.alias));
    if (!force && _samePeers(list, _last)) return;
    _last = list;
    _controller.add(list);
  }

  bool _samePeers(List<Peer>? a, List<Peer>? b) {
    if (a == null || b == null) return false;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

/// Внутреннее мутабельное состояние транспорта (не модель предметной области).
final class _PeerEntry {
  _PeerEntry({
    required this.alias,
    required this.ip,
    required this.port,
    required this.fingerprint,
    required this.lastSeen,
  });

  final String alias;
  final String ip;
  final int port;
  final String fingerprint;
  final DateTime lastSeen;
}
