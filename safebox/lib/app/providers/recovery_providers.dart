import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:safebox/app/providers/crypto_providers.dart';
import 'package:safebox/domain/repositories/audit_log_repository.dart';
import 'package:safebox/domain/usecases/generate_recovery_kit.dart';
import 'package:safebox/domain/usecases/restore_from_mnemonic.dart';
import 'package:safebox/domain/usecases/restore_from_shares.dart';

final generateRecoveryKitProvider = Provider<GenerateRecoveryKit>(
  (ref) => GenerateRecoveryKit(ref.watch(recoveryCryptoProvider)),
);

final restoreFromMnemonicProvider = Provider<RestoreFromMnemonic>(
  (ref) => RestoreFromMnemonic(
    ref.watch(recoveryCryptoProvider),
    ref.watch(auditLogRepositoryProvider),
  ),
);

final restoreFromSharesProvider = Provider<RestoreFromShares>(
  (ref) => RestoreFromShares(
    ref.watch(recoveryCryptoProvider),
    ref.watch(masterKeyServiceProvider),
    ref.watch(auditLogRepositoryProvider),
  ),
);
