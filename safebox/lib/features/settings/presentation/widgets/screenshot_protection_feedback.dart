import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/core/platform/screenshot_protection.dart';
import 'package:safebox/core/utils/app_restart.dart';
import 'package:safebox/features/settings/presentation/widgets/settings_feedback.dart';

/// UI-реакция на результат применения защиты скриншотов:
/// applied — тихо; unsupported — snackbar (только при включении);
/// failed — snackbar; requiresRestart — диалог «Перезапустить / Позже».
Future<void> showScreenshotProtectionFeedback(
  BuildContext context,
  ScreenshotProtectionStatus status, {
  required bool enabled,
}) async {
  if (!context.mounted) return;
  switch (status) {
    case ScreenshotProtectionStatus.applied:
      return;
    case ScreenshotProtectionStatus.failed:
      showSettingsMessage(context, context.l10n.screenshotProtectionApplyError);
    case ScreenshotProtectionStatus.unsupported:
      if (enabled) {
        showSettingsMessage(
          context,
          context.l10n.screenshotProtectionUnsupported,
        );
      }
    case ScreenshotProtectionStatus.requiresRestart:
      final restart = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(dialogContext.l10n.screenshotProtectionRestartTitle),
          content: Text(dialogContext.l10n.screenshotProtectionRestartMessage),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(dialogContext.l10n.screenshotProtectionRestartLater),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(dialogContext.l10n.screenshotProtectionRestartNow),
            ),
          ],
        ),
      );
      if (restart == true) await restartApp();
  }
}
