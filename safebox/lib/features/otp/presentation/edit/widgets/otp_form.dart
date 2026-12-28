import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/app/providers/contracts.dart';
import 'package:safebox/core/utils/platform_extensions.dart';
import 'package:safebox/core/utils/sensitive.dart';
import 'package:safebox/domain/entities/otp_account.dart';
import 'package:safebox/features/otp/application/otp_edit_controller.dart';
import 'package:safebox/features/otp/application/otp_edit_view_state.dart';
import 'package:safebox/shared/widgets/app_secure_field.dart';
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
    final d = widget.state.draft;
    final errors = widget.state.errors;
    final isHotp = d.type == OtpType.hotp;
    return ListView(
      padding: const EdgeInsets.all(16),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      children: [
        AppTextField(
          controller: _issuerCtl,
          label: context.l10n.otpFieldIssuer,
          textInputAction: TextInputAction.next,
          autofocus: widget.state.mode == OtpEditMode.create,
          errorText: errors[OtpEditField.issuer] != null
              ? context.l10n.validationRequired
              : null,
          onChanged: (value) {
            widget.controller.setIssuer(value);
            widget.controller.clearError(OtpEditField.issuer);
          },
        ),
        const SizedBox(height: 16),
        AppTextField(
          controller: _accountCtl,
          label: context.l10n.otpFieldAccount,
          textInputAction: TextInputAction.next,
          onChanged: widget.controller.setAccount,
        ),
        const SizedBox(height: 16),
        AppSecureField(
          controller: _secretCtl,
          label: context.l10n.otpFieldSecret,
          errorText: _secretError(),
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
              label: Text(context.l10n.otpScanQr),
            ),
          ),
        const SizedBox(height: 8),
        DropdownButtonFormField<OtpType>(
          key: ValueKey('type-${d.type}'),
          initialValue: d.type,
          decoration: InputDecoration(labelText: context.l10n.otpFieldType),
          items: [
            DropdownMenuItem(
              value: OtpType.totp,
              child: Text(context.l10n.otpTypeTotp),
            ),
            DropdownMenuItem(
              value: OtpType.hotp,
              child: Text(context.l10n.otpTypeHotp),
            ),
          ],
          onChanged: (value) {
            if (value == null) return;
            widget.controller.setType(value);
          },
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<OtpAlgorithm>(
          key: ValueKey(d.algorithm),
          initialValue: d.algorithm,
          decoration: InputDecoration(
            labelText: context.l10n.otpFieldAlgorithm,
          ),
          items: [
            for (final a in _algorithmOptions(d.algorithm))
              DropdownMenuItem(value: a, child: Text(_algorithmLabel(a))),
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
        if (isHotp)
          TextFormField(
            key: ValueKey('counter-${d.counter}'),
            initialValue: '${d.counter}',
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: context.l10n.otpFieldCounter,
            ),
            onChanged: (value) {
              final parsed = int.tryParse(value.trim());
              widget.controller.setCounter(parsed ?? 0);
            },
          )
        else
          TextFormField(
            key: ValueKey(d.periodSeconds),
            initialValue: '${d.periodSeconds}',
            enabled: false,
            decoration: InputDecoration(
              labelText: context.l10n.otpFieldPeriod,
              suffixText: context.l10n.otpSecondsSuffix,
            ),
          ),
        const SizedBox(height: 16),
        TagsField(
          tags: d.tags,
          onAdd: widget.controller.addTag,
          onRemove: widget.controller.removeTag,
          addLabel: context.l10n.otpFieldTag,
        ),
        const SizedBox(height: 16),
        SwitchListTile(
          title: Text(context.l10n.otpFieldFavorite),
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

  String _algorithmLabel(OtpAlgorithm a) => switch (a) {
    OtpAlgorithm.sha1 => context.l10n.otpAlgorithmSha1,
    OtpAlgorithm.sha256 => context.l10n.otpAlgorithmSha256,
    OtpAlgorithm.sha512 => context.l10n.otpAlgorithmSha512,
  };

  String? _secretError() {
    final key = widget.state.errors[OtpEditField.secret];
    if (key == null) return null;
    return key == 'validationRequired'
        ? context.l10n.validationRequired
        : context.l10n.otpSecretInvalid;
  }

  Future<void> _copySecret() async {
    final value = widget.state.draft.secret.value;
    if (value.isEmpty) return;
    final text = context.l10n.copied;
    await ref
        .read(clipboardServiceProvider)
        .copySensitive(widget.state.draft.secret);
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
