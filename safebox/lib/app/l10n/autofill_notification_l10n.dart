import 'dart:ui';

import 'package:safebox/app/l10n/app_localizations.dart';

/// ARB-строки уведомлений без BuildContext (по образцу trayLabelsFor).
final class AutofillNotificationTexts {
  const AutofillNotificationTexts({
    required this.searchingTitle,
    required this.searchingBody,
    required this.addedTitle,
    required this.addedBody,
    required this.notFoundTitle,
    required this.deniedTitle,
    required this.noAnswerTitle,
    required this.failedTitle,
    required this.unavailableTitle,
    required this.unavailableBody,
    required this.disabledTitle,
    required this.disabledBody,
    required this.confirmationTitle,
    required this.incomingLockedTitle,
    required this.hostBody,
    required this.confirmationBody,
    required this.incomingLockedBody,
  });

  final String searchingTitle;
  final String searchingBody;
  final String addedTitle;
  final String addedBody;
  final String notFoundTitle;
  final String deniedTitle;
  final String noAnswerTitle;
  final String failedTitle;
  final String unavailableTitle;
  final String unavailableBody;
  final String disabledTitle;
  final String disabledBody;
  final String confirmationTitle;
  final String incomingLockedTitle;
  final String Function(String host) hostBody;
  final String Function(String peer, String host) confirmationBody;
  final String Function(String peer, String host) incomingLockedBody;
}

AutofillNotificationTexts autofillNotificationTexts(Locale? locale) {
  final requested = locale ?? PlatformDispatcher.instance.locale;
  final resolved = AppLocalizations.supportedLocales.firstWhere(
    (l) => l.languageCode == requested.languageCode,
    orElse: () => const Locale('en'),
  );
  final l10n = lookupAppLocalizations(resolved);
  return AutofillNotificationTexts(
    searchingTitle: l10n.crossDeviceAutofillSearchingTitle,
    searchingBody: l10n.crossDeviceAutofillSearchingBody,
    addedTitle: l10n.crossDeviceAutofillAddedLocally,
    addedBody: l10n.crossDeviceAutofillTapAgain,
    notFoundTitle: l10n.crossDeviceAutofillNotFound,
    deniedTitle: l10n.crossDeviceAutofillDenied,
    noAnswerTitle: l10n.crossDeviceAutofillNoAnswer,
    failedTitle: l10n.crossDeviceAutofillFailed,
    unavailableTitle: l10n.crossDeviceAutofillUnavailable,
    unavailableBody: l10n.crossDeviceAutofillOpenApp,
    disabledTitle: l10n.crossDeviceAutofillDisabled,
    disabledBody: l10n.crossDeviceAutofillEnableHint,
    confirmationTitle: l10n.crossDeviceAutofillConfirmationTitle,
    incomingLockedTitle: l10n.crossDeviceAutofillIncomingLockedTitle,
    hostBody: (host) => l10n.crossDeviceAutofillHostBody(host),
    confirmationBody: (peer, host) =>
        l10n.crossDeviceAutofillConfirmationMessage(peer, host),
    incomingLockedBody: (peer, host) =>
        l10n.crossDeviceAutofillIncomingLockedMessage(peer, host),
  );
}
