import 'package:material_ui/material_ui.dart';

/// Обёртка над TextFormField: label + errorText + опциональный suffixIcon.
/// Dumb: примитивы + callbacks.
///
/// [sensitive] = true — политика секретных полей: без подсказок,
/// автокоррекции, autofill и обучения IME (как AppSecureField,
/// но без obscure/toggle — для многострочных заметок).
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.onChanged,
    this.hint,
    this.errorText,
    this.suffixIcon,
    this.obscureText = false,
    this.maxLines = 1,
    this.minLines,
    this.keyboardType,
    this.textInputAction,
    this.onSubmitted,
    this.autofocus = false,
    this.readOnly = false,
    this.sensitive = false,
  });

  final TextEditingController controller;
  final Function(String value) onChanged;
  final String label;
  final String? hint;
  final String? errorText;
  final Widget? suffixIcon;
  final bool obscureText;
  final int maxLines;
  final int? minLines;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final bool autofocus;
  final bool readOnly;
  final bool sensitive;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        errorText: errorText,
        suffixIcon: suffixIcon,
      ),
      onChanged: onChanged,
      obscureText: obscureText,
      maxLines: maxLines,
      minLines: minLines,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      onFieldSubmitted: onSubmitted,
      autofocus: autofocus,
      readOnly: readOnly,
      enableSuggestions: !sensitive,
      autocorrect: !sensitive,
      enableIMEPersonalizedLearning: !sensitive,
      autofillHints: sensitive ? const [] : null,
      smartDashesType: sensitive ? SmartDashesType.disabled : null,
      smartQuotesType: sensitive ? SmartQuotesType.disabled : null,
    );
  }
}
