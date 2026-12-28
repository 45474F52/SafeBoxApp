import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/domain/repositories/biometrics_repository.dart';

bool _faceOnly(Set<BiometricKind> kinds) =>
    kinds.contains(BiometricKind.face) &&
    !kinds.contains(BiometricKind.fingerprint);

bool _fingerprintOnly(Set<BiometricKind> kinds) =>
    kinds.contains(BiometricKind.fingerprint) &&
    !kinds.contains(BiometricKind.face);

/// Подпись кнопки входа (Android). Windows — отдельная строка Windows Hello.
String biometricsLoginLabel(AppLocalizations s, Set<BiometricKind> kinds) {
  if (_faceOnly(kinds)) return s.loginWithFace;
  if (_fingerprintOnly(kinds)) return s.loginWithFingerprint;
  return s.loginWithBiometricsGeneric;
}

/// Заголовок тумблера в настройках (Android).
String biometricsSettingsLabel(AppLocalizations s, Set<BiometricKind> kinds) {
  if (_faceOnly(kinds)) return s.settingsFaceUnlock;
  if (_fingerprintOnly(kinds)) return s.settingsFingerprint;
  return s.settingsBiometricsGeneric;
}

/// Icons.biometric в Flutter нет: face/fingerprint/замок для смешанного типа.
IconData biometricsIcon(Set<BiometricKind> kinds) {
  if (_faceOnly(kinds)) return Icons.face;
  if (_fingerprintOnly(kinds)) return Icons.fingerprint;
  return Icons.lock_person;
}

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
