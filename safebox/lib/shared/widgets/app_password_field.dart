import 'package:flutter/material.dart';
import 'package:safebox/app/l10n/app_localizations.dart';

/// Поле секрета: toggle show/hide + copy + clear + generate.
/// Dumb: принимает значение как String (раскрытие Sensitive — на границе UI).
/// Не логирует значение, не пишет в debug-консоль.
class AppPasswordField extends StatefulWidget {
  const AppPasswordField({
    super.key,
    required this.controller,
    required this.label,
    required this.onChanged,
    this.errorText,
    this.onCopy,
    this.onClear,
    this.onGenerate,
    this.readOnly = false,
    this.autofocus = false,
    this.textInputAction,
  });

  final TextEditingController controller;
  final Function(String value) onChanged;
  final String label;
  final String? errorText;
  final VoidCallback? onCopy;
  final VoidCallback? onClear;
  final VoidCallback? onGenerate;
  final bool readOnly;
  final bool autofocus;
  final TextInputAction? textInputAction;

  @override
  State<AppPasswordField> createState() => _AppPasswordFieldState();
}

class _AppPasswordFieldState extends State<AppPasswordField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final s = AppLocalizations.of(context);

    return TextFormField(
      controller: widget.controller,
      decoration: InputDecoration(
        labelText: widget.label,
        errorText: widget.errorText,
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
      onChanged: widget.onChanged,
      obscureText: _obscure,
      readOnly: widget.readOnly,
      autofocus: widget.autofocus,
      textInputAction: widget.textInputAction,
      maxLines: 1,
    );
  }
}