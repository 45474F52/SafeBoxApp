import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/core/utils/platform_extensions.dart';
import 'package:safebox/shared/widgets/secure_keyboard.dart';
import 'package:safebox/shared/widgets/secure_keyboard_scope.dart';

/// Защищённое поле ввода для Sensitive (пароли, CVV, TOTP-секрет,
/// мастер-пароль, номер карты).
///
/// На узких окнах (мобильные ≤400) генерация/копирование/очистка
/// уходят в меню «⋮», чтобы не сдавливать подпись поля.
/// Внимание: внутри НЕ может быть LayoutBuilder/IntrinsicWidth-зависимых
/// виджетов — поле используется в AlertDialog, который меряет контент
/// через интринсики.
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
  /// Ширина ОКНА, ниже которой суффикс-действия сворачиваются в меню.
  /// Поле на мобильных = окно − 32, т.е. 400 ≈ поле 368.
  static const _compactWindowWidth = 400.0;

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
    final custom = _useCustomKeyboard;
    final showKeyboard = custom && _focusNode.hasFocus;
    final field = _buildField(context);
    if (!showKeyboard) return field;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        field,
        AnimatedSize(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 8),
              SecureKeyboard(
                onChar: _insert,
                onBackspace: _backspace,
                onDone: _finish,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildField(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final custom = _useCustomKeyboard;
    final l10n = context.l10n;

    final generate = widget.onGenerate == null
        ? null
        : _FieldAction(
            icon: Icons.casino_outlined,
            label: l10n.fieldGenerate,
            onPressed: widget.readOnly ? null : widget.onGenerate,
          );
    final copy = widget.onCopy == null
        ? null
        : _FieldAction(
            icon: Icons.copy_outlined,
            label: l10n.fieldCopy,
            onPressed: widget.onCopy,
          );
    final clear = (!widget.readOnly && widget.onClear != null)
        ? _FieldAction(
            icon: Icons.close,
            label: l10n.fieldClear,
            onPressed: widget.onClear,
            color: scheme.onSurfaceVariant,
          )
        : null;

    final menuActions = <_FieldAction>[?generate, ?copy, ?clear];

    // MediaQuery вместо LayoutBuilder: поле живёт в AlertDialog'ах,
    // а они меряют контент интринсиками — LayoutBuilder там падает.
    final windowWidth =
        MediaQuery.maybeSizeOf(context)?.width ?? double.infinity;
    final compact = windowWidth < _compactWindowWidth && menuActions.length > 1;

    Widget iconButton(_FieldAction a) => IconButton(
      tooltip: a.label,
      icon: Icon(a.icon),
      color: a.color,
      constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
      onPressed: a.onPressed,
    );

    final suffix = <Widget>[
      if (widget.extraSuffix != null) widget.extraSuffix!,
      if (generate != null && !compact) iconButton(generate),
      if (widget.showToggle)
        IconButton(
          tooltip: _obscure ? l10n.fieldShow : l10n.fieldHide,
          icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility),
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          onPressed: () => setState(() => _obscure = !_obscure),
        ),
      if (copy != null && !compact) iconButton(copy),
      if (clear != null && !compact) iconButton(clear),
      if (compact)
        PopupMenuButton<int>(
          tooltip: l10n.moreActions,
          icon: const Icon(Icons.more_vert),
          onSelected: (i) => menuActions[i].onPressed?.call(),
          itemBuilder: (_) => [
            for (var i = 0; i < menuActions.length; i++)
              PopupMenuItem<int>(
                value: i,
                enabled: menuActions[i].onPressed != null,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      menuActions[i].icon,
                      size: 20,
                      color: menuActions[i].color ?? scheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 12),
                    Text(menuActions[i].label),
                  ],
                ),
              ),
          ],
        ),
    ];

    return TextFormField(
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
  }
}

class _FieldAction {
  const _FieldAction({
    required this.icon,
    required this.label,
    this.onPressed,
    this.color,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final Color? color;
}
