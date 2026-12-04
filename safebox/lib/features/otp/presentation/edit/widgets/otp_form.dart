import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/core/services/clipboard_service.dart';
import 'package:safebox/core/utils/platform_extensions.dart';
import 'package:safebox/core/utils/sensitive.dart';
import 'package:safebox/domain/entities/otp_account.dart';
import 'package:safebox/features/otp/presentation/edit/otp_edit_controller.dart';
import 'package:safebox/features/otp/presentation/edit/otp_edit_view_state.dart';
import 'package:safebox/shared/widgets/app_password_field.dart';
import 'package:safebox/shared/widgets/app_text_field.dart';
import 'package:safebox/shared/widgets/tags_field.dart';

/// Форма: все поля OtpAccountDraft. Dumb-оболочка + чтение контроллера.
class OtpForm extends ConsumerStatefulWidget {
  const OtpForm({
    super.key,
    required this.state,
    required this.controller,
    required this.onScanQr,
  });

  final OtpEditViewState state;
  final OtpEditController controller;
  final VoidCallback onScanQr;

  @override
  ConsumerState<OtpForm> createState() => _OtpFormState();
}

class _OtpFormState extends ConsumerState<OtpForm> {
  late final TextEditingController _issuerCtl;
  late final TextEditingController _accountCtl;
  late final TextEditingController _secretCtl;

  @override
  void initState() {
    super.initState();
    final d = widget.state.draft;
    _issuerCtl = TextEditingController(text: d.issuer);
    _accountCtl = TextEditingController(text: d.account);
    _secretCtl = TextEditingController(text: d.secret.value);
  }

  @override
  void dispose() {
    _issuerCtl.dispose();
    _accountCtl.dispose();
    _secretCtl.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant OtpForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    final d = widget.state.draft;
    _sync(_issuerCtl, d.issuer);
    _sync(_accountCtl, d.account);
    _sync(_secretCtl, d.secret.value);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final d = widget.state.draft;
    final errors = widget.state.errors;

    return ListView(
      padding: const EdgeInsets.all(16),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      children: [
        AppTextField(
          controller: _issuerCtl,
          label: s.otpFieldIssuer,
          textInputAction: TextInputAction.next,
          autofocus: widget.state.mode == OtpEditMode.create,
          errorText: errors[OtpEditField.issuer] != null
              ? s.validationRequired
              : null,
          onChanged: (value) {
            widget.controller.setIssuer(value);
            widget.controller.clearError(OtpEditField.issuer);
          },
        ),
        const SizedBox(height: 16),
        AppTextField(
          controller: _accountCtl,
          label: s.otpFieldAccount,
          textInputAction: TextInputAction.next,
          onChanged: widget.controller.setAccount,
        ),
        const SizedBox(height: 16),
        AppPasswordField(
          controller: _secretCtl,
          label: s.otpFieldSecret,
          errorText: _secretError(s),
          onCopy: _copySecret,
          onClear: () {
            _secretCtl.clear();
            widget.controller.setSecret(const Sensitive(''));
          },
          onChanged: (value) {
            widget.controller.setSecret(Sensitive(value));
            widget.controller.clearError(OtpEditField.secret);
          },
        ),
        if (PlatformExtensions.isMobile)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: widget.onScanQr,
              icon: const Icon(Icons.qr_code_scanner),
              label: Text(s.otpScanQr),
            ),
          ),
        const SizedBox(height: 8),
        DropdownButtonFormField<OtpAlgorithm>(
          key: ValueKey(d.algorithm),
          initialValue: d.algorithm,
          decoration: InputDecoration(
            labelText: s.otpFieldAlgorithm,
            border: const OutlineInputBorder(),
          ),
          items: [
            for (final a in _algorithmOptions(d.algorithm))
              DropdownMenuItem(value: a, child: Text(_algorithmLabel(s, a))),
          ],
          onChanged: (value) {
            if (value == null) return;
            widget.controller.setAlgorithm(value);
          },
        ),
        const SizedBox(height: 16),
        Align(
          alignment: Alignment.centerLeft,
          child: SegmentedButton<int>(
            segments: [
              for (final digits in _digitsOptions(d.digits))
                ButtonSegment(value: digits, label: Text('$digits')),
            ],
            selected: {d.digits},
            showSelectedIcon: false,
            onSelectionChanged: (value) =>
                widget.controller.setDigits(value.first),
          ),
        ),
        const SizedBox(height: 16),
        // Период read-only: значение из entity сохраняем как есть (импорт).
        TextFormField(
          key: ValueKey(d.periodSeconds),
          initialValue: '${d.periodSeconds}',
          enabled: false,
          decoration: InputDecoration(
            labelText: s.otpFieldPeriod,
            suffixText: s.otpSecondsSuffix,
            border: const OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 16),
        TagsField(
          tags: d.tags,
          onAdd: widget.controller.addTag,
          onRemove: widget.controller.removeTag,
          addLabel: s.otpFieldTag,
        ),
        const SizedBox(height: 16),
        SwitchListTile(
          title: Text(s.otpFieldFavorite),
          value: d.favorite,
          onChanged: (_) => widget.controller.toggleFavorite(),
          contentPadding: EdgeInsets.zero,
        ),
      ],
    );
  }

  /// SHA512 из импорта не теряем: показываем фактическое значение доп. пунктом.
  List<OtpAlgorithm> _algorithmOptions(OtpAlgorithm current) {
    final options = <OtpAlgorithm>[OtpAlgorithm.sha1, OtpAlgorithm.sha256];
    if (!options.contains(current)) options.add(current);
    return options;
  }

  List<int> _digitsOptions(int current) {
    final options = <int>[6, 8];
    if (!options.contains(current)) options.add(current);
    options.sort();
    return options;
  }

  String _algorithmLabel(AppLocalizations s, OtpAlgorithm a) => switch (a) {
    OtpAlgorithm.sha1 => s.otpAlgorithmSha1,
    OtpAlgorithm.sha256 => s.otpAlgorithmSha256,
    OtpAlgorithm.sha512 => s.otpAlgorithmSha512,
  };

  String? _secretError(AppLocalizations s) {
    final key = widget.state.errors[OtpEditField.secret];
    if (key == null) return null;
    return key == 'validationRequired'
        ? s.validationRequired
        : s.otpSecretInvalid;
  }

  Future<void> _copySecret() async {
    final value = widget.state.draft.secret.value;
    if (value.isEmpty) return;
    final text = AppLocalizations.of(context).copied;
    await ref
        .read(clipboardServiceProvider)
        .copy(value, autoClear: const Duration(seconds: 30));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  /// Внешнее изменение draft → текст поля. При вводе no-op, курсор не трогаем.
  void _sync(TextEditingController ctl, String value) {
    if (ctl.text == value) return;
    ctl.value = TextEditingValue(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
    );
  }
}
