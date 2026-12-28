import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/hotkeys/hotkey_bootstrap.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/app/notifications/notifications_bootstrap.dart';
import 'package:safebox/app/providers/bindings.dart';
import 'package:safebox/app/providers/notification_providers.dart';
import 'package:safebox/app/providers/providers.dart';
import 'package:safebox/app/router/app_router.dart';
import 'package:safebox/app/shortcuts/shortcut_bootstrap.dart';
import 'package:safebox/app/theme/app_theme.dart';
import 'package:safebox/domain/session/session_state.dart';
import 'package:safebox/features/auth/presentation/inactivity_shell.dart';
import 'package:safebox/features/auth/presentation/privacy_shield.dart';
import 'package:safebox/features/settings/application/settings_controller.dart';
import 'package:safebox/shared/widgets/secure_keyboard_scope.dart';

final class SafeBoxApp extends ConsumerWidget {
  const SafeBoxApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final locale = ref.watch(appLocaleProvider);
    final themeMode = ref.watch(themeModeProvider);
    final accentColor = ref.watch(accentColorProvider);

    ref.watch(syncBootstrapProvider);
    ref.watch(appResetBootstrapProvider);
    ref.watch(hotkeyBootstrapProvider);
    ref.watch(notificationsBootstrapProvider);

    ref.listen<SessionState>(sessionControllerProvider, (previous, next) {
      if (previous is SessionUnlocked && next is SessionLocked) {
        invalidateAllDataProviders(ref);
      }
    });

    return ShortcutBootstrap(
      child: MaterialApp.router(
        routerConfig: router,
        scaffoldMessengerKey: appScaffoldMessengerKey,
        onGenerateTitle: (context) => context.l10n.appName,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        locale: locale,
        themeMode: themeMode,
        theme: AppTheme.getLightTheme(accentColor),
        darkTheme: AppTheme.getDarkTheme(accentColor),
        debugShowCheckedModeBanner: false,
        builder: (context, child) {
          return InactivityShell(
            child: PrivacyShield(
              child: NotificationsBootstrap(
                child: SecureKeyboardScope(
                  enabled: ref.watch(
                    settingsControllerProvider.select(
                      (v) => v.value?.secureKeyboardEnabled ?? true,
                    ),
                  ),
                  child: child ?? const SizedBox.shrink(),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
