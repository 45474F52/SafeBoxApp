import 'package:flutter/material.dart';
import 'package:safebox/app/l10n/app_locales.dart';
import 'package:safebox/models/settings/setting.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract final class AppSettings {
  static final _prefs = SharedPreferencesAsync();

  static Future<void> load() => Future.wait([
    biometricsEnabled.reCache(),
    autolockEnabled.reCache(),
    autolockTime.reCache(),
    themeMode.reCache(),
    locale.reCache(),
    notificationsEnabled.reCache(),
    deactivateSession.reCache(),
    useSecureKeyboard.reCache(),
    accentColor.reCache(),
    allowScreenshots.reCache(),
    autoclearClipboard.reCache(),
    clearDelay.reCache(),
  ], eagerError: true);

  static Future<void> clear()  => Future.wait([
    biometricsEnabled.clear(),
    autolockEnabled.clear(),
    autolockTime.clear(),
    themeMode.clear(),
    locale.clear(),
    notificationsEnabled.clear(),
    deactivateSession.clear(),
    useSecureKeyboard.clear(),
    accentColor.clear(),
    allowScreenshots.clear(),
    autoclearClipboard.clear(),
    clearDelay.clear(),
  ], eagerError: true);

  static final biometricsEnabled = Setting(
    key: 'sb_prefs_biometrics',
    getFn: _prefs.getBool,
    setFn: _prefs.setBool,
    defaultValue: false,
  );

  static final autolockEnabled = Setting(
    key: 'sb_prefs_autolock',
    getFn: _prefs.getBool,
    setFn: _prefs.setBool,
    defaultValue: false,
  );

  static final autolockTime = Setting(
    key: 'sb_prefs_autolocktime',
    getFn: _prefs.getString,
    setFn: _prefs.setString,
    defaultValue: '5',
  );

  static final themeMode = Setting(
    key: 'sb_prefs_thememode',
    getFn: (k) async => ThemeMode.values[await _prefs.getInt(k) ?? 0],
    setFn: (k, v) => _prefs.setInt(k, v.index),
    defaultValue: ThemeMode.values.first,
  );

  static final locale = Setting(
    key: 'sb_prefs_locale',
    getFn: (k) async {
      final localeStr = await _prefs.getStringList(k);
      final language = localeStr?.first;
      final country = localeStr?.last;
      if (language != null && country != null) {
        return Locale(language, country.isEmpty ? null : country);
      }
      return AppLocales.defaultLocale;
    },
    setFn: (k, v) {
      final language = v.languageCode;
      final country = v.countryCode ?? '';
      return _prefs.setStringList(k, [language, country]);
    },
    defaultValue: AppLocales.defaultLocale,
  );

  static final notificationsEnabled = Setting(
    key: 'sb_prefs_notifications',
    getFn: _prefs.getBool,
    setFn: _prefs.setBool,
    defaultValue: false,
  );

  static final deactivateSession = Setting(
    key: 'sb_prefs_deactivateSession',
    getFn: _prefs.getBool,
    setFn: _prefs.setBool,
    defaultValue: false,
  );

  static final useSecureKeyboard = Setting(
    key: 'sb_prefs_useSecureKeyboard',
    getFn: _prefs.getBool,
    setFn: _prefs.setBool,
    defaultValue: true,
  );

  static final accentColor = Setting(
    key: 'sb_prefs_accentColor',
    getFn: _prefs.getString,
    setFn: _prefs.setString,
    defaultValue: 'purple',
  );

  static final allowScreenshots = Setting(
    key: 'sb_prefs_allowScreenshots',
    getFn: _prefs.getBool,
    setFn: _prefs.setBool,
    defaultValue: false,
  );

  static final autoclearClipboard = Setting(
    key: 'sb_prefs_autoclearClipboard',
    getFn: _prefs.getBool,
    setFn: _prefs.setBool,
    defaultValue: false,
  );

  static final clearDelay = Setting(
    key: 'sb_prefs_clearDelay',
    getFn: _prefs.getInt,
    setFn: _prefs.setInt,
    defaultValue: 2,
  );
}
