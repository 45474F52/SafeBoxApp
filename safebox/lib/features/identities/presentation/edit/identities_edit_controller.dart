import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/providers/contracts.dart';
import 'package:safebox/app/providers/providers.dart';
import 'package:safebox/core/utils/sensitive.dart';
import 'package:safebox/domain/entities/identity.dart';
import 'package:safebox/domain/entities/identity_document.dart';
import 'package:safebox/domain/entities/vault_entity_type.dart';
import 'package:safebox/domain/vault/vault_revision.dart';
import 'package:safebox/features/identities/application/identities_list_controller.dart';
import 'package:safebox/features/identities/application/identities_list_state.dart';
import 'package:safebox/features/identities/presentation/edit/identities_edit_view_state.dart';

final identitiesEditControllerProvider = NotifierProvider.autoDispose
    .family<IdentitiesEditController, IdentitiesEditViewState, String?>(
      IdentitiesEditController.new,
    );

final class IdentitiesEditController extends Notifier<IdentitiesEditViewState> {
  IdentitiesEditController(this._id);

  final String? _id;

  DateTime? _originalCreatedAt;
  Identity? _loaded;
  bool _isDeleting = false;

  VaultRevisionController get _revision =>
      ref.read(vaultRevisionProvider.notifier);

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
      _loaded = item;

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
  void setStreet(String v) =>
      _updateDraft((d) => d.copyWith(address: d.address.copyWith(street: v)));
  void setCity(String v) =>
      _updateDraft((d) => d.copyWith(address: d.address.copyWith(city: v)));
  void setRegion(String v) =>
      _updateDraft((d) => d.copyWith(address: d.address.copyWith(region: v)));
  void setPostalCode(String v) => _updateDraft(
    (d) => d.copyWith(address: d.address.copyWith(postalCode: v)),
  );
  void setCountry(String v) =>
      _updateDraft((d) => d.copyWith(address: d.address.copyWith(country: v)));
  void setNotes(Sensitive<String>? v) =>
      _updateDraft((d) => d.copyWith(notes: v));

  void addDocument(IdentityDocument doc) =>
      _updateDraft((d) => d.copyWith(documents: [...d.documents, doc]));

  void updateDocument(int index, IdentityDocument doc) => _updateDraft((d) {
    if (index < 0 || index >= d.documents.length) return d;
    final docs = List<IdentityDocument>.of(d.documents);
    docs[index] = doc;
    return d.copyWith(documents: docs);
  });

  void removeDocument(int index) => _updateDraft((d) {
    if (index < 0 || index >= d.documents.length) return d;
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
        _revision.touch(VaultEntityType.identity, withHistory: false);
      } else {
        // update() пишет HistoryEntry(updated, previous: before) атомарно
        // с файлом и откатом при сбое. Дублировать put() нельзя.
        await repo.update(entity);
        _revision.touch(VaultEntityType.identity, withHistory: true);
      }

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

  /// Единая точка удаления: список делает оптимистичное удаление + undo,
  /// репозиторий — журнал и soft-delete.
  Future<void> delete() async {
    if (_isDeleting) return;

    final id = _id;
    if (id == null) return;

    _isDeleting = true;

    try {
      final repo = ref.read(identitiesRepositoryProvider);
      final item = await repo.getById(id) ?? _loaded;

      if (item == null) {
        state = state.copyWith(errorMessageKey: 'identityNotFound');
        return;
      }

      await ref.read(identitiesListControllerProvider.future);
      final listState = ref.read(identitiesListControllerProvider).value;

      if (listState is IdentitiesListLoaded) {
        ref.read(identitiesListControllerProvider.notifier).delete(item);
      } else {
        // Список не жив (deep-link): удаляем напрямую, без undo-плашки.
        await repo.delete(id);
        _revision.touch(VaultEntityType.identity, withHistory: true);
      }

      state = state.copyWith(isDeleted: true);
    } catch (_) {
      state = state.copyWith(errorMessageKey: 'identityDeleteFailed');
    } finally {
      _isDeleting = false;
    }
  }

  void _updateDraft(IdentityDraft Function(IdentityDraft) update) {
    state = state.copyWith(draft: update(state.draft));
  }

  Map<IdentityEditField, String> _validate(IdentityDraft d) {
    final errors = <IdentityEditField, String>{};

    // Хотя бы одно имя.
    if (d.firstName.trim().isEmpty && d.lastName.trim().isEmpty) {
      errors[IdentityEditField.firstName] = 'validationRequired';
    }

    return errors;
  }

  Identity _toEntity(IdentityDraft d, String? existingId) {
    final firstName = d.firstName.trim();
    final lastName = d.lastName.trim();
    final middleName = d.middleName.trim();
    final email = d.email.trim();
    final phone = d.phone.trim();

    if (existingId != null) {
      return Identity(
        id: existingId,
        firstName: firstName,
        lastName: lastName,
        middleName: middleName,
        email: email,
        phone: phone,
        address: d.address,
        documents: List<IdentityDocument>.of(d.documents),
        notes: d.notes,
        tags: List<String>.of(d.tags),
        favorite: d.favorite,
        createdAt: _originalCreatedAt ?? DateTime.now().toUtc(),
        updatedAt: DateTime.now().toUtc(),
        deletedAt: _loaded?.deletedAt,
      );
    }

    return Identity.create(
      firstName: firstName,
      lastName: lastName,
      middleName: middleName,
      email: email,
      phone: phone,
      address: d.address,
      documents: d.documents,
      notes: d.notes,
      tags: d.tags,
      favorite: d.favorite,
    );
  }
}
