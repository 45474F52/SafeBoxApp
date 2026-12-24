import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:safebox/core/utils/sensitive.dart';

part 'passwords_edit_view_state.freezed.dart';

/// Режим экрана.
enum PasswordsEditMode { create, edit }

/// Поля, для которых возможна inline-ошибка валидации.
enum PasswordEditField { username, password, url }

/// Черновик записи. Отдельная модель, чтобы не тянуть createdAt/updatedAt
/// и id в UI-состояние до момента сохранения.
@Freezed(toStringOverride: false)
abstract class PasswordItemDraft with _$PasswordItemDraft {
  const factory PasswordItemDraft({
    @Default('') String title,
    @Default('') String username,
    required Sensitive<String> password,
    @Default('') String url,
    Sensitive<String>? notes,
    Sensitive<String>? totpSeed,
    @Default(<String>[]) List<String> tags,
    @Default(false) bool favorite,
    @Default(0.0) double strengthScore,
  }) = _PasswordItemDraft;

  const PasswordItemDraft._();

  static const empty = PasswordItemDraft(password: Sensitive(''));

  @override
  String toString() => 'PasswordItemDraft(title: $title)';
}

@Freezed(toStringOverride: false)
abstract class PasswordsEditViewState with _$PasswordsEditViewState {
  const factory PasswordsEditViewState({
    @Default(PasswordsEditMode.create) PasswordsEditMode mode,
    @Default(PasswordItemDraft.empty) PasswordItemDraft draft,

    /// Исходный черновик (для edit) — для сравнения и isDirty.
    PasswordItemDraft? original,
    @Default(false) bool isLoading,
    @Default(false) bool isSaving,
    @Default({}) Map<PasswordEditField, String> errors,

    /// Флаг: сохранение успешно завершено — сигнал виджету навигировать.
    @Default(false) bool isSaved,

    /// Флаг: удаление запланировано — сигнал виджету навигировать.
    @Default(false) bool isDeleted,

    /// Локализованный ключ сообщения об ошибке (snackbar).
    String? errorMessageKey,
  }) = _PasswordsEditViewState;

  const PasswordsEditViewState._();

  bool get isDirty {
    if (mode == PasswordsEditMode.create) {
      // В create dirty, если хоть что-то введено.
      final d = draft;
      return d.title.isNotEmpty ||
          d.username.isNotEmpty ||
          d.password.value.isNotEmpty ||
          d.url.isNotEmpty ||
          (d.notes?.value.isNotEmpty ?? false) ||
          (d.totpSeed?.value.isNotEmpty ?? false) ||
          d.tags.isNotEmpty ||
          d.favorite;
    }

    final o = original;
    if (o == null) {
      return false;
    }

    return draft.title != o.title ||
        draft.username != o.username ||
        draft.password.value != o.password.value ||
        draft.url != o.url ||
        (draft.notes?.value ?? '') != (o.notes?.value ?? '') ||
        (draft.totpSeed?.value ?? '') != (o.totpSeed?.value ?? '') ||
        !_listEquals(draft.tags, o.tags) ||
        draft.favorite != o.favorite;
  }

  bool get canSave =>
      !isSaving &&
      !isLoading &&
      errors.isEmpty &&
      (mode == PasswordsEditMode.create || isDirty);

  static bool _listEquals(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  String toString() =>
      'PasswordsEditViewState(mode: $mode, isDirty: $isDirty, errors: $errors)';
}
