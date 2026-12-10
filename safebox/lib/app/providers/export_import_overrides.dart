import 'package:safebox/core/services/file_save_service.dart';
import 'package:safebox/data/export_import/export_service_impl.dart';
import 'package:safebox/data/export_import/import_service_impl.dart';
import 'package:safebox/domain/export_import/export_service.dart';
import 'package:safebox/domain/export_import/import_service.dart';
import 'package:safebox/domain/repositories/cards_repository.dart';
import 'package:safebox/domain/repositories/identities_repository.dart';
import 'package:safebox/domain/repositories/notes_repository.dart';
import 'package:safebox/domain/repositories/otp_repository.dart';
import 'package:safebox/domain/repositories/passwords_repository.dart';

final exportImportOverrides = [
  exportServiceProvider.overrideWith(
    (ref) => ExportServiceImpl(
      fileSaver: ref.watch(fileSaveServiceProvider),
      passwords: ref.watch(passwordsRepositoryProvider),
      cards: ref.watch(cardsRepositoryProvider),
      notes: ref.watch(notesRepositoryProvider),
      identities: ref.watch(identitiesRepositoryProvider),
      otp: ref.watch(otpRepositoryProvider),
    ),
  ),
  importServiceProvider.overrideWith(
    (ref) => ImportServiceImpl(
      passwords: ref.watch(passwordsRepositoryProvider),
      cards: ref.watch(cardsRepositoryProvider),
      notes: ref.watch(notesRepositoryProvider),
      identities: ref.watch(identitiesRepositoryProvider),
      otp: ref.watch(otpRepositoryProvider),
    ),
  ),
];
