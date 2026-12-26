import 'package:material_ui/material_ui.dart';

enum AppSnackBarType { info, success, error }

/// Единый SnackBar: цвета берутся из SnackBarThemeData
/// (inverseSurface / onInverseSurface), вручную фон не задаётся никогда.
/// Тип различается иконкой, а не цветом фона.
abstract final class AppSnackBar {
  static void show(
    BuildContext context,
    String message, {
    AppSnackBarType type = AppSnackBarType.info,
    String? actionLabel,
    VoidCallback? onAction,
    Duration duration = const Duration(seconds: 4),
  }) {
    final scheme = Theme.of(context).colorScheme;
    final icon = switch (type) {
      AppSnackBarType.success => Icons.check_circle_outline,
      AppSnackBarType.error => Icons.error_outline,
      AppSnackBarType.info => Icons.info_outline,
    };

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: duration,
          content: Row(
            children: [
              Icon(icon, size: 20, color: scheme.onInverseSurface),
              const SizedBox(width: 12),
              Expanded(child: Text(message)),
            ],
          ),
          action: (actionLabel != null && onAction != null)
              ? SnackBarAction(
                  label: actionLabel,
                  textColor: scheme.inversePrimary,
                  onPressed: onAction,
                )
              : null,
        ),
      );
  }

  static void info(BuildContext context, String message) =>
      show(context, message, type: AppSnackBarType.info);

  static void success(BuildContext context, String message) =>
      show(context, message, type: AppSnackBarType.success);

  static void error(BuildContext context, String message) =>
      show(context, message, type: AppSnackBarType.error);
}
