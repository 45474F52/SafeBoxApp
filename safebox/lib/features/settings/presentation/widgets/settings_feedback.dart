import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';

void showSettingsMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

Future<void> saveSetting(
  BuildContext context,
  Future<bool> Function() action,
) async {
  final ok = await action();
  if (!context.mounted || ok) return;
  showSettingsMessage(context, context.l10n.settingsSaveFailed);
}
