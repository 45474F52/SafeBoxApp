import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/domain/entities/otp_account.dart';

String otpScanErrorMessage(AppLocalizations s, String key) => switch (key) {
  'otpQrUnsupportedType' => s.otpQrUnsupportedType,
  'otpQrNoSecret' => s.otpQrNoSecret,
  'otpQrInvalidSecret' => s.otpQrInvalidSecret,
  'otpQrInvalidParams' => s.otpQrInvalidParams,
  'otpSaveFailed' => s.otpSaveFailed,
  _ => s.otpQrInvalidUri,
};

String otpAlgorithmLabel(AppLocalizations s, OtpAlgorithm algorithm) =>
    switch (algorithm) {
      OtpAlgorithm.sha1 => s.otpAlgorithmSha1,
      OtpAlgorithm.sha256 => s.otpAlgorithmSha256,
      OtpAlgorithm.sha512 => s.otpAlgorithmSha512,
    };
