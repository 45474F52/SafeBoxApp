import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/l10n/app_localizations.dart';

void showSettingsMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

Future<void> saveSetting(
  BuildContext context,
  Future<bool> Function() action,
) async {
  final l10n = AppLocalizations.of(context);
  final ok = await action();
  if (!context.mounted || ok) return;
  showSettingsMessage(context, l10n.settingsSaveFailed);
}
