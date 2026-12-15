import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/core/utils/platform_extensions.dart';
import 'package:safebox/shared/widgets/secure_keyboard.dart';
import 'package:safebox/shared/widgets/secure_keyboard_scope.dart';

/// Защищённое поле ввода для Sensitive (пароли, CVV, TOTP-секрет,
/// мастер-пароль, номер карты).
///
/// Mobile + secureKeyboardEnabled: своя клавиатура, системный IME
/// не открывается (TextInputType.none). Desktop / выключенный тумблер:
/// системная клавиатура с жёстким отключением подсказок, автокоррекции,
/// autofill и обучения IME.
///
/// [obscure] — стартовое состояние скрытия, [showToggle] — кнопка показа.
/// Для «не секрет, но нельзя запоминать» (мнемоника):
/// obscure: false, showToggle: false — всегда системная клавиатура.
class AppSecureField extends StatefulWidget {
  const AppSecureField({
    super.key,
    required this.controller,
    required this.label,
    this.onChanged,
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
    this.maxLines = 1,
    this.keyboardType = TextInputType.visiblePassword,
    this.obscure = true,
    this.showToggle = true,
    this.extraSuffix,
  });

  final TextEditingController controller;
  final ValueChanged<String>? onChanged;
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

  /// Игнорируется, пока текст скрыт: obscureText требует maxLines == 1.
  final int maxLines;

  /// visiblePassword по умолчанию; для number/CVV передаём numeric.
  final TextInputType keyboardType;

  final bool obscure;
  final bool showToggle;

  /// Доп. кнопка в suffix (например, QR-сканер TOTP).
  final Widget? extraSuffix;

  @override
  State<AppSecureField> createState() => _AppSecureFieldState();
}

class _AppSecureFieldState extends State<AppSecureField> {
  late final FocusNode _focusNode = FocusNode();
  late bool _obscure = widget.obscure;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChanged);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChanged);
    _focusNode.dispose();
    super.dispose();
  }

  void _onFocusChanged() => setState(() {});

  bool get _useCustomKeyboard =>
      widget.obscure &&
      !widget.readOnly &&
      widget.enabled &&
      PlatformExtensions.isMobile &&
      SecureKeyboardScope.enabledOf(context);

  /// Вставка символа в позицию курсора/замену выделения.
  void _insert(String ch) {
    final value = widget.controller.value;
    final text = value.text;
    final sel = value.selection;
    final start = sel.isValid ? sel.start : text.length;
    final end = sel.isValid ? sel.end : text.length;
    _apply(text.replaceRange(start, end, ch), start + ch.length);
  }

  void _backspace() {
    final value = widget.controller.value;
    final text = value.text;
    final sel = value.selection;

    if (!sel.isValid) {
      if (text.isEmpty) return;
      _apply(text.substring(0, text.length - 1), text.length - 1);
      return;
    }
    if (!sel.isCollapsed) {
      _apply(text.replaceRange(sel.start, sel.end, ''), sel.start);
      return;
    }
    var start = sel.start;
    if (start == 0) return;
    // Surrogate pair: удаляем эмодзи/символ целиком.
    final prev = text.codeUnitAt(start - 1);
    start -= (prev >= 0xDC00 && prev <= 0xDFFF && start >= 2) ? 2 : 1;
    _apply(text.replaceRange(start, sel.start, ''), start);
  }

  void _apply(String next, int cursor) {
    widget.controller.value = TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: cursor),
      composing: TextRange.empty,
    );
    widget.onChanged?.call(next);
  }

  void _finish() {
    _focusNode.unfocus();
    widget.onFieldSubmitted?.call(widget.controller.text);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final custom = _useCustomKeyboard;
    final showKeyboard = custom && _focusNode.hasFocus;

    final suffix = <Widget>[
      if (widget.extraSuffix != null) widget.extraSuffix!,
      if (widget.onGenerate != null)
        IconButton(
          tooltip: context.l10n.fieldGenerate,
          icon: const Icon(Icons.casino_outlined),
          onPressed: widget.readOnly ? null : widget.onGenerate,
        ),
      if (widget.showToggle)
        IconButton(
          tooltip: _obscure ? context.l10n.fieldShow : context.l10n.fieldHide,
          icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility),
          onPressed: () => setState(() => _obscure = !_obscure),
        ),
      if (widget.onCopy != null)
        IconButton(
          tooltip: context.l10n.fieldCopy,
          icon: const Icon(Icons.copy_outlined),
          onPressed: widget.onCopy,
        ),
      if (!widget.readOnly && widget.onClear != null)
        IconButton(
          tooltip: context.l10n.fieldClear,
          icon: const Icon(Icons.close),
          color: scheme.onSurfaceVariant,
          onPressed: widget.onClear,
        ),
    ];

    final field = TextFormField(
      controller: widget.controller,
      focusNode: _focusNode,
      onChanged: widget.onChanged,
      obscureText: _obscure,
      readOnly: widget.readOnly,
      autofocus: widget.autofocus,
      textInputAction: widget.textInputAction,
      enabled: widget.enabled,
      maxLines: _obscure ? 1 : widget.maxLines,
      validator: widget.validator,
      onFieldSubmitted: widget.onFieldSubmitted,
      keyboardType: custom ? TextInputType.none : widget.keyboardType,
      enableSuggestions: false,
      autocorrect: false,
      autofillHints: null,
      enableIMEPersonalizedLearning: false,
      smartDashesType: SmartDashesType.disabled,
      smartQuotesType: SmartQuotesType.disabled,
      decoration: InputDecoration(
        labelText: widget.label,
        hintText: widget.hint,
        errorText: widget.errorText,
        helperText: widget.helperText,
        suffixIcon: suffix.isEmpty
            ? null
            : Row(mainAxisSize: MainAxisSize.min, children: suffix),
      ),
    );

    if (!showKeyboard) return field;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        field,
        const SizedBox(height: 8),
        SecureKeyboard(
          onChar: _insert,
          onBackspace: _backspace,
          onDone: _finish,
        ),
      ],
    );
  }
}
