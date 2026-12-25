import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/providers/contracts.dart';
import 'package:safebox/app/providers/notification_providers.dart';
import 'package:safebox/app/providers/providers.dart';
import 'package:safebox/core/utils/sensitive.dart';
import 'package:safebox/domain/entities/password_item.dart';
import 'package:safebox/domain/entities/vault_entity_type.dart';
import 'package:safebox/domain/vault/vault_revision.dart';
import 'package:safebox/features/passwords/application/passwords_list_controller.dart';
import 'package:safebox/features/passwords/application/passwords_list_state.dart';
import 'package:safebox/features/passwords/application/passwords_edit_view_state.dart';

/// Провайдер контроллера. Family по id записи: null = create, non-null = edit.
final passwordsEditControllerProvider = NotifierProvider.autoDispose
    .family<PasswordsEditController, PasswordsEditViewState, String?>(
      PasswordsEditController.new,
    );

double _computeStrength(String password) {
  if (password.isEmpty) return 0;
  double score = 0.0;
  score += (password.length.clamp(0, 24) / 24) * 0.5;
  int classes = 0;
  if (RegExp(r'[a-z]').hasMatch(password)) classes++;
  if (RegExp(r'[A-Z]').hasMatch(password)) classes++;
  if (RegExp(r'\d').hasMatch(password)) classes++;
  if (RegExp(r'[^A-Za-z0-9]').hasMatch(password)) classes++;
  score += (classes / 4) * 0.5;
  return score.clamp(0.0, 1.0);
}

/// Энтропия парольной фразы → score 0..1.
/// Границы под AppStrengthIndicator (weak < 0.4, medium < 0.7):
/// 4 слова (44 бит) → medium, 6 слов (66 бит) → strong, 8 слов (88 бит) → max.
double _strengthFromEntropy(double bits) {
  if (bits < 44) return 0.2;
  if (bits < 66) return 0.5;
  if (bits < 88) return 0.75;
  return 1.0;
}

final class PasswordsEditController extends Notifier<PasswordsEditViewState> {
  PasswordsEditController(this._id);

  final String? _id;

  /// Id записи для UI (метка HIBP). null = create.
  String? get itemId => _id;

  static const _emptyDraft = PasswordItemDraft(
    title: '',
    username: '',
    password: Sensitive(''),
    url: '',
    notes: null,
    totpSeed: null,
    tags: [],
    favorite: false,
    strengthScore: 0.0,
  );

  DateTime? _originalCreatedAt;
  PasswordItem? _loaded;
  bool _isDeleting = false;

  VaultRevisionController get _revision =>
      ref.read(vaultRevisionProvider.notifier);

  @override
  PasswordsEditViewState build() {
    if (_id != null) {
      Future.microtask(() => _load(_id));
      return PasswordsEditViewState(
        mode: PasswordsEditMode.edit,
        isLoading: true,
        draft: _emptyDraft,
      );
    }
    return PasswordsEditViewState(
      mode: PasswordsEditMode.create,
      draft: _emptyDraft,
    );
  }

  Future<void> _load(String id) async {
    try {
      final repo = ref.read(passwordsRepositoryProvider);
      final item = await repo.getById(id);
      if (item == null) {
        state = state.copyWith(
          isLoading: false,
          errorMessageKey: 'passwordNotFound',
        );
        return;
      }
      _originalCreatedAt = item.createdAt;
      _loaded = item;
      final draft = PasswordItemDraft(
        username: item.login,
        password: item.password,
        url: item.url,
        title: item.title,
        notes: item.notes,
        totpSeed: item.totpSeed,
        tags: List<String>.of(item.tags),
        favorite: item.favorite,
        strengthScore: item.strengthScore,
      );
      state = state.copyWith(isLoading: false, draft: draft, original: draft);
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessageKey: 'passwordLoadFailed',
      );
    }
  }

  void setTitle(String v) => _updateDraft((d) => d.copyWith(title: v));

  void setUsername(String v) => _updateDraft((d) => d.copyWith(username: v));

  void setPassword(Sensitive<String> v) {
    final score = _computeStrength(v.value);
    _updateDraft((d) => d.copyWith(password: v, strengthScore: score));
  }

  void setUrl(String v) => _updateDraft((d) => d.copyWith(url: v));

  void setNotes(Sensitive<String>? v) =>
      _updateDraft((d) => d.copyWith(notes: v));

  void setTotpSeed(Sensitive<String>? v) =>
      _updateDraft((d) => d.copyWith(totpSeed: v));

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

  void applyGeneratedPassword(String plain, {double? passphraseEntropyBits}) {
    final score = passphraseEntropyBits != null
        ? _strengthFromEntropy(passphraseEntropyBits)
        : _computeStrength(plain);
    _updateDraft(
      (d) => d.copyWith(password: Sensitive(plain), strengthScore: score),
    );
  }

  void clearError(PasswordEditField field) {
    final errors = Map<PasswordEditField, String>.from(state.errors);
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
      final repo = ref.read(passwordsRepositoryProvider);
      final entity = _toEntity(state.draft, _id);
      final previousPassword = _loaded?.password.value;

      if (_id == null) {
        await repo.add(entity);
        _revision.touch(VaultEntityType.password, withHistory: false);
      } else {
        await repo.update(entity);
        _revision.touch(VaultEntityType.password, withHistory: true);
      }
      _loaded = entity;

      // Пароль сменился → прежний результат HIBP недействителен.
      if (previousPassword != entity.password.value) {
        await _dropLeakMark(entity.id);
      }

      state = state.copyWith(
        isSaving: false,
        isSaved: true,
        original: state.draft,
      );

      // Инвалидируем кэш autofill
      await ref.read(autofillSyncProvider).invalidateCache();
    } catch (_) {
      state = state.copyWith(
        isSaving: false,
        errorMessageKey: 'passwordSaveFailed',
      );
    }
  }

  Future<void> _dropLeakMark(String id) async {
    try {
      await ref.read(leakIndexRepositoryProvider).removeMany([id]);
      if (ref.mounted) ref.invalidate(leakIndexProvider);
    } catch (_) {
      // Метка — производные данные, сбой не ломает сохранение.
    }
  }

  Future<void> delete() async {
    if (_isDeleting) return;
    final id = _id;
    if (id == null) return;
    _isDeleting = true;
    try {
      final repo = ref.read(passwordsRepositoryProvider);
      final item = await repo.getById(id) ?? _loaded;
      if (item == null) {
        state = state.copyWith(errorMessageKey: 'passwordNotFound');
        return;
      }
      await ref.read(passwordsListControllerProvider.future);
      final listState = ref.read(passwordsListControllerProvider).value;
      if (listState is PasswordsListLoaded) {
        ref.read(passwordsListControllerProvider.notifier).delete(item);
      } else {
        await repo.delete(id);
        _revision.touch(VaultEntityType.password, withHistory: true);
      }

      // Инвалидируем кэш autofill
      await ref.read(autofillSyncProvider).invalidateCache();
      state = state.copyWith(isDeleted: true);
    } catch (_) {
      // Ошибка: экран НЕ закрываем, показываем snackbar (как cards/notes/otp).
      state = state.copyWith(errorMessageKey: 'passwordDeleteFailed');
    } finally {
      _isDeleting = false;
    }
  }

  void _updateDraft(PasswordItemDraft Function(PasswordItemDraft) update) {
    final next = update(state.draft);
    state = state.copyWith(draft: next);
  }

  Map<PasswordEditField, String> _validate(PasswordItemDraft d) {
    final errors = <PasswordEditField, String>{};
    if (d.username.trim().isEmpty) {
      errors[PasswordEditField.username] = 'validationRequired';
    }
    if (d.password.value.isEmpty) {
      errors[PasswordEditField.password] = 'validationRequired';
    }
    if (d.url.isNotEmpty && !_looksLikeUrl(d.url)) {
      errors[PasswordEditField.url] = 'validationUrlSoft';
    }
    return errors;
  }

  bool _looksLikeUrl(String v) {
    final trimmed = v.trim();
    if (trimmed.isEmpty) return true;
    final schemeMatch = RegExp(
      r'^[a-zA-Z][a-zA-Z0-9+.\-]*://',
    ).hasMatch(trimmed);
    if (schemeMatch) return true;
    if (trimmed.contains(' ')) return false;
    return trimmed.contains('.') || trimmed == 'localhost';
  }

  PasswordItem _toEntity(PasswordItemDraft d, String? existingId) {
    if (existingId != null) {
      return PasswordItem(
        id: existingId,
        login: d.username,
        password: d.password,
        url: d.url,
        title: d.title,
        notes: d.notes,
        totpSeed: d.totpSeed,
        tags: List<String>.of(d.tags),
        favorite: d.favorite,
        strengthScore: d.strengthScore,
        createdAt: _originalCreatedAt ?? DateTime.now().toUtc(),
        updatedAt: DateTime.now().toUtc(),
        deletedAt: _loaded?.deletedAt,
      );
    }
    return PasswordItem.create(
      login: d.username,
      password: d.password,
      url: d.url,
      title: d.title,
      notes: d.notes,
      totpSeed: d.totpSeed,
      tags: d.tags,
      favorite: d.favorite,
      strengthScore: d.strengthScore,
    );
  }
}
