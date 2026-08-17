import 'package:local_auth_platform_interface/types/auth_exception.dart';
import 'package:safebox/app/l10n/app_localizations.dart';

class BiometricsException implements Exception {
  final String _message;

  const BiometricsException(this._message);

  @override
  String toString() => _message;

  factory BiometricsException.code(LocalAuthException e, AppLocalizations strings) {
    return switch (e.code) {
      LocalAuthExceptionCode.noBiometricHardware => BiometricsException(strings.authExNoBiometricHardware),
      LocalAuthExceptionCode.noBiometricsEnrolled => BiometricsException(strings.authExNoBiometricsEnrolled),
      LocalAuthExceptionCode.noCredentialsSet => BiometricsException(strings.authExNoCredentialsSet),
      LocalAuthExceptionCode.biometricHardwareTemporarilyUnavailable => BiometricsException(strings.authExBiometricHardwareTemporarilyUnavailable),
      LocalAuthExceptionCode.biometricLockout => BiometricsException(strings.authExBiometricLockout),
      LocalAuthExceptionCode.temporaryLockout => BiometricsException(strings.authExTemporaryLockout),
      LocalAuthExceptionCode.authInProgress => BiometricsException(strings.authExAuthInProgress),
      LocalAuthExceptionCode.deviceError => BiometricsException(strings.authExDeviceError),
      LocalAuthExceptionCode.timeout => BiometricsException(strings.authExTimeout),
      LocalAuthExceptionCode.systemCanceled => BiometricsException(strings.authExSystemCanceled),
      LocalAuthExceptionCode.userRequestedFallback => BiometricsException(strings.authExUserRequestedFallback),
      LocalAuthExceptionCode.userCanceled => BiometricsException(strings.authExUserCanceled),
      LocalAuthExceptionCode.uiUnavailable => BiometricsException(strings.authExUiUnavailable),
      LocalAuthExceptionCode.unknownError => BiometricsException(strings.authExUnknownError),
    };
  }
}
