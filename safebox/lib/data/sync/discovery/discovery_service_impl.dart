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

  final List<RawDatagramSocket> _sockets = [];
  final List<StreamSubscription<RawSocketEvent>> _subscriptions = [];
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

    final interfaces = await NetworkInterface.list(
      type: InternetAddressType.IPv4,
      includeLoopback: false,
      includeLinkLocal: false,
    );

    final group = InternetAddress(SyncProtocol.multicastGroup);
    final StringBuffer ipLog = StringBuffer('Discovery bound to interfaces:');
    var boundCount = 0;

    for (final iface in interfaces) {
      for (final addr in iface.addresses) {
        if (addr.isLoopback) continue;
        // Пропускаем виртуальные сети (VirtualBox/VMware)
        if (addr.address.startsWith('192.168.56.')) continue;

        final RawDatagramSocket socket;
        try {
          // БИНД НА КОНКРЕТНЫЙ IP, а не на anyIPv4.
          // Это решает проблему маршрутизации на Android и баг индексов на Windows.
          socket = await RawDatagramSocket.bind(
            addr,
            SyncProtocol.discoveryPort,
            reuseAddress: true,
            reusePort: false,
          );
        } catch (e) {
          AppLogger.debug('Bind failed on ${addr.address}: $e');
          continue;
        }

        socket.broadcastEnabled = true;
        socket.multicastHops = 1;
        socket.multicastLoopback = true;

        try {
          // joinMulticast БЕЗ указания iface.
          // Сокет сам использует свой забинженный IP для IGMP-запроса.
          socket.joinMulticast(group);
          ipLog.write(' [${iface.name}: ${addr.address}]');
          boundCount++;

          _sockets.add(socket);
          _subscriptions.add(
            socket.listen(
              (event) => _onEvent(socket, event),
              onError: (Object e) => AppLogger.debug(
                'Discovery socket error on ${addr.address} (${e.runtimeType})',
              ),
              cancelOnError: false,
            ),
          );
        } catch (e) {
          AppLogger.warning('Multicast join failed on ${addr.address}: $e');
          socket.close();
        }
      }
    }

    if (boundCount == 0) {
      await _multicastLock.release();
      AppLogger.error('Discovery bind failed on all interfaces');
      throw const SyncNetworkException();
    }

    AppLogger.info(ipLog.toString());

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

    for (final sub in _subscriptions) {
      await sub.cancel();
    }
    _subscriptions.clear();

    for (final socket in _sockets) {
      try {
        socket.close();
      } catch (_) {}
    }
    _sockets.clear();

    _entries.clear();
    _running = false;
    await _multicastLock.release();
    _emit();
  }

  Future<void> dispose() async {
    await stop();
    await _controller.close();
  }

  void _onEvent(RawDatagramSocket socket, RawSocketEvent event) {
    if (event != RawSocketEvent.read) return;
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

      _upsert(dto, datagram.address.address);
    } catch (_) {
      // Мусор в multicast-группе — молча игнорируем.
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
    final identity = _identity;
    final port = _port();

    if (_sockets.isEmpty || identity == null) return;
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

    // Отправляем анонс через ВСЕ активные интерфейсы
    for (final socket in _sockets) {
      try {
        socket.send(
          payload,
          InternetAddress(SyncProtocol.multicastGroup),
          SyncProtocol.discoveryPort,
        );
      } catch (_) {}
      try {
        socket.send(
          payload,
          InternetAddress(SyncProtocol.broadcastAddress),
          SyncProtocol.discoveryPort,
        );
      } catch (_) {}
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
