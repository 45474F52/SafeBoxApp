import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/providers/contracts.dart';
import 'package:safebox/app/providers/providers.dart';
import 'package:safebox/core/utils/sensitive.dart';
import 'package:safebox/domain/entities/bank_card.dart';
import 'package:safebox/domain/entities/vault_entity_type.dart';
import 'package:safebox/domain/vault/vault_revision.dart';
import 'package:safebox/features/cards/application/cards_list_controller.dart';
import 'package:safebox/features/cards/application/cards_list_state.dart';
import 'package:safebox/features/cards/presentation/edit/cards_edit_view_state.dart';

final cardsEditControllerProvider = NotifierProvider.autoDispose
    .family<CardsEditController, CardsEditViewState, String?>(
      CardsEditController.new,
    );

final class CardsEditController extends Notifier<CardsEditViewState> {
  CardsEditController(this._id);

  final String? _id;

  DateTime? _originalCreatedAt;
  BankCard? _loaded;
  bool _isDeleting = false;

  VaultRevisionController get _revision =>
      ref.read(vaultRevisionProvider.notifier);

  @override
  CardsEditViewState build() {
    final id = _id;

    if (id != null) {
      Future.microtask(() => _load(id));

      return const CardsEditViewState(
        mode: CardsEditMode.edit,
        isLoading: true,
        draft: BankCardDraft.empty,
      );
    }

    return const CardsEditViewState(
      mode: CardsEditMode.create,
      draft: BankCardDraft.empty,
    );
  }

  Future<void> _load(String id) async {
    try {
      final repo = ref.read(cardsRepositoryProvider);
      final item = await repo.getById(id);

      if (item == null) {
        state = state.copyWith(
          isLoading: false,
          errorMessageKey: 'cardNotFound',
        );
        return;
      }

      _originalCreatedAt = item.createdAt;
      _loaded = item;

      final draft = BankCardDraft(
        number: item.number,
        expiry: _formatExpiry(item.expiryMonth, item.expiryYear),
        cvv: item.cvv,
        holderName: item.holderName,
        bank: item.bank,
        notes: item.notes,
        tags: List<String>.of(item.tags),
        favorite: item.favorite,
      );

      state = state.copyWith(isLoading: false, draft: draft, original: draft);
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessageKey: 'cardLoadFailed',
      );
    }
  }

  void setNumber(Sensitive<String> v) =>
      _updateDraft((d) => d.copyWith(number: v));

  void setExpiry(String v) => _updateDraft((d) => d.copyWith(expiry: v));

  void setCvv(Sensitive<String>? v) {
    if (v == null || v.value.trim().isEmpty) {
      _updateDraft((d) => d.copyWith(cvv: null));
    } else {
      _updateDraft((d) => d.copyWith(cvv: v));
    }
  }

  void setHolderName(String v) =>
      _updateDraft((d) => d.copyWith(holderName: v));

  void setBank(String v) => _updateDraft((d) => d.copyWith(bank: v));

  void setNotes(Sensitive<String>? v) =>
      _updateDraft((d) => d.copyWith(notes: v));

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

  void clearError(CardEditField field) {
    final errors = Map<CardEditField, String>.from(state.errors);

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
      final repo = ref.read(cardsRepositoryProvider);
      final entity = _toEntity(state.draft, _id);

      if (_id == null) {
        await repo.add(entity);
        _revision.touch(VaultEntityType.card, withHistory: false);
      } else {
        // update() пишет HistoryEntry(updated, previous: before) атомарно
        // с файлом и откатом при сбое. Дублировать put() нельзя.
        await repo.update(entity);
        _revision.touch(VaultEntityType.card, withHistory: true);
      }

      state = state.copyWith(
        isSaving: false,
        isSaved: true,
        original: state.draft,
      );
    } catch (_) {
      state = state.copyWith(
        isSaving: false,
        errorMessageKey: 'cardSaveFailed',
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
      final repo = ref.read(cardsRepositoryProvider);
      final item = await repo.getById(id) ?? _loaded;

      if (item == null) {
        state = state.copyWith(errorMessageKey: 'cardNotFound');
        return;
      }

      await ref.read(cardsListControllerProvider.future);
      final listState = ref.read(cardsListControllerProvider).value;

      if (listState is CardsListLoaded) {
        ref.read(cardsListControllerProvider.notifier).delete(item);
      } else {
        // Список не жив (deep-link): удаляем напрямую, без undo-плашки.
        await repo.delete(id);
        _revision.touch(VaultEntityType.card, withHistory: true);
      }

      state = state.copyWith(isDeleted: true);
    } catch (_) {
      state = state.copyWith(errorMessageKey: 'cardDeleteFailed');
    } finally {
      _isDeleting = false;
    }
  }

  void _updateDraft(BankCardDraft Function(BankCardDraft) update) {
    final next = update(state.draft);
    state = state.copyWith(draft: next);
  }

  Map<CardEditField, String> _validate(BankCardDraft d) {
    final errors = <CardEditField, String>{};

    final numberDigits = _digits(d.number.value);
    if (numberDigits.isEmpty) {
      errors[CardEditField.number] = 'validationRequired';
    } else if (!_luhn(numberDigits)) {
      errors[CardEditField.number] = 'cardsValidationLuhn';
    }

    final expiry = d.expiry.trim();
    final expiryMatch = RegExp(r'^(\d{2})/(\d{2})$').firstMatch(expiry);

    if (expiryMatch == null) {
      errors[CardEditField.expiry] = 'cardsValidationExpiry';
    } else {
      final month = int.parse(expiryMatch.group(1)!);
      if (month < 1 || month > 12) {
        errors[CardEditField.expiry] = 'cardsValidationExpiry';
      }
    }

    final cvv = d.cvv?.value.trim() ?? '';
    if (cvv.isNotEmpty && !RegExp(r'^\d{3,4}$').hasMatch(cvv)) {
      errors[CardEditField.cvv] = 'cardsValidationCvv';
    }

    return errors;
  }

  BankCard _toEntity(BankCardDraft d, String? existingId) {
    final expiry = _parseExpiry(d.expiry.trim());

    final cvv = (d.cvv == null || d.cvv!.value.trim().isEmpty) ? null : d.cvv;

    if (existingId != null) {
      return BankCard(
        id: existingId,
        number: d.number,
        cvv: cvv,
        expiryMonth: expiry.month,
        expiryYear: expiry.year,
        holderName: d.holderName,
        bank: d.bank,
        notes: d.notes,
        tags: List<String>.of(d.tags),
        favorite: d.favorite,
        createdAt: _originalCreatedAt ?? DateTime.now().toUtc(),
        updatedAt: DateTime.now().toUtc(),
        deletedAt: _loaded?.deletedAt,
      );
    }

    return BankCard.create(
      number: d.number,
      cvv: cvv,
      expiryMonth: expiry.month,
      expiryYear: expiry.year,
      holderName: d.holderName,
      bank: d.bank,
      notes: d.notes,
      tags: d.tags,
      favorite: d.favorite,
    );
  }

  String _formatExpiry(int month, int year) {
    final mm = month.toString().padLeft(2, '0');
    final yy = (year % 100).toString().padLeft(2, '0');
    return '$mm/$yy';
  }

  ({int month, int year}) _parseExpiry(String value) {
    final parts = value.split('/');
    final month = int.parse(parts[0]);
    final year = 2000 + int.parse(parts[1]);

    return (month: month, year: year);
  }

  String _digits(String value) => value.replaceAll(RegExp(r'\D'), '');

  bool _luhn(String digits) {
    var sum = 0;
    var alternate = false;

    for (var i = digits.length - 1; i >= 0; i--) {
      var n = digits.codeUnitAt(i) - 48;

      if (n < 0 || n > 9) return false;

      if (alternate) {
        n *= 2;
        if (n > 9) n -= 9;
      }

      sum += n;
      alternate = !alternate;
    }

    return sum % 10 == 0;
  }
}
