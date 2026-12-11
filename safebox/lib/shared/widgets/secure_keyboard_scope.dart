import 'package:material_ui/material_ui.dart';

/// Флаг «своя клавиатура для секретных полей» из настроек.
/// Инжектится в app-слое (composition root), shared остаётся dumb.
class SecureKeyboardScope extends InheritedWidget {
  const SecureKeyboardScope({
    super.key,
    required this.enabled,
    required super.child,
  });

  final bool enabled;

  /// Без scope — fail-safe: защита включена.
  static bool enabledOf(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<SecureKeyboardScope>()
          ?.enabled ??
      true;

  @override
  bool updateShouldNotify(SecureKeyboardScope oldWidget) =>
      enabled != oldWidget.enabled;
}
