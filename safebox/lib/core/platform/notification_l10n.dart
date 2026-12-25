import 'dart:ui';

import 'package:safebox/app/l10n/app_localizations.dart';

String? resolveNotificationL10n(
  Locale locale,
  String key,
  Map<String, Object> args,
) {
  final l10n = lookupAppLocalizations(locale);
  return switch (key) {
    'appName' => l10n.appName,
    // Каналы Android.
    'notificationChannelSecurity' => l10n.notificationChannelSecurity,
    'notificationChannelSecurityDescription' =>
      l10n.notificationChannelSecurityDescription,
    'notificationChannelSync' => l10n.notificationChannelSync,
    'notificationChannelSyncDescription' =>
      l10n.notificationChannelSyncDescription,
    'notificationChannelReminders' => l10n.notificationChannelReminders,
    'notificationChannelRemindersDescription' =>
      l10n.notificationChannelRemindersDescription,
    // 1. HIBP.
    'notificationHibpTitle' => l10n.notificationHibpTitle,
    'notificationHibpBody' => l10n.notificationHibpBody(args['count']! as int),
    // 2. Слабые/повторяющиеся.
    'notificationWeakReusedTitle' => l10n.notificationWeakReusedTitle,
    'notificationWeakOnlyBody' => l10n.notificationWeakOnlyBody(
      args['count']! as int,
    ),
    'notificationReusedOnlyBody' => l10n.notificationReusedOnlyBody(
      args['count']! as int,
    ),
    'notificationWeakReusedBody' => l10n.notificationWeakReusedBody(
      args['weak']! as int,
      args['reused']! as int,
    ),
    // 3. Мастер-пароль.
    'notificationMasterPasswordTitle' => l10n.notificationMasterPasswordTitle,
    'notificationMasterPasswordAgeBody' =>
      l10n.notificationMasterPasswordAgeBody(args['days']! as int),
    'notificationMasterPasswordWeakBody' =>
      l10n.notificationMasterPasswordWeakBody,
    // 4. Сопряжение.
    'notificationPairingTitle' => l10n.notificationPairingTitle,
    'notificationPairingBody' => l10n.notificationPairingBody(
      args['device']! as String,
    ),
    // 5–6. Digital Legacy.
    'notificationLegacyTitle' => l10n.notificationLegacyTitle,
    'notificationLegacyInactivePart' => l10n.notificationLegacyInactivePart(
      args['days']! as int,
    ),
    'notificationLegacyWarningPart' => l10n.notificationLegacyWarningPart(
      args['days']! as int,
    ),
    'notificationLegacyActivatedPart' => l10n.notificationLegacyActivatedPart,
    // 7. Синхронизация.
    'syncNotificationCompleteTitle' => l10n.syncNotificationCompleteTitle,
    'syncNotificationCompleteTitlePeer' =>
      l10n.syncNotificationCompleteTitlePeer(args['peer']! as String),
    'notificationSyncPushed' => l10n.notificationSyncPushed(
      args['count']! as int,
    ),
    'notificationSyncImported' => l10n.notificationSyncImported(
      args['count']! as int,
    ),
    'notificationSyncUpdated' => l10n.notificationSyncUpdated(
      args['count']! as int,
    ),
    'notificationSyncDeleted' => l10n.notificationSyncDeleted(
      args['count']! as int,
    ),
    'notificationSyncConflicts' => l10n.notificationSyncConflicts(
      args['count']! as int,
    ),
    'syncNotificationErrorTitle' => l10n.syncNotificationErrorTitle,
    // 8. Облачный бэкап.
    'notificationCloudBackupTitle' => l10n.notificationCloudBackupTitle,
    'notificationCloudBackupBody' => l10n.notificationCloudBackupBody(
      args['days']! as int,
    ),
    // Ошибки sync (syncErrorMessageKey).
    'syncErrorNetwork' => l10n.syncErrorNetwork,
    'syncErrorTimeout' => l10n.syncErrorTimeout,
    'syncErrorProtocol' => l10n.syncErrorProtocol,
    'syncErrorCrypto' => l10n.syncErrorCrypto,
    'syncErrorStorage' => l10n.syncErrorStorage,
    'syncErrorNotRunning' => l10n.syncErrorNotRunning,
    'syncErrorNotTrusted' => l10n.syncErrorNotTrusted,
    'syncErrorPairingExpired' => l10n.syncErrorPairingExpired,
    'syncErrorPairingRejected' => l10n.syncErrorPairingRejected,
    'syncErrorPairingBusy' => l10n.syncErrorPairingBusy,
    'syncErrorSasMismatch' => l10n.syncErrorSasMismatch,
    'syncErrorNoSession' => l10n.syncErrorNoSession,
    'syncErrorUnknown' => l10n.syncErrorUnknown,
    'syncErrorBusy' => l10n.syncErrorBusy,
    'syncErrorTooLarge' => l10n.syncErrorTooLarge,
    'syncErrorInterrupted' => l10n.syncErrorInterrupted,
    'syncErrorTrustRevoked' => l10n.syncErrorTrustRevoked,
    'syncErrorAutofillDenied' => l10n.syncErrorAutofillDenied,
    _ => null,
  };
}
