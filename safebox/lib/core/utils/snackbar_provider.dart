import 'package:flutter/material.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/app/theme/app_colors.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/services/clipboard_service.dart';

abstract class SnackBarProvider {
  static ScaffoldFeatureController<SnackBar, SnackBarClosedReason> show(
    BuildContext context,
    SnackBar snackBar, {
    AnimationStyle? snackBarAnimationStyle,
  }) {
    return ScaffoldMessenger.of(
      context,
    ).showSnackBar(snackBar, snackBarAnimationStyle: snackBarAnimationStyle);
  }

  static ScaffoldFeatureController<SnackBar, SnackBarClosedReason> showSimple(
    BuildContext context,
    String text,
  ) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  static ScaffoldFeatureController<SnackBar, SnackBarClosedReason> showBase(
    BuildContext context,
    String text,
    IconData icon,
    Color background,
    Duration duration,
  ) => show(
    context,
    SnackBar(
      content: Row(
        spacing: 8.0,
        children: [
          Icon(icon),
          Expanded(
            child: Text(
              text,
              overflow: TextOverflow.ellipsis,
              maxLines: 3,
              style: TextStyle(color: context.colors.textOnPrimary),
            ),
          ),
        ],
      ),
      backgroundColor: background,
      duration: duration,
      dismissDirection: DismissDirection.horizontal,
    ),
  );

  static ScaffoldFeatureController<SnackBar, SnackBarClosedReason> showInfo(
    BuildContext context,
    String text,
  ) => showBase(
    context,
    text,
    Icons.info,
    context.colors.infoContainer,
    const Duration(seconds: 3),
  );

  static ScaffoldFeatureController<SnackBar, SnackBarClosedReason> showSuccess(
    BuildContext context,
    String text,
  ) => showBase(
    context,
    text,
    Icons.done,
    context.colors.successContainer,
    const Duration(seconds: 3),
  );

  static ScaffoldFeatureController<SnackBar, SnackBarClosedReason> showWarning(
    BuildContext context,
    String text,
  ) => showBase(
    context,
    text,
    Icons.warning,
    context.colors.warningContainer,
    const Duration(seconds: 5),
  );

  static ScaffoldFeatureController<SnackBar, SnackBarClosedReason> showError(
    BuildContext context,
    Object error,
  ) => show(
    context,
    SnackBar(
      content: Row(
        spacing: 8.0,
        children: [
          Icon(Icons.error, color: context.colors.iconError),
          Expanded(
            child: Text(
              '$error',
              overflow: TextOverflow.ellipsis,
              maxLines: 5,
              style: TextStyle(color: context.colors.textOnErrorContainer),
            ),
          ),
        ],
      ),
      backgroundColor: context.colors.errorContainer,
      showCloseIcon: true,
      closeIconColor: context.colors.textOnErrorContainer,
      dismissDirection: DismissDirection.horizontal,
      action: SnackBarAction(
        label: AppLocalizations.of(context).copy,
        textColor: context.colors.textOnErrorContainer,
        onPressed: () async {
          final message = error.toString();
          AppLogger.info('SHOW ERROR: $message');
          await ClipboardService.instance.copy(message);
        },
      ),
    ),
  );
}
