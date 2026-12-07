import 'package:flutter/widgets.dart';
import 'package:riverpod/riverpod.dart';

import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/app/providers/locale_provider.dart';
import 'package:safebox/core/platform/tray_menu_labels.dart';
import 'package:safebox/data/platform/tray_service.dart';
import 'package:safebox/domain/repositories/settings_repository.dart';
import 'package:safebox/domain/session/session_providers.dart';
import 'package:safebox/domain/session/session_state.dart';

/// keepAlive: трей живёт всё время жизни приложения.
final trayServiceProvider = Provider<TrayService>((ref) {
  final service = TrayService(
    // read, не watch: инвалидация репозиториев не должна пересоздавать трей.
    settings: ref.read(settingsRepositoryProvider),
    initialLabels: trayLabelsFor(ref.read(appLocaleProvider)),
    isSessionUnlocked: () =>
        ref.read(sessionControllerProvider) is SessionUnlocked,
    lockSession: () => ref.read(sessionControllerProvider.notifier).lock(),
  );

  ref.listen<Locale?>(appLocaleProvider, (_, locale) {
    service.updateLabels(trayLabelsFor(locale));
  });
  ref.listen<SessionState>(
    sessionControllerProvider,
    (_, next) => service.setLockEnabled(next is SessionUnlocked),
    fireImmediately: true,
  );

  ref.onDispose(service.dispose);
  return service;
});

/// ARB → TrayMenuLabels. Трей нативный, BuildContext отсутствует как понятие.
TrayMenuLabels trayLabelsFor(Locale? locale) {
  final requested = locale ?? WidgetsBinding.instance.platformDispatcher.locale;
  final resolved = AppLocalizations.supportedLocales.firstWhere(
    (l) => l.languageCode == requested.languageCode,
    orElse: () => const Locale('en'),
  );
  final l10n = lookupAppLocalizations(resolved);
  return TrayMenuLabels(
    open: l10n.trayOpen,
    lock: l10n.trayLock,
    exit: l10n.trayExit,
    tooltip: l10n.appName,
  );
}
