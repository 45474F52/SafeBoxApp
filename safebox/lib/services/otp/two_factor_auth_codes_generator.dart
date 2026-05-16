import 'package:otp/otp.dart';
import 'package:safebox/services/otp/two_factor_auth_settings.dart';

abstract final class TwoFACodesGenerator {
  static String? generateTOTP(
    String base32Secret, [
    int? time,
    TwoFASettings settings = const TwoFASettings(),
  ]) {
    try {
      return OTP.generateTOTPCodeString(
        base32Secret,
        time ?? DateTime.now().millisecondsSinceEpoch,
        length: settings.length,
        interval: settings.interval,
        algorithm: settings.algorithm,
        isGoogle: settings.isGoogle,
      );
    } on FormatException {
      return null;
    }
  }

  static String? generateHOTP(
    String base32Secret, [
    int counter = 1,
    TwoFASettings settings = const TwoFASettings(),
  ]) {
    try {
      return OTP.generateHOTPCodeString(
        base32Secret,
        counter,
        length: settings.length,
        algorithm: settings.algorithm,
        isGoogle: settings.isGoogle,
      );
    } on FormatException {
      return null;
    }
  }
}
