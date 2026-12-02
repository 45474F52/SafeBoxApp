import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/core/utils/sensitive.dart';
import 'package:safebox/domain/entities/history_entry.dart';
import 'package:safebox/domain/entities/history_snapshot.dart';
import 'package:safebox/domain/entities/secure_note.dart';
import 'package:safebox/domain/entities/vault_entity_type.dart';
import 'package:safebox/domain/repositories/history_repository.dart';
import 'package:safebox/domain/repositories/notes_repository.dart';
import 'package:safebox/features/history/application/history_list_controller.dart';
import 'package:safebox/features/notes/application/notes_list_controller.dart';
import 'package:safebox/features/notes/presentation/edit/notes_edit_view_state.dart';
import 'package:safebox/shared/undo/undo_controller.dart';
import 'package:safebox/shared/undo/undo_messages.dart';
import 'package:uuid/uuid.dart';

final notesEditControllerProvider = NotifierProvider.autoDispose
    .family<NotesEditController, NotesEditViewState, String?>(
      NotesEditController.new,
    );

final class NotesEditController extends Notifier<NotesEditViewState> {
  NotesEditController(this._id);

  final String? _id;

  DateTime? _originalCreatedAt;
  bool _isDeleting = false;

  @override
  NotesEditViewState build() {
    if (_id != null) {
      Future.microtask(() => _load(_id));

      return const NotesEditViewState(
        mode: NotesEditMode.edit,
        isLoading: true,
        draft: SecureNoteDraft.empty,
      );
    }

    return const NotesEditViewState(
      mode: NotesEditMode.create,
      draft: SecureNoteDraft.empty,
    );
  }

  Future<void> _load(String id) async {
    try {
      final repo = ref.read(notesRepositoryProvider);
      final item = await repo.getById(id);

      if (item == null) {
        state = state.copyWith(
          isLoading: false,
          errorMessageKey: 'noteNotFound',
        );
        return;
      }

      _originalCreatedAt = item.createdAt;

      final draft = SecureNoteDraft(
        title: item.title,
        content: item.content,
        tags: List<String>.of(item.tags),
        favorite: item.favorite,
      );

      state = state.copyWith(isLoading: false, draft: draft, original: draft);
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessageKey: 'noteLoadFailed',
      );
    }
  }

  void setTitle(String v) => _updateDraft((d) => d.copyWith(title: v));

  void setContent(Sensitive<String> v) =>
      _updateDraft((d) => d.copyWith(content: v));

  void addTag(String tag) {
    final t = tag.trim();
    if (t.isEmpty) return;

    final tags = state.draft.tags;
    if (tags.contains(t)) return;

    _updateDraft((d) => d.copyWith(tags: [...tags, t]));
  }

  void removeTag(String tag) {
    _updateDraft(
      (d) => d.copyWith(
        tags: d.tags.where((x) => x != tag).toList(growable: false),
      ),
    );
  }

  void toggleFavorite() =>
      _updateDraft((d) => d.copyWith(favorite: !d.favorite));

  void clearError(NoteEditField field) {
    final errors = Map<NoteEditField, String>.from(state.errors);
    if (errors.remove(field) != null) {
      state = state.copyWith(errors: errors);
    }
  }

  void dismissError() => state = state.copyWith(errorMessageKey: null);

  Future<void> save() async {
    final errors = _validate(state.draft);
    if (errors.isNotEmpty) {
      state = state.copyWith(errors: errors);
      return;
    }

    state = state.copyWith(isSaving: true, errors: const {});

    try {
      final repo = ref.read(notesRepositoryProvider);
      final entity = _toEntity(state.draft, _id);

      if (_id == null) {
        await repo.add(entity);
      } else {
        final oldItem = await repo.getById(_id);

        if (oldItem != null) {
          final historyRepo = ref.read(historyRepositoryProvider);

          try {
            await historyRepo.put(
              HistoryEntry(
                id: const Uuid().v4(),
                entityType: VaultEntityType.note,
                entityId: _id,
                action: HistoryAction.updated,
                title: _titleOf(oldItem),
                snapshot: Sensitive(HistorySnapshot.note(entity)),
                previous: Sensitive(HistorySnapshot.note(oldItem)),
                createdAt: DateTime.now().toUtc(),
              ),
            );
            ref.invalidate(historyListControllerProvider);
          } catch (_) {
            // Ошибка записи истории не блокирует сохранение заметки.
          }
        }

        await repo.update(entity);
      }

      ref.invalidate(notesListControllerProvider);

      state = state.copyWith(
        isSaving: false,
        isSaved: true,
        original: state.draft,
      );
    } catch (_) {
      state = state.copyWith(
        isSaving: false,
        errorMessageKey: 'noteSaveFailed',
      );
    }
  }

  Future<void> delete() async {
    if (_isDeleting) return;

    _isDeleting = true;

    try {
      final id = _id;
      final original = state.original;

      if (id == null || original == null) return;

      final repo = ref.read(notesRepositoryProvider);

      ref
          .read(undoControllerProvider.notifier)
          .schedule(
            messageKey: UndoMessageKeys.noteDeleted,
            entityId: id,
            commit: () async => repo.delete(id),
            undo: () async => repo.restore(id),
          );

      ref.invalidate(notesListControllerProvider);

      state = state.copyWith(isDeleted: true);
    } finally {
      _isDeleting = false;
    }
  }

  void _updateDraft(SecureNoteDraft Function(SecureNoteDraft) update) {
    final next = update(state.draft);
    state = state.copyWith(draft: next);
  }

  Map<NoteEditField, String> _validate(SecureNoteDraft d) {
    final errors = <NoteEditField, String>{};

    if (d.title.trim().isEmpty) {
      errors[NoteEditField.title] = 'validationRequired';
    }

    return errors;
  }

  SecureNote _toEntity(SecureNoteDraft d, String? existingId) {
    if (existingId != null) {
      return SecureNote(
        id: existingId,
        title: d.title,
        content: d.content,
        tags: List<String>.of(d.tags),
        favorite: d.favorite,
        createdAt: _originalCreatedAt ?? DateTime.now().toUtc(),
        updatedAt: DateTime.now().toUtc(),
      );
    }

    return SecureNote.create(
      title: d.title,
      content: d.content,
      tags: d.tags,
      favorite: d.favorite,
    );
  }

  String _titleOf(SecureNote e) {
    if (e.title.isNotEmpty) return e.title;
    return e.id;
  }
}
