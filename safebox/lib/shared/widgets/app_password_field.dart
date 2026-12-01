import 'package:flutter/material.dart';

/// Поле пароля: toggle show/hide + copy + clear.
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
  });

  final TextEditingController controller;
  final Function(String value) onChanged;
  final String label;
  final String? errorText;
  final VoidCallback? onCopy;
  final VoidCallback? onClear;
  final VoidCallback? onGenerate;
  final bool readOnly;

  @override
  State<AppPasswordField> createState() => _AppPasswordFieldState();
}

class _AppPasswordFieldState extends State<AppPasswordField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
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
                tooltip: MaterialLocalizations.of(
                  context,
                ).openAppDrawerTooltip, // TODO: заглушка; в l10n будет свой ключ
                icon: const Icon(Icons.casino_outlined),
                onPressed: widget.readOnly ? null : widget.onGenerate,
              ),
            IconButton(
              tooltip: _obscure ? 'Показать' : 'Скрыть',
              icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility),
              onPressed: () => setState(() => _obscure = !_obscure),
            ),
            if (widget.onCopy != null)
              IconButton(
                tooltip: 'Копировать',
                icon: const Icon(Icons.copy_outlined),
                onPressed: widget.onCopy,
              ),
            if (!widget.readOnly && widget.onClear != null)
              IconButton(
                tooltip: 'Очистить',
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
      maxLines: 1,
    );
  }
}
