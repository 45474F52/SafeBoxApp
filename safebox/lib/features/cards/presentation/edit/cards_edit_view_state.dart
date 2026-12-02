import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:safebox/core/utils/sensitive.dart';

part 'cards_edit_view_state.freezed.dart';

enum CardsEditMode { create, edit }

enum CardEditField { number, expiry, cvv }

@Freezed(toStringOverride: false)
abstract class BankCardDraft with _$BankCardDraft {
  const factory BankCardDraft({
    required Sensitive<String> number,
    @Default('') String expiry,
    Sensitive<String>? cvv,
    @Default('') String holderName,
    @Default('') String bank,
    Sensitive<String>? notes,
    @Default(<String>[]) List<String> tags,
    @Default(false) bool favorite,
  }) = _BankCardDraft;

  const BankCardDraft._();

  static const empty = BankCardDraft(number: Sensitive(''));

  @override
  String toString() => 'BankCardDraft(bank: $bank)';
}

@Freezed(toStringOverride: false)
abstract class CardsEditViewState with _$CardsEditViewState {
  const factory CardsEditViewState({
    @Default(CardsEditMode.create) CardsEditMode mode,
    @Default(BankCardDraft.empty) BankCardDraft draft,
    BankCardDraft? original,
    @Default(false) bool isLoading,
    @Default(false) bool isSaving,
    @Default({}) Map<CardEditField, String> errors,
    @Default(false) bool isSaved,
    @Default(false) bool isDeleted,
    String? errorMessageKey,
  }) = _CardsEditViewState;

  const CardsEditViewState._();

  bool get isDirty {
    if (mode == CardsEditMode.create) {
      final d = draft;

      return d.number.value.isNotEmpty ||
          d.expiry.isNotEmpty ||
          (d.cvv?.value.isNotEmpty ?? false) ||
          d.holderName.isNotEmpty ||
          d.bank.isNotEmpty ||
          (d.notes?.value.isNotEmpty ?? false) ||
          d.tags.isNotEmpty ||
          d.favorite;
    }

    final o = original;
    if (o == null) return false;

    return draft.number.value != o.number.value ||
        draft.expiry != o.expiry ||
        (draft.cvv?.value ?? '') != (o.cvv?.value ?? '') ||
        draft.holderName != o.holderName ||
        draft.bank != o.bank ||
        (draft.notes?.value ?? '') != (o.notes?.value ?? '') ||
        !_listEquals(draft.tags, o.tags) ||
        draft.favorite != o.favorite;
  }

  bool get canSave =>
      !isSaving &&
      !isLoading &&
      errors.isEmpty &&
      (mode == CardsEditMode.create || isDirty);

  static bool _listEquals(List<String> a, List<String> b) {
    if (a.length != b.length) return false;

    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }

    return true;
  }

  @override
  String toString() =>
      'CardsEditViewState(mode: $mode, isDirty: $isDirty, errors: $errors)';
}
