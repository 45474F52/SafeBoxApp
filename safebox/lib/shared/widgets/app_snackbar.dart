import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/theme/app_colors.dart';

enum AppSnackBarType { info, success, error }

/// Единый snackbar (Ц7). behavior/shape — из темы.
abstract final class AppSnackBar {
  static void show(
    BuildContext context,
    String message, {
    AppSnackBarType type = AppSnackBarType.info,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final (Color bg, Color fg) = switch (type) {
      AppSnackBarType.success => (
        AppColors.getSuccessContainer(context),
        AppColors.getSuccess(context),
      ),
      AppSnackBarType.error => (scheme.errorContainer, scheme.onErrorContainer),
      AppSnackBarType.info => (
        scheme.primaryContainer,
        scheme.onPrimaryContainer,
      ),
    };
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message, style: TextStyle(color: fg)),
          backgroundColor: bg,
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
