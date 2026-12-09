import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/domain/entities/app_settings.dart';

extension AppAccentColorPalette on AppAccentColor {
  Color get color => switch (this) {
    AppAccentColor.purple => const Color(0xFF6750A4),
    AppAccentColor.indigo => const Color(0xFF303F9F),
    AppAccentColor.blue => const Color(0xFF1976D2),
    AppAccentColor.teal => const Color(0xFF00796B),
    AppAccentColor.green => const Color(0xFF388E3C),
    AppAccentColor.orange => const Color(0xFFF57C00),
    AppAccentColor.red => const Color(0xFFD32F2F),
    AppAccentColor.pink => const Color(0xFFC2185B),
  };

  String label(AppLocalizations s) => switch (this) {
    AppAccentColor.purple => s.accentPurple,
    AppAccentColor.indigo => s.accentIndigo,
    AppAccentColor.blue => s.accentBlue,
    AppAccentColor.teal => s.accentTeal,
    AppAccentColor.green => s.accentGreen,
    AppAccentColor.orange => s.accentOrange,
    AppAccentColor.red => s.accentRed,
    AppAccentColor.pink => s.accentPink,
  };
}
