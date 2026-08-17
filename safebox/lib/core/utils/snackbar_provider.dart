import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:safebox/app/l10n/strings.dart';
import 'package:safebox/core/logging/app_logger.dart';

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
              style: const TextStyle(color: Colors.white),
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
    Colors.blue,
    const Duration(seconds: 3),
  );

  static ScaffoldFeatureController<SnackBar, SnackBarClosedReason> showSuccess(
    BuildContext context,
    String text,
  ) => showBase(
    context,
    text,
    Icons.done,
    Colors.green,
    const Duration(seconds: 3),
  );

  static ScaffoldFeatureController<SnackBar, SnackBarClosedReason> showWarning(
    BuildContext context,
    String text,
  ) => showBase(
    context,
    text,
    Icons.warning,
    Colors.orange,
    const Duration(seconds: 5),
  );

  static ScaffoldFeatureController<SnackBar, SnackBarClosedReason> showError(
    BuildContext context,
    Object error,
  ) => ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Row(
        spacing: 8.0,
        children: [
          const Icon(Icons.error),
          Expanded(
            child: Text(
              '$error',
              overflow: TextOverflow.ellipsis,
              maxLines: 5,
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
      backgroundColor: Colors.red,
      action: SnackBarAction(
        label: Strings.of(context).copy,
        textColor: Colors.white,
        onPressed: () async {
          final message = error.toString();
          AppLogger.info('SHOW ERROR: $message');
          final data = ClipboardData(text: message);
          await Clipboard.setData(data);
        },
      ),
    ),
  );
}
