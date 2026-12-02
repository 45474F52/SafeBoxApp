import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/core/utils/sensitive.dart';
import 'package:safebox/domain/entities/history_entry.dart';
import 'package:safebox/domain/entities/history_snapshot.dart';
import 'package:safebox/domain/entities/identity.dart';
import 'package:safebox/domain/entities/identity_document.dart';
import 'package:safebox/domain/entities/vault_entity_type.dart';
import 'package:safebox/domain/repositories/history_repository.dart';
import 'package:safebox/domain/repositories/identities_repository.dart';
import 'package:safebox/features/history/application/history_list_controller.dart';
import 'package:safebox/features/identities/application/identities_list_controller.dart';
import 'package:safebox/features/identities/presentation/edit/identities_edit_view_state.dart';
import 'package:safebox/shared/undo/undo_controller.dart';
import 'package:safebox/shared/undo/undo_messages.dart';
import 'package:uuid/uuid.dart';

final identitiesEditControllerProvider = NotifierProvider.autoDispose
    .family<IdentitiesEditController, IdentitiesEditViewState, String?>(
      IdentitiesEditController.new,
    );

final class IdentitiesEditController extends Notifier<IdentitiesEditViewState> {
  IdentitiesEditController(this._id);
  final String? _id;
  DateTime? _originalCreatedAt;
  bool _isDeleting = false;

  @override
  IdentitiesEditViewState build() {
    if (_id != null) {
      Future.microtask(() => _load(_id));
      return const IdentitiesEditViewState(
        mode: IdentitiesEditMode.edit,
        isLoading: true,
        draft: IdentityDraft.empty,
      );
    }
    return const IdentitiesEditViewState(
      mode: IdentitiesEditMode.create,
      draft: IdentityDraft.empty,
    );
  }

  Future<void> _load(String id) async {
    try {
      final item = await ref.read(identitiesRepositoryProvider).getById(id);
      if (item == null) {
        state = state.copyWith(
          isLoading: false,
          errorMessageKey: 'identityNotFound',
        );
        return;
      }
      _originalCreatedAt = item.createdAt;
      final draft = IdentityDraft(
        firstName: item.firstName,
        lastName: item.lastName,
        middleName: item.middleName,
        email: item.email,
        phone: item.phone,
        address: item.address,
        documents: List<IdentityDocument>.of(item.documents),
        notes: item.notes,
        tags: List<String>.of(item.tags),
        favorite: item.favorite,
      );
      state = state.copyWith(isLoading: false, draft: draft, original: draft);
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessageKey: 'identityLoadFailed',
      );
    }
  }

  void setFirstName(String v) => _updateDraft((d) => d.copyWith(firstName: v));
  void setLastName(String v) => _updateDraft((d) => d.copyWith(lastName: v));
  void setMiddleName(String v) =>
      _updateDraft((d) => d.copyWith(middleName: v));
  void setEmail(String v) => _updateDraft((d) => d.copyWith(email: v));
  void setPhone(String v) => _updateDraft((d) => d.copyWith(phone: v));
  void setNotes(Sensitive<String>? v) =>
      _updateDraft((d) => d.copyWith(notes: v));

  void addDocument(IdentityDocument doc) =>
      _updateDraft((d) => d.copyWith(documents: [...d.documents, doc]));
  void updateDocument(int index, IdentityDocument doc) => _updateDraft((d) {
    final docs = List<IdentityDocument>.of(d.documents);
    docs[index] = doc;
    return d.copyWith(documents: docs);
  });
  void removeDocument(int index) => _updateDraft((d) {
    final docs = List<IdentityDocument>.of(d.documents);
    docs.removeAt(index);
    return d.copyWith(documents: docs);
  });

  void addTag(String tag) {
    final t = tag.trim();
    if (t.isEmpty || state.draft.tags.contains(t)) return;
    _updateDraft((d) => d.copyWith(tags: [...d.tags, t]));
  }

  void removeTag(String tag) => _updateDraft(
    (d) =>
        d.copyWith(tags: d.tags.where((x) => x != tag).toList(growable: false)),
  );
  void toggleFavorite() =>
      _updateDraft((d) => d.copyWith(favorite: !d.favorite));

  void clearError(IdentityEditField field) {
    final errors = Map<IdentityEditField, String>.from(state.errors);
    if (errors.remove(field) != null) state = state.copyWith(errors: errors);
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
      final repo = ref.read(identitiesRepositoryProvider);
      final entity = _toEntity(state.draft, _id);

      if (_id == null) {
        await repo.add(entity);
      } else {
        final oldItem = await repo.getById(_id);
        if (oldItem != null) {
          try {
            await ref
                .read(historyRepositoryProvider)
                .put(
                  HistoryEntry(
                    id: const Uuid().v4(),
                    entityType: VaultEntityType.identity,
                    entityId: _id,
                    action: HistoryAction.updated,
                    title: _titleOf(oldItem),
                    snapshot: Sensitive(HistorySnapshot.identity(entity)),
                    previous: Sensitive(HistorySnapshot.identity(oldItem)),
                    createdAt: DateTime.now().toUtc(),
                  ),
                );
            ref.invalidate(historyListControllerProvider);
          } catch (_) {}
        }
        await repo.update(entity);
      }
      ref.invalidate(identitiesListControllerProvider);
      state = state.copyWith(
        isSaving: false,
        isSaved: true,
        original: state.draft,
      );
    } catch (_) {
      state = state.copyWith(
        isSaving: false,
        errorMessageKey: 'identitySaveFailed',
      );
    }
  }

  Future<void> delete() async {
    if (_isDeleting) return;
    _isDeleting = true;
    try {
      final id = _id;
      if (id == null || state.original == null) return;
      final repo = ref.read(identitiesRepositoryProvider);
      ref
          .read(undoControllerProvider.notifier)
          .schedule(
            messageKey: UndoMessageKeys.identityDeleted,
            entityId: id,
            commit: () async => repo.delete(id),
            undo: () async => repo.restore(id),
          );
      ref.invalidate(identitiesListControllerProvider);
      state = state.copyWith(isDeleted: true);
    } finally {
      _isDeleting = false;
    }
  }

  void _updateDraft(IdentityDraft Function(IdentityDraft) update) {
    state = state.copyWith(draft: update(state.draft));
  }

  Map<IdentityEditField, String> _validate(IdentityDraft d) {
    final errors = <IdentityEditField, String>{};
    if (d.firstName.trim().isEmpty && d.lastName.trim().isEmpty) {
      errors[IdentityEditField.firstName] =
          'validationRequired'; // Хотя бы одно имя
    }
    return errors;
  }

  Identity _toEntity(IdentityDraft d, String? existingId) {
    if (existingId != null) {
      return Identity(
        id: existingId,
        firstName: d.firstName,
        lastName: d.lastName,
        middleName: d.middleName,
        email: d.email,
        phone: d.phone,
        address: d.address,
        documents: List<IdentityDocument>.of(d.documents),
        notes: d.notes,
        tags: List<String>.of(d.tags),
        favorite: d.favorite,
        createdAt: _originalCreatedAt ?? DateTime.now().toUtc(),
        updatedAt: DateTime.now().toUtc(),
      );
    }
    return Identity.create(
      firstName: d.firstName,
      lastName: d.lastName,
      middleName: d.middleName,
      email: d.email,
      phone: d.phone,
      address: d.address,
      documents: d.documents,
      notes: d.notes,
      tags: d.tags,
      favorite: d.favorite,
    );
  }

  String _titleOf(Identity e) {
    final parts = <String>[
      if (e.lastName.isNotEmpty) e.lastName,
      if (e.firstName.isNotEmpty) e.firstName,
      if (e.middleName.isNotEmpty) e.middleName,
    ];
    final name = parts.join(' ').trim();
    return name.isNotEmpty ? name : (e.email.isNotEmpty ? e.email : e.id);
  }
}
