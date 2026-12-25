import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:safebox/core/utils/sensitive.dart';
import 'package:safebox/domain/entities/address.dart';
import 'package:safebox/domain/entities/identity_document.dart';

part 'identities_edit_view_state.freezed.dart';

enum IdentitiesEditMode { create, edit }

enum IdentityEditField { firstName, lastName }

@Freezed(toStringOverride: false)
abstract class IdentityDraft with _$IdentityDraft {
  const factory IdentityDraft({
    @Default('') String firstName,
    @Default('') String lastName,
    @Default('') String middleName,
    @Default('') String email,
    @Default('') String phone,
    @Default(Address()) Address address,
    @Default(<IdentityDocument>[]) List<IdentityDocument> documents,
    Sensitive<String>? notes,
    @Default(<String>[]) List<String> tags,
    @Default(false) bool favorite,
  }) = _IdentityDraft;
  const IdentityDraft._();
  static const empty = IdentityDraft();
  @override
  String toString() =>
      'IdentityDraft(firstName: $firstName, lastName: $lastName)';
}

@Freezed(toStringOverride: false)
abstract class IdentitiesEditViewState with _$IdentitiesEditViewState {
  const factory IdentitiesEditViewState({
    @Default(IdentitiesEditMode.create) IdentitiesEditMode mode,
    @Default(IdentityDraft.empty) IdentityDraft draft,
    IdentityDraft? original,
    @Default(false) bool isLoading,
    @Default(false) bool isSaving,
    @Default({}) Map<IdentityEditField, String> errors,
    @Default(false) bool isSaved,
    @Default(false) bool isDeleted,
    String? errorMessageKey,
  }) = _IdentitiesEditViewState;

  const IdentitiesEditViewState._();

  @override
  String toString() =>
      'IdentitiesEditViewState(mode: $mode, isDirty: $isDirty, errors: $errors)';

  bool get isDirty {
    if (mode == IdentitiesEditMode.create) {
      final d = draft;
      return d.firstName.isNotEmpty ||
          d.lastName.isNotEmpty ||
          d.middleName.isNotEmpty ||
          d.email.isNotEmpty ||
          d.phone.isNotEmpty ||
          d.address != const Address() ||
          d.documents.isNotEmpty ||
          (d.notes?.value.isNotEmpty ?? false) ||
          d.tags.isNotEmpty ||
          d.favorite;
    }
    final o = original;
    if (o == null) return false;
    return draft.firstName != o.firstName ||
        draft.lastName != o.lastName ||
        draft.middleName != o.middleName ||
        draft.email != o.email ||
        draft.phone != o.phone ||
        draft.address != o.address ||
        !_docsEqual(draft.documents, o.documents) ||
        (draft.notes?.value ?? '') != (o.notes?.value ?? '') ||
        !_listEquals(draft.tags, o.tags) ||
        draft.favorite != o.favorite;
  }

  bool get canSave =>
      !isSaving &&
      !isLoading &&
      errors.isEmpty &&
      (mode == IdentitiesEditMode.create || isDirty);

  static bool _listEquals(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  static bool _docsEqual(List<IdentityDocument> a, List<IdentityDocument> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
