import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:safebox/core/utils/sensitive.dart';
import 'package:safebox/domain/entities/otp_account.dart';

part 'otp_edit_view_state.freezed.dart';

/// Режим экрана.
enum OtpEditMode { create, edit }

/// Поля с inline-ошибкой валидации.
enum OtpEditField { issuer, secret }

/// Черновик: без id/createdAt/updatedAt до момента сохранения.
@Freezed(toStringOverride: false)
abstract class OtpAccountDraft with _$OtpAccountDraft {
  const factory OtpAccountDraft({
    @Default('') String issuer,
    @Default('') String account,
    required Sensitive<String> secret,
    @Default(OtpType.totp) OtpType type,
    @Default(OtpAlgorithm.sha1) OtpAlgorithm algorithm,
    @Default(6) int digits,
    @Default(30) int periodSeconds,
    @Default(0) int counter,
    @Default(<String>[]) List<String> tags,
    @Default(false) bool favorite,
  }) = _OtpAccountDraft;

  const OtpAccountDraft._();

  static const empty = OtpAccountDraft(secret: Sensitive(''));

  @override
  String toString() => 'OtpAccountDraft(issuer: $issuer)';
}

@Freezed(toStringOverride: false)
abstract class OtpEditViewState with _$OtpEditViewState {
  const factory OtpEditViewState({
    @Default(OtpEditMode.create) OtpEditMode mode,
    @Default(OtpAccountDraft.empty) OtpAccountDraft draft,

    /// Исходный черновик (для edit) — для сравнения и isDirty.
    OtpAccountDraft? original,
    @Default(false) bool isLoading,
    @Default(false) bool isSaving,
    @Default({}) Map<OtpEditField, String> errors,

    /// Сигнал виджету навигировать.
    @Default(false) bool isSaved,
    @Default(false) bool isDeleted,

    /// Ключ локализованного сообщения (snackbar).
    String? errorMessageKey,
  }) = _OtpEditViewState;

  const OtpEditViewState._();

  bool get isDirty {
    final d = draft;
    if (mode == OtpEditMode.create) {
      return d.issuer.isNotEmpty ||
          d.account.isNotEmpty ||
          d.secret.value.isNotEmpty ||
          d.tags.isNotEmpty ||
          d.favorite ||
          d.type != OtpType.totp ||
          d.counter != 0;
    }
    final o = original;
    if (o == null) return false;
    return d.issuer != o.issuer ||
        d.account != o.account ||
        d.secret.value != o.secret.value ||
        d.type != o.type ||
        d.algorithm != o.algorithm ||
        d.digits != o.digits ||
        d.periodSeconds != o.periodSeconds ||
        d.counter != o.counter ||
        !_listEquals(d.tags, o.tags) ||
        d.favorite != o.favorite;
  }

  bool get canSave =>
      !isSaving &&
      !isLoading &&
      errors.isEmpty &&
      (mode == OtpEditMode.create || isDirty);

  static bool _listEquals(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  String toString() =>
      'OtpEditViewState(mode: $mode, isDirty: $isDirty, errors: $errors)';
}
