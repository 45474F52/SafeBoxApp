import 'package:material_ui/material_ui.dart';
import 'package:safebox/shared/widgets/app_secure_field.dart';

/// Поле секрета: toggle show/hide + copy + clear + generate.
class AppPasswordField extends StatelessWidget {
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
  final ValueChanged<String> onChanged;
  final String label;
  final String? errorText;
  final VoidCallback? onCopy;
  final VoidCallback? onClear;
  final VoidCallback? onGenerate;
  final bool readOnly;
  final bool autofocus;
  final TextInputAction? textInputAction;

  @override
  Widget build(BuildContext context) {
    return AppSecureField(
      controller: controller,
      label: label,
      onChanged: onChanged,
      errorText: errorText,
      onCopy: onCopy,
      onClear: onClear,
      onGenerate: onGenerate,
      readOnly: readOnly,
      autofocus: autofocus,
      textInputAction: textInputAction,
    );
  }
}
