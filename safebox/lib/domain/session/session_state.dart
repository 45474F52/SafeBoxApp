import 'package:safebox/core/crypto/vault_key.dart';

enum LockReason { initial, manual, timeout, background, passwordChanged }

sealed class SessionState {}

class SessionLocked extends SessionState {
  final LockReason reason;
  SessionLocked({required this.reason});
}

class SessionUnlocked extends SessionState {
  final VaultKey key;
  SessionUnlocked({required this.key});
}
