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
    'syncNotificationCompleteTitle' => l10n.syncNotificationCompleteTitle,
    'syncNotificationCompleteTitlePeer' =>
      l10n.syncNotificationCompleteTitlePeer(args['peer']! as String),
    'syncNotificationCompleteBody' => l10n.syncNotificationCompleteBody(
      args['imported']! as int,
      args['updated']! as int,
      args['deleted']! as int,
    ),
    'syncNotificationErrorTitle' => l10n.syncNotificationErrorTitle,
    'syncErrorUnknown' => l10n.syncErrorUnknown,
    // Вопрос 4: сюда остальные syncError* ключи из syncErrorMessageKey.
    _ => null,
  };
}
