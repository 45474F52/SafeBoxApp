import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/providers/contracts.dart';
import 'package:safebox/app/providers/providers.dart';
import 'package:safebox/core/utils/sensitive.dart';
import 'package:safebox/domain/entities/otp_account.dart';
import 'package:safebox/domain/entities/vault_entity_type.dart';
import 'package:safebox/domain/otp/otp_auth_uri.dart';
import 'package:safebox/domain/vault/vault_revision.dart';
import 'package:safebox/features/otp/application/otp_code_generator.dart';
import 'package:safebox/features/otp/application/otp_list_controller.dart';
import 'package:safebox/features/otp/application/otp_list_state.dart';
import 'package:safebox/features/otp/application/otp_edit_view_state.dart';

/// Family по id: null = create, non-null = edit.
final otpEditControllerProvider = NotifierProvider.autoDispose
    .family<OtpEditController, OtpEditViewState, String?>(
      OtpEditController.new,
    );

final class OtpEditController extends Notifier<OtpEditViewState> {
  OtpEditController(this._id);

  final String? _id;

  static const _emptyDraft = OtpAccountDraft(secret: Sensitive(''));
  static final _whitespace = RegExp(r'\s');

  DateTime? _originalCreatedAt;
  OtpAccount? _loaded;
  bool _isDeleting = false;

  VaultRevisionController get _revision =>
      ref.read(vaultRevisionProvider.notifier);

  @override
  OtpEditViewState build() {
    if (_id != null) {
      Future.microtask(() => _load(_id));
      return const OtpEditViewState(
        mode: OtpEditMode.edit,
        isLoading: true,
        draft: _emptyDraft,
      );
    }
    return const OtpEditViewState(mode: OtpEditMode.create, draft: _emptyDraft);
  }

  Future<void> _load(String id) async {
    try {
      final item = await ref.read(otpRepositoryProvider).getById(id);
      if (item == null) {
        state = state.copyWith(
          isLoading: false,
          errorMessageKey: 'otpNotFound',
        );
        return;
      }
      _loaded = item;
      _originalCreatedAt = item.createdAt;
      final draft = OtpAccountDraft(
        issuer: item.issuer,
        account: item.account,
        secret: item.secret,
        type: item.type,
        algorithm: item.algorithm,
        digits: item.digits,
        periodSeconds: item.periodSeconds,
        counter: item.counter,
        tags: List<String>.of(item.tags),
        favorite: item.favorite,
      );
      state = state.copyWith(isLoading: false, draft: draft, original: draft);
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessageKey: 'otpLoadFailed',
      );
    }
  }

  void setIssuer(String v) => _updateDraft((d) => d.copyWith(issuer: v));

  void setAccount(String v) => _updateDraft((d) => d.copyWith(account: v));

  void setSecret(Sensitive<String> v) =>
      _updateDraft((d) => d.copyWith(secret: v));

  void setType(OtpType v) => _updateDraft((d) => d.copyWith(type: v));

  void setAlgorithm(OtpAlgorithm v) =>
      _updateDraft((d) => d.copyWith(algorithm: v));

  void setDigits(int v) => _updateDraft((d) => d.copyWith(digits: v));

  void setCounter(int v) =>
      _updateDraft((d) => d.copyWith(counter: v < 0 ? 0 : v));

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

  void applyScanned(OtpAuthParams params) {
    final d = state.draft;
    state = state.copyWith(
      draft: d.copyWith(
        issuer: params.issuer.isNotEmpty ? params.issuer : d.issuer,
        account: params.account.isNotEmpty ? params.account : d.account,
        secret: params.secret,
        type: params.type,
        algorithm: params.algorithm,
        digits: params.digits,
        periodSeconds: params.periodSeconds,
        counter: params.counter,
      ),
      errors: const {},
    );
  }

  void clearError(OtpEditField field) {
    final errors = Map<OtpEditField, String>.from(state.errors);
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
      final repo = ref.read(otpRepositoryProvider);
      final entity = _toEntity(state.draft, _id);
      if (_id == null) {
        await repo.add(entity);
        _revision.touch(VaultEntityType.otp, withHistory: false);
      } else {
        // update() пишет HistoryEntry(updated, previous: before) атомарно
        // с файлом и откатом при сбое. Дублировать put() нельзя.
        await repo.update(entity);
        _revision.touch(VaultEntityType.otp, withHistory: true);
      }
      state = state.copyWith(
        isSaving: false,
        isSaved: true,
        original: state.draft,
      );
    } catch (_) {
      state = state.copyWith(isSaving: false, errorMessageKey: 'otpSaveFailed');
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
      final repo = ref.read(otpRepositoryProvider);
      final item = await repo.getById(id) ?? _loaded;
      if (item == null) {
        state = state.copyWith(errorMessageKey: 'otpNotFound');
        return;
      }
      await ref.read(otpListControllerProvider.future);
      final listState = ref.read(otpListControllerProvider).value;
      if (listState is OtpListLoaded) {
        ref.read(otpListControllerProvider.notifier).delete(item);
      } else {
        // Список не жив (deep-link): удаляем напрямую, без undo-плашки.
        await repo.delete(id);
        _revision.touch(VaultEntityType.otp, withHistory: true);
      }
      state = state.copyWith(isDeleted: true);
    } catch (_) {
      state = state.copyWith(errorMessageKey: 'otpDeleteFailed');
    } finally {
      _isDeleting = false;
    }
  }

  void _updateDraft(OtpAccountDraft Function(OtpAccountDraft) update) {
    state = state.copyWith(draft: update(state.draft));
  }

  Map<OtpEditField, String> _validate(OtpAccountDraft d) {
    final errors = <OtpEditField, String>{};
    if (d.issuer.trim().isEmpty) {
      errors[OtpEditField.issuer] = 'validationRequired';
    }
    final raw = d.secret.value.trim();
    if (raw.isEmpty) {
      errors[OtpEditField.secret] = 'validationRequired';
    } else if (_whitespace.hasMatch(raw) ||
        !OtpSecret.isValid(OtpSecret.normalize(raw))) {
      errors[OtpEditField.secret] = 'otpSecretInvalid';
    }
    return errors;
  }

  OtpAccount _toEntity(OtpAccountDraft d, String? existingId) {
    final secret = Sensitive(OtpSecret.normalize(d.secret.value));
    final issuer = d.issuer.trim();
    final account = d.account.trim();
    if (existingId != null) {
      return OtpAccount(
        id: existingId,
        issuer: issuer,
        account: account,
        secret: secret,
        type: d.type,
        algorithm: d.algorithm,
        digits: d.digits,
        periodSeconds: d.periodSeconds,
        counter: d.counter,
        tags: List<String>.of(d.tags),
        favorite: d.favorite,
        createdAt: _originalCreatedAt ?? DateTime.now().toUtc(),
        updatedAt: DateTime.now().toUtc(),
        deletedAt: _loaded?.deletedAt,
      );
    }
    return OtpAccount.create(
      secret: secret,
      issuer: issuer,
      account: account,
      type: d.type,
      algorithm: d.algorithm,
      digits: d.digits,
      periodSeconds: d.periodSeconds,
      counter: d.counter,
      tags: d.tags,
      favorite: d.favorite,
    );
  }
}
