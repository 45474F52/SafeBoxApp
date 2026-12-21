import 'dart:async';

import 'package:safebox/core/crypto/sync_crypto.dart';
import 'package:safebox/data/sync/transport/sync_protocol.dart';
import 'package:safebox/domain/entities/device_icon.dart';
import 'package:safebox/domain/entities/pairing_request.dart';
import 'package:safebox/domain/entities/paired_device.dart';

enum SyncSessionState { pending, paired, rejected, expired }

/// Внутреннее состояние канала. Мутабельно намеренно: это транспорт,
/// не entity. Ключ — внутри [SyncSession], байты наружу не отдаются.
final class SyncSessionRecord {
  SyncSessionRecord({
    required this.sessionId,
    required this.fingerprint,
    required this.alias,
    required this.ip,
    required this.port,
    required this.remotePublicKeyBase64,
    required this.channel,
    required this.role,
    required this.expiresAt,
    required this.deviceIcon,
  });

  final String sessionId;
  final String fingerprint;
  final String alias;
  final String ip;
  final int port;
  final String remotePublicKeyBase64;
  final SyncSession channel;
  final PairingRole role;

  /// Иконка пира из pair-обмена (auto = пир старой версии / поле отсутствует).
  final DeviceIcon deviceIcon;

  final Completer<SyncSessionState> completion = Completer<SyncSessionState>();

  SyncSessionState state = SyncSessionState.pending;
  DateTime expiresAt;
  DateTime? terminatedAt;
  bool localApproved = false;
  bool remoteApproved = false;
  bool requiresApproval = true;
  int sasAttempts = 0;

  PairingRequest toRequest() => PairingRequest(
    sessionId: sessionId,
    alias: alias,
    fingerprint: fingerprint,
    ip: ip,
    port: port,
    sas: channel.sas,
    role: role,
    requiresApproval: requiresApproval,
    expiresAt: expiresAt,
  );

  PairedDevice toDevice({DateTime? pairedAt}) => PairedDevice(
    fingerprint: fingerprint,
    alias: alias,
    publicKeyBase64: remotePublicKeyBase64,
    pairedAt: pairedAt ?? DateTime.now(),
    lastSeenAt: DateTime.now(),
    deviceIcon: deviceIcon,
  );

  void completeOnce(SyncSessionState state) {
    if (!completion.isCompleted) completion.complete(state);
  }
}

/// Реестр сессионных каналов процесса (клиентские и серверные роли).
final class SyncSessionRegistry {
  final Map<String, SyncSessionRecord> _records = {};

  void put(SyncSessionRecord record) {
    sweep();
    _records[record.sessionId] = record;
  }

  SyncSessionRecord? byId(String sessionId) {
    sweep();
    return _records[sessionId];
  }

  SyncSessionRecord? confirmedByFingerprint(String fingerprint) {
    sweep();
    for (final record in _records.values) {
      if (record.state == SyncSessionState.paired &&
          record.fingerprint == fingerprint) {
        return record;
      }
    }
    return null;
  }

  List<SyncSessionRecord> pending() {
    sweep();
    return _records.values
        .where((r) => r.state == SyncSessionState.pending)
        .toList(growable: false);
  }

  int get pendingCount => pending().length;

  void drop(String sessionId) {
    final record = _records.remove(sessionId);
    if (record == null) return;
    record.channel.destroy();
    record.completeOnce(SyncSessionState.expired);
  }

  void dropByFingerprint(String fingerprint) {
    for (final record in _records.values.toList(growable: false)) {
      if (record.fingerprint == fingerprint) drop(record.sessionId);
    }
  }

  /// TTL: pending 60 с → ключи уничтожаются; tombstone 30 с → удаляется.
  void sweep() {
    final now = DateTime.now();
    for (final record in _records.values.toList(growable: false)) {
      if (record.state == SyncSessionState.pending &&
          now.isAfter(record.expiresAt)) {
        record.state = SyncSessionState.expired;
        record.terminatedAt = now;
        record.channel.destroy();
        record.completeOnce(SyncSessionState.expired);
        continue;
      }
      final terminatedAt = record.terminatedAt;
      if (terminatedAt != null &&
          record.state != SyncSessionState.paired &&
          now.difference(terminatedAt) > SyncProtocol.tombstoneTtl) {
        _records.remove(record.sessionId);
      }
    }
  }

  Future<void> destroyAll() async {
    for (final record in _records.values) {
      record.channel.destroy();
      record.completeOnce(SyncSessionState.expired);
    }
    _records.clear();
  }
}
