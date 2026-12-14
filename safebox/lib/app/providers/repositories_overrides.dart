import 'dart:async';
import 'dart:io';

import 'package:safebox/app/providers/app_dirs_provider.dart';
import 'package:safebox/app/providers/crypto_providers.dart';
import 'package:safebox/data/autofill/autofill_mutation_provider.dart';
import 'package:safebox/data/platform/autofill_sync_channel.dart';
import 'package:safebox/data/repositories/biometrics_repository_impl.dart';
import 'package:safebox/data/repositories/emergency_access_repository_impl.dart';
import 'package:safebox/data/repositories/settings_repository_impl.dart';
import 'package:safebox/data/storage/plain_json_storage.dart';
import 'package:safebox/domain/repositories/audit_log_repository.dart';
import 'package:safebox/domain/repositories/biometrics_repository.dart';
import 'package:safebox/domain/repositories/emergency_access_repository.dart';
import 'package:safebox/domain/repositories/settings_repository.dart';

final repositoriesOverrides = [
  emergencyAccessRepositoryProvider.overrideWith(
    (ref) => EmergencyAccessRepositoryImpl(
      configPath:
          '${ref.watch(appSupportDirProvider).path}${Platform.pathSeparator}emergency_access.json',
      audit: ref.watch(auditLogRepositoryProvider),
    ),
  ),
  settingsRepositoryProvider.overrideWithValue(
    SettingsRepositoryImpl(
      storage: PlainJsonStorage(fileName: 'app_settings.json'),
    ),
  ),
  biometricsRepositoryProvider.overrideWith(
    (ref) => BiometricsRepositoryImpl(
      masterKey: ref.read(masterKeyServiceProvider),
      audit: ref.read(auditLogRepositoryProvider),
    ),
  ),
  autofillMutationProvider.overrideWith((ref) {
    final sync = ref.read(autofillSyncProvider);
    return () => unawaited(sync.invalidateCache());
  }),
];
