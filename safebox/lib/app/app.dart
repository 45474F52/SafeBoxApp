import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/hotkeys/desktop_hotkeys.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/app/providers/data_providers.dart';
import 'package:safebox/app/providers/reset_providers.dart';
import 'package:safebox/app/providers/sync_providers.dart';
import 'package:safebox/app/router/app_router.dart';
import 'package:safebox/app/providers/locale_provider.dart';
import 'package:safebox/app/providers/accent_color_provider.dart';
import 'package:safebox/app/theme/app_theme.dart';
import 'package:safebox/app/providers/theme_mode_provider.dart';
import 'package:safebox/domain/session/session_providers.dart';
import 'package:safebox/domain/session/session_state.dart';
import 'package:safebox/features/auth/presentation/inactivity_shell.dart';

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

    ref.listen<SessionState>(sessionControllerProvider, (previous, next) {
      if (previous is SessionUnlocked && next is SessionLocked) {
        invalidateAllDataProviders(ref);
      }
    });

    return MaterialApp.router(
      routerConfig: router,
      onGenerateTitle: (context) => AppLocalizations.of(context).appName,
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
          child: DesktopHotkeys(child: child ?? const SizedBox.shrink()),
        );
      },
    );
  }
}
