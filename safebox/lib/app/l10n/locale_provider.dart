import 'package:flutter/material.dart';
import 'package:safebox/app/l10n/app_locales.dart';
import 'package:safebox/app/settings/app_settings.dart';

class LocaleProvider with ChangeNotifier {
  Locale _locale = AppSettings.locale.cached;

  Locale get locale => _locale;

  set locale(Locale value) {
    if (AppLocales.all.contains(value)) {
      _locale = value;
      AppSettings.locale.set(value);
      notifyListeners();
    }
  }
}
