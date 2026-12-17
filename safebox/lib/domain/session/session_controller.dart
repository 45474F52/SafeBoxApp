import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/providers/contracts.dart';
import 'package:safebox/core/crypto/vault_key.dart';
import 'session_state.dart';

class SessionController extends Notifier<SessionState> {
  @override
  SessionState build() {
    ref.onDispose(() {
      final s = state;
      if (s is SessionUnlocked) s.key.zeroize();
    });
    return SessionLocked(reason: LockReason.initial);
  }

  Future<void> unlock(VaultKey key) async {
    final previous = state;
    state = SessionUnlocked(key: key);
    if (previous is SessionUnlocked && !identical(previous.key, key)) {
      previous.key.zeroize();
    }
  }

  Future<void> lock({LockReason reason = LockReason.manual}) async {
    final previous = state;
    ref.read(sessionMasterKeyProvider).lock();
    state = SessionLocked(reason: reason);
    if (previous is SessionUnlocked) previous.key.zeroize();
  }

  bool get isUnlocked => state is SessionUnlocked;
}
