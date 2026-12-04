import 'package:safebox/app/l10n/app_localizations.dart';

String biometricsMessage(AppLocalizations s, String key) => switch (key) {
  'fieldRequired' => s.fieldRequired,
  'biometricsUnavailable' => s.biometricsUnavailable,
  'biometricsCancelled' => s.biometricsCancelled,
  'biometricsLocked' => s.biometricsLocked,
  'biometricsNotEnabled' => s.biometricsNotEnabled,
  'biometricsStale' => s.biometricsStale,
  'biometricsStorageFailed' => s.biometricsStorageFailed,
  'biometricsWrongPassword' => s.biometricsWrongPassword,
  'settingsSaveFailed' => s.settingsSaveFailed,
  _ => s.biometricsFailed,
};
