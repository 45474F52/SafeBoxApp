import 'dart:io';

import 'package:local_auth/local_auth.dart';
import 'package:local_auth_android/local_auth_android.dart';
import 'package:local_auth_platform_interface/local_auth_platform_interface.dart';
import 'package:safebox/app/l10n/app_localizations.dart';

import 'package:safebox/models/exceptions/biometrics_exception.dart';

class BiometricAuth {
  late final AppLocalizations strings;

  BiometricAuth(this.strings);

  final _auth = LocalAuthentication();

  Future<bool> isBiometricsAvailable() async {
    final canCheck = await _auth.canCheckBiometrics;
    final isSupported = await _auth.isDeviceSupported();
    final isLocked = (await _auth.getAvailableBiometrics()).isEmpty;

    if (!canCheck) {
      throw BiometricsException(strings.cannotCheckAuthException);
    }

    if (!isSupported) {
      throw BiometricsException(
        strings.biometricsNotSupportedInDeviceException,
      );
    }

    if (isLocked) {
      throw BiometricsException(strings.chekcBiometricsNotSetsException);
    }

    return true;
  }

  Future<bool> authenticate() async {
    try {
      return await _auth.authenticate(
        localizedReason: strings.authReasonText,
        options: AuthenticationOptions(
          useErrorDialogs: true,
          stickyAuth: true,
          sensitiveTransaction: true,
          biometricOnly: !Platform.isWindows,
        ),
        authMessages: [
          AndroidAuthMessages(
            biometricHint: strings.androidAuthMsgBiometricHint,
            biometricNotRecognized: strings.androidAuthMsgBiometricNotRecognized,
            biometricRequiredTitle: strings.androidAuthMsgBiometricRequiredTitle,
            biometricSuccess: strings.androidAuthMsgBiometricSuccess,
            cancelButton: strings.androidAuthMsgCancelButton,
            deviceCredentialsRequiredTitle: strings.androidAuthMsgDeviceCredentialsRequiredTitle,
            deviceCredentialsSetupDescription: strings.androidAuthMsgDeviceCredentialsSetupDescription,
            goToSettingsButton: strings.androidAuthMsgGoToSettingsButton,
            goToSettingsDescription: strings.androidAuthMsgGoToSettingsDescription,
            signInTitle: strings.androidAuthMsgSignInTitle,
          ),
        ]
      );
    } on LocalAuthException catch (e) {
      throw BiometricsException.code(e, strings);
    }
  }
}
