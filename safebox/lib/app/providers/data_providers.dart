import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';

import 'package:safebox/app/providers/app_dirs_provider.dart';
import 'package:safebox/app/providers/crypto_providers.dart';
import 'package:safebox/app/providers/sync_decorators.dart';
import 'package:safebox/core/crypto/crypto_purpose.dart';
import 'package:safebox/core/services/file_save_service.dart';
import 'package:safebox/data/autofill/autofill_mutation_provider.dart';
import 'package:safebox/data/repositories/cards_repository_impl.dart';
import 'package:safebox/data/repositories/history_repository_impl.dart';
import 'package:safebox/data/repositories/identities_repository_impl.dart';
import 'package:safebox/data/repositories/notes_repository_impl.dart';
import 'package:safebox/data/repositories/otp_repository_impl.dart';
import 'package:safebox/data/repositories/passwords_repository_impl.dart';
import 'package:safebox/data/repositories/vault_repository_impl.dart';
import 'package:safebox/data/services/file_save_service_impl.dart';
import 'package:safebox/data/storage/encrypted_file_storage.dart';
import 'package:safebox/data/storage/vault_files.dart';
import 'package:safebox/data/sync/repositories/sync_aware_history_repository.dart';
import 'package:safebox/data/sync/repositories/sync_aware_repositories.dart';
import 'package:safebox/domain/repositories/cards_repository.dart';
import 'package:safebox/domain/repositories/history_repository.dart';
import 'package:safebox/domain/repositories/identities_repository.dart';
import 'package:safebox/domain/repositories/notes_repository.dart';
import 'package:safebox/domain/repositories/otp_repository.dart';
import 'package:safebox/domain/repositories/passwords_repository.dart';
import 'package:safebox/domain/repositories/sync_repository.dart';
import 'package:safebox/domain/repositories/sync_state_repository.dart';
import 'package:safebox/domain/repositories/vault_repository.dart';
import 'package:safebox/domain/session/session_providers.dart';
import 'package:safebox/domain/session/session_state.dart';
import 'package:safebox/domain/vault/vault_revision.dart';

EncryptedFileStorage _createStorage(Ref ref, String fileName, String purpose) {
  ref.watch(sessionControllerProvider);

  return EncryptedFileStorage(
    fileName: fileName,
    purpose: purpose,
    directory: ref.watch(appSupportDirProvider),
    cipher: ref.watch(vaultCipherProvider),
    keyGetter: () {
      final session = ref.read(sessionControllerProvider);
      return session is SessionUnlocked ? session.key : null;
    },
  );
}

HistoryRepository _historyFactory(Ref ref) => SyncAwareHistoryRepository(
  inner: HistoryRepositoryImpl(
    storage: _createStorage(
      ref,
      VaultFiles.history,
      CryptoPurpose.vaultHistory,
    ),
  ),
  state: ref.watch(syncStateRepositoryProvider),
  nodeId: syncNodeId(ref),
  notifyHistory: syncNotifyHistory(ref),
);

PasswordsRepository _passwordsFactory(Ref ref) => SyncAwarePasswordsRepository(
  inner: PasswordsRepositoryImpl(
    storage: _createStorage(
      ref,
      VaultFiles.passwords,
      CryptoPurpose.vaultPasswords,
    ),
    history: ref.watch(historyRepositoryProvider),
    onMutated: ref.read(autofillMutationProvider),
  ),
  state: ref.watch(syncStateRepositoryProvider),
  history: ref.watch(historyRepositoryProvider),
  nodeId: syncNodeId(ref),
  notify: syncNotify(ref),
);

CardsRepository _cardsFactory(Ref ref) => SyncAwareCardsRepository(
  inner: CardsRepositoryImpl(
    storage: _createStorage(ref, VaultFiles.cards, CryptoPurpose.vaultCards),
    history: ref.watch(historyRepositoryProvider),
  ),
  state: ref.watch(syncStateRepositoryProvider),
  history: ref.watch(historyRepositoryProvider),
  nodeId: syncNodeId(ref),
  notify: syncNotify(ref),
);

NotesRepository _notesFactory(Ref ref) => SyncAwareNotesRepository(
  inner: NotesRepositoryImpl(
    storage: _createStorage(ref, VaultFiles.notes, CryptoPurpose.vaultNotes),
    history: ref.watch(historyRepositoryProvider),
  ),
  state: ref.watch(syncStateRepositoryProvider),
  history: ref.watch(historyRepositoryProvider),
  nodeId: syncNodeId(ref),
  notify: syncNotify(ref),
);

IdentitiesRepository _identitiesFactory(Ref ref) =>
    SyncAwareIdentitiesRepository(
      inner: IdentitiesRepositoryImpl(
        storage: _createStorage(
          ref,
          VaultFiles.identities,
          CryptoPurpose.vaultIdentities,
        ),
        history: ref.watch(historyRepositoryProvider),
      ),
      state: ref.watch(syncStateRepositoryProvider),
      history: ref.watch(historyRepositoryProvider),
      nodeId: syncNodeId(ref),
      notify: syncNotify(ref),
    );

OtpRepository _otpFactory(Ref ref) => SyncAwareOtpRepository(
  inner: OtpRepositoryImpl(
    storage: _createStorage(ref, VaultFiles.otp, CryptoPurpose.vaultOtp),
    history: ref.watch(historyRepositoryProvider),
  ),
  state: ref.watch(syncStateRepositoryProvider),
  history: ref.watch(historyRepositoryProvider),
  nodeId: syncNodeId(ref),
  notify: syncNotify(ref),
);

VaultRepository _vaultFactory(Ref ref) {
  return VaultRepositoryImpl(
    cipher: ref.watch(vaultCipherProvider),
    participants: [
      ref.watch(passwordsRepositoryProvider),
      ref.watch(cardsRepositoryProvider),
      ref.watch(notesRepositoryProvider),
      ref.watch(identitiesRepositoryProvider),
      ref.watch(otpRepositoryProvider),
      ref.watch(historyRepositoryProvider),
    ],
  );
}

final List<Override> dataProviderOverrides = [
  sessionMasterKeyProvider.overrideWith(
    (ref) => ref.watch(masterKeyServiceProvider),
  ),
  fileSaveServiceProvider.overrideWithValue(FileSaveServiceImpl()),
  historyRepositoryProvider.overrideWith(_historyFactory),
  passwordsRepositoryProvider.overrideWith(_passwordsFactory),
  cardsRepositoryProvider.overrideWith(_cardsFactory),
  notesRepositoryProvider.overrideWith(_notesFactory),
  identitiesRepositoryProvider.overrideWith(_identitiesFactory),
  otpRepositoryProvider.overrideWith(_otpFactory),
  vaultRepositoryProvider.overrideWith(_vaultFactory),
];

void invalidateAllDataProviders(WidgetRef ref) {
  ref.invalidate(historyRepositoryProvider);
  ref.invalidate(passwordsRepositoryProvider);
  ref.invalidate(cardsRepositoryProvider);
  ref.invalidate(notesRepositoryProvider);
  ref.invalidate(identitiesRepositoryProvider);
  ref.invalidate(otpRepositoryProvider);
  ref.invalidate(vaultRepositoryProvider);
  ref.invalidate(syncRepositoryProvider);
  ref.invalidate(vaultRevisionProvider);
  ref.invalidate(syncStateRepositoryProvider);
}
