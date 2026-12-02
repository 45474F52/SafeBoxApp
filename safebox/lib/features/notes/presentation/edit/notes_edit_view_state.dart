import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:safebox/core/utils/sensitive.dart';

part 'notes_edit_view_state.freezed.dart';

enum NotesEditMode { create, edit }

enum NoteEditField { title }

@Freezed(toStringOverride: false)
abstract class SecureNoteDraft with _$SecureNoteDraft {
  const factory SecureNoteDraft({
    @Default('') String title,
    required Sensitive<String> content,
    @Default(<String>[]) List<String> tags,
    @Default(false) bool favorite,
  }) = _SecureNoteDraft;

  const SecureNoteDraft._();

  static const empty = SecureNoteDraft(content: Sensitive(''));

  @override
  String toString() => 'SecureNoteDraft(title: $title)';
}

@Freezed(toStringOverride: false)
abstract class NotesEditViewState with _$NotesEditViewState {
  const factory NotesEditViewState({
    @Default(NotesEditMode.create) NotesEditMode mode,
    @Default(SecureNoteDraft.empty) SecureNoteDraft draft,
    SecureNoteDraft? original,
    @Default(false) bool isLoading,
    @Default(false) bool isSaving,
    @Default({}) Map<NoteEditField, String> errors,
    @Default(false) bool isSaved,
    @Default(false) bool isDeleted,
    String? errorMessageKey,
  }) = _NotesEditViewState;

  const NotesEditViewState._();

  bool get isDirty {
    if (mode == NotesEditMode.create) {
      final d = draft;
      return d.title.isNotEmpty ||
          d.content.value.isNotEmpty ||
          d.tags.isNotEmpty ||
          d.favorite;
    }

    final o = original;
    if (o == null) return false;

    return draft.title != o.title ||
        draft.content.value != o.content.value ||
        !_listEquals(draft.tags, o.tags) ||
        draft.favorite != o.favorite;
  }

  bool get canSave =>
      !isSaving &&
      !isLoading &&
      errors.isEmpty &&
      (mode == NotesEditMode.create || isDirty);

  static bool _listEquals(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  String toString() =>
      'NotesEditViewState(mode: $mode, isDirty: $isDirty, errors: $errors)';
}
