import 'package:safebox/core/crypto/sync_secure_channel.dart';
import 'package:safebox/domain/sync/entities/device.dart';
import 'package:safebox/domain/sync/entities/sync_decision.dart';
import 'package:uuid/uuid.dart';

final class SyncSession {
  SyncSession._({
    required this.token,
    required this.decision,
    required this.createdAt,
    required this.expiresAt,
    required this.secureChannel,
    required this.sasCode,
    this.remoteDevice,
  });

  final String token;
  final SyncDecision decision;
  final DateTime createdAt;
  final DateTime expiresAt;
  final SyncSecureChannel secureChannel;
  final String sasCode;
  final Device? remoteDevice;

  bool get isExpired => DateTime.now().isAfter(expiresAt);

  factory SyncSession.create({
    required SyncDecision decision,
    required SyncSecureChannel secureChannel,
    required String sasCode,
    Device? remoteDevice,
    Duration ttl = const Duration(minutes: 5),
  }) {
    final now = DateTime.now();

    return SyncSession._(
      token: const Uuid().v4(),
      decision: decision,
      createdAt: now,
      expiresAt: now.add(ttl),
      secureChannel: secureChannel,
      sasCode: sasCode,
      remoteDevice: remoteDevice,
    );
  }
}

final class SyncSessionStore {
  final Map<String, SyncSession> _sessions = {};

  void add(SyncSession session) {
    removeExpired();
    _sessions[session.token] = session;
  }

  SyncSession? find(String token) {
    removeExpired();

    final session = _sessions[token];
    if (session == null || session.isExpired) return null;

    return session;
  }

  void remove(String token) {
    _sessions.remove(token);
  }

  void clear() {
    _sessions.clear();
  }

  void removeExpired() {
    final now = DateTime.now();

    _sessions.removeWhere((_, session) => now.isAfter(session.expiresAt));
  }
}
