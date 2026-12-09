import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/l10n/app_localizations.dart';

/// Защищённое поле ввода для Sensitive (пароли, CVV, TOTP-секрет,
/// мастер-пароль). Блокирует подсказки, автокоррекцию, autofill и
/// персонализированное обучение IME.
class AppSecureField extends StatefulWidget {
  const AppSecureField({
    super.key,
    required this.controller,
    required this.label,
    required this.onChanged,
    this.errorText,
    this.helperText,
    this.hint,
    this.onCopy,
    this.onClear,
    this.onGenerate,
    this.readOnly = false,
    this.autofocus = false,
    this.textInputAction,
    this.enabled = true,
    this.validator,
    this.onFieldSubmitted,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String label;
  final String? errorText;
  final String? helperText;
  final String? hint;
  final VoidCallback? onCopy;
  final VoidCallback? onClear;
  final VoidCallback? onGenerate;
  final bool readOnly;
  final bool autofocus;
  final TextInputAction? textInputAction;
  final bool enabled;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onFieldSubmitted;

  @override
  State<AppSecureField> createState() => _AppSecureFieldState();
}

class _AppSecureFieldState extends State<AppSecureField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final s = AppLocalizations.of(context);

    return AutofillGroup(
      onDisposeAction: AutofillContextAction.cancel,
      child: TextFormField(
        controller: widget.controller,
        onChanged: widget.onChanged,
        obscureText: _obscure,
        readOnly: widget.readOnly,
        autofocus: widget.autofocus,
        textInputAction: widget.textInputAction,
        enabled: widget.enabled,
        maxLines: 1,
        validator: widget.validator,
        onFieldSubmitted: widget.onFieldSubmitted,

        enableSuggestions: false,
        autocorrect: false,
        keyboardType: TextInputType.visiblePassword,
        autofillHints: const [],
        enableIMEPersonalizedLearning: false,

        decoration: InputDecoration(
          labelText: widget.label,
          hintText: widget.hint,
          errorText: widget.errorText,
          helperText: widget.helperText,
          suffixIcon: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.onGenerate != null)
                IconButton(
                  tooltip: s.fieldGenerate,
                  icon: const Icon(Icons.casino_outlined),
                  onPressed: widget.readOnly ? null : widget.onGenerate,
                ),
              IconButton(
                tooltip: _obscure ? s.fieldShow : s.fieldHide,
                icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility),
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
              if (widget.onCopy != null)
                IconButton(
                  tooltip: s.fieldCopy,
                  icon: const Icon(Icons.copy_outlined),
                  onPressed: widget.onCopy,
                ),
              if (!widget.readOnly && widget.onClear != null)
                IconButton(
                  tooltip: s.fieldClear,
                  icon: const Icon(Icons.close),
                  color: scheme.onSurfaceVariant,
                  onPressed: widget.onClear,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
