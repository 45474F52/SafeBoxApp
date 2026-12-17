import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/providers/contracts.dart';
import 'package:safebox/app/providers/providers.dart';
import 'package:safebox/core/utils/sensitive.dart';
import 'package:safebox/domain/entities/secure_note.dart';
import 'package:safebox/domain/entities/vault_entity_type.dart';
import 'package:safebox/domain/vault/vault_revision.dart';
import 'package:safebox/features/notes/application/notes_list_controller.dart';
import 'package:safebox/features/notes/application/notes_list_state.dart';
import 'package:safebox/features/notes/presentation/edit/notes_edit_view_state.dart';

final notesEditControllerProvider = NotifierProvider.autoDispose
    .family<NotesEditController, NotesEditViewState, String?>(
      NotesEditController.new,
    );

final class NotesEditController extends Notifier<NotesEditViewState> {
  NotesEditController(this._id);

  final String? _id;

  DateTime? _originalCreatedAt;
  SecureNote? _loaded;
  bool _isDeleting = false;

  VaultRevisionController get _revision =>
      ref.read(vaultRevisionProvider.notifier);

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
      _loaded = item;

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
        _revision.touch(VaultEntityType.note, withHistory: false);
      } else {
        // update() пишет HistoryEntry(updated, previous: before) атомарно
        // с файлом и откатом при сбое. Дублировать put() нельзя.
        await repo.update(entity);
        _revision.touch(VaultEntityType.note, withHistory: true);
      }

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

  /// Единая точка удаления: список делает оптимистичное удаление + undo,
  /// репозиторий — журнал и soft-delete.
  Future<void> delete() async {
    if (_isDeleting) return;

    final id = _id;
    if (id == null) return;

    _isDeleting = true;

    try {
      final repo = ref.read(notesRepositoryProvider);
      final item = await repo.getById(id) ?? _loaded;

      if (item == null) {
        state = state.copyWith(errorMessageKey: 'noteNotFound');
        return;
      }

      await ref.read(notesListControllerProvider.future);
      final listState = ref.read(notesListControllerProvider).value;

      if (listState is NotesListLoaded) {
        ref.read(notesListControllerProvider.notifier).delete(item);
      } else {
        // Список не жив (deep-link): удаляем напрямую, без undo-плашки.
        await repo.delete(id);
        _revision.touch(VaultEntityType.note, withHistory: true);
      }

      state = state.copyWith(isDeleted: true);
    } catch (_) {
      state = state.copyWith(errorMessageKey: 'noteDeleteFailed');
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
    final title = d.title.trim();

    if (existingId != null) {
      return SecureNote(
        id: existingId,
        title: title,
        content: d.content,
        tags: List<String>.of(d.tags),
        favorite: d.favorite,
        createdAt: _originalCreatedAt ?? DateTime.now().toUtc(),
        updatedAt: DateTime.now().toUtc(),
        deletedAt: _loaded?.deletedAt,
      );
    }

    return SecureNote.create(
      title: title,
      content: d.content,
      tags: d.tags,
      favorite: d.favorite,
    );
  }
}
