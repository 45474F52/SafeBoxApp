import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/app/providers/contracts.dart';
import 'package:safebox/app/providers/notification_providers.dart';
import 'package:safebox/core/utils/platform_extensions.dart';
import 'package:safebox/core/utils/sensitive.dart';
import 'package:safebox/domain/otp/otp_uri_parser.dart';
import 'package:safebox/features/passwords/application/passwords_edit_controller.dart';
import 'package:safebox/features/passwords/application/passwords_edit_view_state.dart';
import 'package:safebox/features/passwords/presentation/edit/widgets/password_leak_warning.dart';
import 'package:safebox/shared/widgets/app_secure_field.dart';
import 'package:safebox/shared/widgets/app_strength_indicator.dart';
import 'package:safebox/shared/widgets/app_text_field.dart';
import 'package:safebox/shared/widgets/tags_field.dart';

/// Форма: все поля PasswordItemDraft. Dumb-оболочка + чтение контроллера.
class PasswordForm extends ConsumerStatefulWidget {
  const PasswordForm({
    super.key,
    required this.state,
    required this.controller,
    required this.onOpenGenerator,
  });

  final PasswordsEditViewState state;
  final PasswordsEditController controller;
  final VoidCallback onOpenGenerator;

  @override
  ConsumerState<PasswordForm> createState() => _PasswordFormState();
}

class _PasswordFormState extends ConsumerState<PasswordForm> {
  late final TextEditingController _titleCtl;
  late final TextEditingController _usernameCtl;
  late final TextEditingController _passwordCtl;
  late final TextEditingController _urlCtl;
  late final TextEditingController _notesCtl;
  late final TextEditingController _totpCtl;

  @override
  void initState() {
    super.initState();
    final d = widget.state.draft;
    _titleCtl = TextEditingController(text: d.title);
    _usernameCtl = TextEditingController(text: d.username);
    _passwordCtl = TextEditingController(text: d.password.value);
    _urlCtl = TextEditingController(text: d.url);
    _notesCtl = TextEditingController(text: d.notes?.value ?? '');
    _totpCtl = TextEditingController(text: d.totpSeed?.value ?? '');
  }

  @override
  void dispose() {
    _titleCtl.dispose();
    _usernameCtl.dispose();
    _passwordCtl.dispose();
    _urlCtl.dispose();
    _notesCtl.dispose();
    _totpCtl.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant PasswordForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    final d = widget.state.draft;
    _sync(_titleCtl, d.title);
    _sync(_usernameCtl, d.username);
    _sync(_passwordCtl, d.password.value);
    _sync(_urlCtl, d.url);
    _sync(_notesCtl, d.notes?.value ?? '');
    _sync(_totpCtl, d.totpSeed?.value ?? '');
  }

  /// Метка гаснет, как только пользователь ввёл другой пароль.
  bool _showLeakWarning() {
    if (widget.state.mode != PasswordsEditMode.edit) return false;
    final id = widget.controller.itemId;
    if (id == null) return false;
    final leaked = ref.watch(
      leakedPasswordIdsProvider.select((ids) => ids.contains(id)),
    );
    if (!leaked) return false;
    final original = widget.state.original;
    if (original == null) return true;
    return widget.state.draft.password.value == original.password.value;
  }

  @override
  Widget build(BuildContext context) {
    final errors = widget.state.errors;
    final leaked = _showLeakWarning();

    return ListView(
      padding: const EdgeInsets.all(16),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      children: [
        AppTextField(
          controller: _usernameCtl,
          label: context.l10n.passwordsFieldUsername,
          textInputAction: TextInputAction.next,
          onChanged: (value) {
            widget.controller.setUsername(value);
            widget.controller.clearError(PasswordEditField.username);
          },
          errorText: errors[PasswordEditField.username] != null
              ? context.l10n.validationRequired
              : null,
          autofocus: widget.state.mode == PasswordsEditMode.create,
        ),
        const SizedBox(height: 16),
        if (leaked) ...[
          PasswordLeakWarning(onChange: widget.onOpenGenerator),
          const SizedBox(height: 16),
        ],
        AppSecureField(
          controller: _passwordCtl,
          label: context.l10n.passwordsFieldPassword,
          errorText: errors[PasswordEditField.password] != null
              ? context.l10n.validationRequired
              : null,
          onCopy: () => _copyPassword(),
          onClear: () {
            _passwordCtl.clear();
            widget.controller.setPassword(const Sensitive(''));
          },
          onGenerate: widget.onOpenGenerator,
          onChanged: (value) {
            widget.controller.setPassword(Sensitive(value));
            widget.controller.clearError(PasswordEditField.password);
          },
        ),
        const SizedBox(height: 8),
        AppStrengthIndicator(score: widget.state.draft.strengthScore),
        const SizedBox(height: 16),
        AppTextField(
          controller: _urlCtl,
          label: context.l10n.passwordsFieldUrl,
          hint: 'https://',
          errorText: errors[PasswordEditField.url] != null
              ? context.l10n.validationUrlSoft
              : null,
          keyboardType: TextInputType.url,
          textInputAction: TextInputAction.next,
          onChanged: (value) {
            widget.controller.setUrl(value);
            widget.controller.clearError(PasswordEditField.url);
          },
        ),
        const SizedBox(height: 16),
        AppTextField(
          controller: _titleCtl,
          label: context.l10n.passwordsFieldTitle,
          onChanged: (value) {
            widget.controller.setTitle(value);
          },
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: 16),
        AppTextField(
          controller: _notesCtl,
          label: context.l10n.passwordsFieldNotes,
          maxLines: 4,
          minLines: 2,
          sensitive: true,
          onChanged: (value) {
            widget.controller.setNotes(Sensitive(value));
          },
        ),
        const SizedBox(height: 16),
        AppSecureField(
          controller: _totpCtl,
          label: context.l10n.passwordsFieldTotpSeed,
          extraSuffix: PlatformExtensions.isMobile
              ? IconButton(
                  icon: const Icon(Icons.qr_code_scanner),
                  onPressed: () => _scanTotpQr(context),
                )
              : null,
          onChanged: (value) {
            widget.controller.setTotpSeed(Sensitive(value));
          },
        ),
        const SizedBox(height: 16),
        TagsField(
          tags: widget.state.draft.tags,
          onAdd: widget.controller.addTag,
          onRemove: widget.controller.removeTag,
          addLabel: context.l10n.passwordsFieldTag,
        ),
        const SizedBox(height: 16),
        SwitchListTile(
          title: Text(context.l10n.passwordsFieldFavorite),
          value: widget.state.draft.favorite,
          onChanged: (_) => widget.controller.toggleFavorite(),
          contentPadding: EdgeInsets.zero,
        ),
      ],
    );
  }

  Future<void> _copyPassword() async {
    final value = widget.state.draft.password.value;
    if (value.isEmpty) return;
    await ref
        .read(clipboardServiceProvider)
        .copySensitive(widget.state.draft.password);
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(context.l10n.passwordsCopied)));
  }

  /// Внешнее изменение draft (генератор, clear, загрузка) → текст поля.
  /// При пользовательском вводе значения равны — no-op, курсор не трогаем.
  void _sync(TextEditingController ctl, String value) {
    if (ctl.text == value) return;
    ctl.value = TextEditingValue(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
    );
  }

  Future<void> _scanTotpQr(BuildContext context) async {
    if (!PlatformExtensions.isMobile) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.qrScanDesktopUnavailable)),
      );
      return;
    }

    final raw = await context.push<String>('/vault/otp/scan');
    if (!context.mounted || raw == null || raw.isEmpty) return;

    final result = OtpUriParser.parse(raw);
    if (result.data == null) {
      final errorKey = switch (result.error!) {
        OtpUriParseError.invalidUri => context.l10n.otpQrInvalidUri,
        OtpUriParseError.unsupportedType => context.l10n.otpQrUnsupportedType,
        OtpUriParseError.missingSecret => context.l10n.otpQrNoSecret,
        OtpUriParseError.invalidAlgorithm => context.l10n.otpQrInvalidParams,
        OtpUriParseError.invalidDigits => context.l10n.otpQrInvalidParams,
        OtpUriParseError.invalidPeriod => context.l10n.otpQrInvalidParams,
        OtpUriParseError.invalidSecret => context.l10n.otpQrInvalidSecret,
        OtpUriParseError.missingCounter => context.l10n.otpQrInvalidParams,
        OtpUriParseError.invalidCounter => context.l10n.otpQrInvalidParams,
      };
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(errorKey)));
      return;
    }

    final secret = result.data!.secret;
    final currentSeed = widget.state.draft.totpSeed;
    if (currentSeed != null && currentSeed.value.isNotEmpty) {
      final overwrite = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(context.l10n.passwordsTotpOverwriteTitle),
          content: Text(context.l10n.passwordsTotpOverwriteMessage),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(context.l10n.cancel),
            ),
            FilledButton.tonal(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(context.l10n.passwordsTotpOverwriteConfirm),
            ),
          ],
        ),
      );
      if (!context.mounted || overwrite != true) return;
    }

    widget.controller.setTotpSeed(secret);
  }
}
