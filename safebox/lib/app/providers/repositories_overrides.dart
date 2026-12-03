import 'dart:io';

import 'package:safebox/app/providers/app_dirs_provider.dart';
import 'package:safebox/data/repositories/emergency_access_repository_impl.dart';
import 'package:safebox/domain/repositories/emergency_access_repository.dart';

final repositoriesOverrides = [
  emergencyAccessRepositoryProvider.overrideWith(
    (ref) => EmergencyAccessRepositoryImpl(
      configPath:
          '${ref.watch(appSupportDirProvider).path}${Platform.pathSeparator}emergency_access.json',
    ),
  ),
];
