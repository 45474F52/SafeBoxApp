import 'package:flutter/material.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/app/settings/app_settings.dart';

class ThemeProvider with ChangeNotifier {
  ThemeMode _themeMode = AppSettings.themeMode.cached;
  
  ThemeMode get theme => _themeMode;

  set theme(ThemeMode mode) {
    _themeMode = mode;
    AppSettings.themeMode.set(mode);
    notifyListeners();
  }

  String getName(AppLocalizations strings, ThemeMode theme) {
    switch (theme) {
      case ThemeMode.system:
        return strings.themeSystem;
      case ThemeMode.light:
        return strings.themeLight;
      case ThemeMode.dark:
        return strings.themeDark;
      }
  }
}
