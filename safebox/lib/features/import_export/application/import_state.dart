import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:safebox/domain/usecases/import_passwords.dart';

part 'import_state.freezed.dart';

@freezed
sealed class ImportState with _$ImportState {
  const factory ImportState.idle() = ImportIdle;
  const factory ImportState.success(ImportResult result) = ImportSuccess;
  const factory ImportState.failure({required String messageKey}) =
      ImportFailure;
}
