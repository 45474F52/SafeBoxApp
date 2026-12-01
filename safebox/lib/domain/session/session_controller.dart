import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/providers/crypto_providers.dart';
import 'package:safebox/core/crypto/vault_key.dart';
import 'session_state.dart';

class SessionController extends Notifier<SessionState> {
  @override
  SessionState build() => SessionLocked(reason: LockReason.initial);

  Future<void> unlock(VaultKey key) async {
    state = SessionUnlocked(key: key);
  }

  Future<void> lock({LockReason reason = LockReason.manual}) async {
    final masterKeyService = ref.read(masterKeyServiceProvider);
    masterKeyService.lock();
    state = SessionLocked(reason: reason);
  }

  bool get isUnlocked => state is SessionUnlocked;
}
