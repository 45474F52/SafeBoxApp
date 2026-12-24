import 'package:safebox/app/l10n/app_localizations.dart';

String usbKeyMessage(AppLocalizations l10n, String key) => switch (key) {
  'usbPinInvalid' => l10n.usbPinInvalid,
  'usbPinsDoNotMatch' => l10n.usbPinsDoNotMatch,
  'usbLoginWrongPin' => l10n.usbLoginWrongPin,
  'usbLoginMismatch' => l10n.usbLoginMismatch,
  'usbLoginNotFound' => l10n.usbLoginNotFound,
  'usbLoginInvalid' => l10n.usbLoginInvalid,
  'usbKeyWriteFailed' => l10n.usbKeyWriteFailed,
  'usbKeySessionLocked' => l10n.usbKeySessionLocked,
  'usbKeyNoDrives' => l10n.usbKeyNoDrives,
  _ => l10n.usbLoginFailed,
};
