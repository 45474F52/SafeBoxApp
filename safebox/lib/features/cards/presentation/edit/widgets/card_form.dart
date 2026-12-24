import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/core/utils/sensitive.dart';
import 'package:safebox/features/cards/presentation/edit/cards_edit_controller.dart';
import 'package:safebox/features/cards/presentation/edit/cards_edit_view_state.dart';
import 'package:safebox/shared/widgets/app_secure_field.dart';
import 'package:safebox/shared/widgets/app_text_field.dart';
import 'package:safebox/shared/widgets/tags_field.dart';

class CardForm extends ConsumerStatefulWidget {
  const CardForm({super.key, required this.state, required this.controller});

  final CardsEditViewState state;
  final CardsEditController controller;

  @override
  ConsumerState<CardForm> createState() => _CardFormState();
}

class _CardFormState extends ConsumerState<CardForm> {
  late final TextEditingController _numberCtl;
  late final TextEditingController _expiryCtl;
  late final TextEditingController _cvvCtl;
  late final TextEditingController _holderCtl;
  late final TextEditingController _bankCtl;
  late final TextEditingController _notesCtl;

  @override
  void initState() {
    super.initState();

    final d = widget.state.draft;

    _numberCtl = TextEditingController(text: _formatCardNumber(d.number.value));
    _expiryCtl = TextEditingController(text: d.expiry);
    _cvvCtl = TextEditingController(text: d.cvv?.value ?? '');
    _holderCtl = TextEditingController(text: d.holderName);
    _bankCtl = TextEditingController(text: d.bank);
    _notesCtl = TextEditingController(text: d.notes?.value ?? '');
  }

  @override
  void dispose() {
    _numberCtl.dispose();
    _expiryCtl.dispose();
    _cvvCtl.dispose();
    _holderCtl.dispose();
    _bankCtl.dispose();
    _notesCtl.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant CardForm oldWidget) {
    super.didUpdateWidget(oldWidget);

    final d = widget.state.draft;

    _sync(_numberCtl, _formatCardNumber(d.number.value));
    _sync(_expiryCtl, d.expiry);
    _sync(_cvvCtl, d.cvv?.value ?? '');
    _sync(_holderCtl, d.holderName);
    _sync(_bankCtl, d.bank);
    _sync(_notesCtl, d.notes?.value ?? '');
  }

  @override
  Widget build(BuildContext context) {
    final errors = widget.state.errors;

    return ListView(
      padding: const EdgeInsets.all(16),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      children: [
        AppSecureField(
          controller: _numberCtl,
          label: context.l10n.cardsFieldNumber,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.next,
          autofocus: widget.state.mode == CardsEditMode.create,
          errorText: _errorText(errors[CardEditField.number]),
          onChanged: _onNumberChanged,
        ),
        const SizedBox(height: 16),
        AppTextField(
          controller: _expiryCtl,
          label: context.l10n.cardsFieldExpiry,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.next,
          errorText: _errorText(errors[CardEditField.expiry]),
          onChanged: _onExpiryChanged,
        ),
        const SizedBox(height: 16),
        AppSecureField(
          controller: _cvvCtl,
          label: context.l10n.cardsFieldCvv,
          keyboardType: TextInputType.number,
          errorText: _errorText(errors[CardEditField.cvv]),
          onChanged: _onCvvChanged,
          onClear: () {
            _cvvCtl.clear();
            widget.controller.setCvv(null);
          },
        ),
        const SizedBox(height: 16),
        AppTextField(
          controller: _holderCtl,
          label: context.l10n.cardsFieldHolder,
          textInputAction: TextInputAction.next,
          onChanged: (value) {
            widget.controller.setHolderName(value);
          },
        ),
        const SizedBox(height: 16),
        AppTextField(
          controller: _bankCtl,
          label: context.l10n.cardsFieldBank,
          textInputAction: TextInputAction.next,
          onChanged: (value) {
            widget.controller.setBank(value);
          },
        ),
        const SizedBox(height: 16),
        AppTextField(
          controller: _notesCtl,
          label: context.l10n.cardsFieldNotes,
          maxLines: 4,
          minLines: 2,
          sensitive: true,
          onChanged: (value) {
            widget.controller.setNotes(Sensitive(value));
          },
        ),
        const SizedBox(height: 16),
        TagsField(
          tags: widget.state.draft.tags,
          onAdd: widget.controller.addTag,
          onRemove: widget.controller.removeTag,
          addLabel: context.l10n.cardsFieldTag,
        ),
        const SizedBox(height: 16),
        SwitchListTile(
          title: Text(context.l10n.cardsFieldFavorite),
          value: widget.state.draft.favorite,
          onChanged: (_) => widget.controller.toggleFavorite(),
          contentPadding: EdgeInsets.zero,
        ),
      ],
    );
  }

  void _onNumberChanged(String value) {
    final formatted = _formatCardNumber(value);

    if (_numberCtl.text != formatted) {
      _numberCtl.value = TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(offset: formatted.length),
      );
    }

    widget.controller.setNumber(Sensitive(formatted));
    widget.controller.clearError(CardEditField.number);
  }

  void _onExpiryChanged(String value) {
    final formatted = _formatExpiry(value);

    if (_expiryCtl.text != formatted) {
      _expiryCtl.value = TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(offset: formatted.length),
      );
    }

    widget.controller.setExpiry(formatted);
    widget.controller.clearError(CardEditField.expiry);
  }

  void _onCvvChanged(String value) {
    final formatted = _formatCvv(value);

    if (_cvvCtl.text != formatted) {
      _cvvCtl.value = TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(offset: formatted.length),
      );
    }

    widget.controller.setCvv(formatted.isEmpty ? null : Sensitive(formatted));
    widget.controller.clearError(CardEditField.cvv);
  }

  String? _errorText(String? key) {
    if (key == null) return null;

    switch (key) {
      case 'validationRequired':
        return context.l10n.validationRequired;
      case 'cardsValidationLuhn':
        return context.l10n.cardsValidationLuhn;
      case 'cardsValidationExpiry':
        return context.l10n.cardsValidationExpiry;
      case 'cardsValidationCvv':
        return context.l10n.cardsValidationCvv;
      default:
        return key;
    }
  }

  void _sync(TextEditingController ctl, String value) {
    if (ctl.text == value) return;

    ctl.value = TextEditingValue(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
    );
  }

  String _digits(String value) => value.replaceAll(RegExp(r'\D'), '');

  String _formatCardNumber(String value) {
    final digits = _digits(value);
    final limited = digits.length > 19 ? digits.substring(0, 19) : digits;

    if (limited.isEmpty) return '';

    final buffer = StringBuffer();

    for (var i = 0; i < limited.length; i++) {
      if (i > 0 && i % 4 == 0) buffer.write(' ');
      buffer.write(limited[i]);
    }

    return buffer.toString();
  }

  String _formatExpiry(String value) {
    final digits = _digits(value);
    final limited = digits.length > 4 ? digits.substring(0, 4) : digits;

    if (limited.isEmpty) return '';
    if (limited.length <= 2) return limited;

    return '${limited.substring(0, 2)}/${limited.substring(2)}';
  }

  String _formatCvv(String value) {
    final digits = _digits(value);
    return digits.length > 4 ? digits.substring(0, 4) : digits;
  }
}
