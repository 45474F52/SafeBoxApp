import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:provider/provider.dart';
import 'package:safebox/app/l10n/locale_provider.dart';
import 'package:safebox/app/l10n/strings.dart';
import 'package:safebox/app/theme/accent_color_provider.dart';
import 'package:safebox/app/theme/app_theme.dart';
import 'package:safebox/features/screen/splash_screen.dart';
import 'package:safebox/services/clipboard_service.dart';
import 'package:safebox/services/desktop_api/api_server.dart';
import 'package:safebox/services/desktop_api/bridge_launcher.dart';
import 'package:safebox/services/screenshot_service.dart';
import 'package:safebox/services/tray_service.dart';
import 'package:safebox/app/settings/app_settings.dart';
import 'package:safebox/core/utils/env.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/data/sync/pairing/device_info_service.dart';
import 'package:safebox/services/global_keybindings_handler.dart';
import 'package:safebox/services/inactivity_shell.dart';
import 'package:safebox/services/session_manager.dart';
import 'package:safebox/app/theme/theme_provider.dart';
import 'package:window_manager/window_manager.dart';
import 'app/l10n/app_localizations.dart';
import 'package:safebox/core/utils/platform_extensions.dart';

final navigatorKey = GlobalKey<NavigatorState>();
bool _isAppRunning = false;

Future<void> main(List<String> args) async {
  final binding = WidgetsFlutterBinding.ensureInitialized();

  WidgetsBinding.instance.addObserver(_AppLifecycleObserver());

  if (Platform.isAndroid) {
    FlutterNativeSplash.preserve(widgetsBinding: binding);
  }

  await Env.load();

  if (PlatformExtensions.isDesktop) {
    await windowManager.ensureInitialized();

    // Бридж и API-сервер стартуют ДО UI: autofill из браузера
    // должен работать, даже когда приложение скрыто в трее.
    await BridgeLauncher.startProcess();
    await _tryStartApiServer();
  }

  await _initAppData();

  final isTrayMode = args.contains('--tray');

  if (isTrayMode) {
    if (!PlatformExtensions.isDesktop) {
      throw UnimplementedError('--tray is supported only on desktop');
    }

    await TrayService.instance.init(
      onShow: () {
        if (!_isAppRunning) {
          _isAppRunning = true;
          runApp(const SafeBoxApp());
        } else {
          windowManager.show();
          windowManager.focus();
        }
      },
      onQuit: _quit,
    );
  } else {
    _isAppRunning = true;
    runApp(const SafeBoxApp());
  }
}

/// Порт ApiServer может быть занят (второй инстанс) —
/// не причина убивать весь запуск. Autofill просто будет
/// отвечать «SafeBox unavailable», приложение работает.
Future<void> _tryStartApiServer() async {
  try {
    await ApiServer.start();
  } catch (e) {
    AppLogger.error('ApiServer start failed: $e');
  }
}

Future<void> _initAppData() async {
  await Future.wait([
    if (Platform.isAndroid)
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
      ]),
    _guarded(() => DeviceInfoService.init()),
    _guarded(() => AppSettings.load()),
    _guarded(() => ClipboardService.instance.checkOnResume()),
    _guarded(() => ScreenshotService.initialize())
  ]);
}

Future<void> _guarded(Future<void> Function() init) async {
  try {
    await init();
  } catch (e) {
    AppLogger.error('Async init error: $e');
  }
}

Future<void> _quit() async {
  await ApiServer.stop();
  await BridgeLauncher.stopProcess();
  await windowManager.destroy();
  exit(0);
}

final class SafeBoxApp extends StatelessWidget {
  const SafeBoxApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LocaleProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => SessionManager()),
        ChangeNotifierProvider(create: (_) => AccentColorProvider()),
      ],
      child: Builder(
        builder: (context) {
          final localeProvider = Provider.of<LocaleProvider>(context);
          final themeProvider = Provider.of<ThemeProvider>(context);
          final accentColorProvider = Provider.of<AccentColorProvider>(context);

          return MaterialApp(
            onGenerateTitle: (context) => Strings.of(context).appName,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            locale: localeProvider.locale,
            themeMode: themeProvider.theme,
            theme: AppTheme.getLightTheme(accentColorProvider.accentColor),
            darkTheme: AppTheme.getDarkTheme(accentColorProvider.accentColor),
            home: const SplashScreen(),
            debugShowCheckedModeBanner: false,
            navigatorKey: navigatorKey,
            builder: (context, child) {
              if (kDebugMode) {
                return PlatformExtensions.isMobile
                    ? Listener(
                        behavior: HitTestBehavior.translucent,
                        onPointerDown: (_) =>
                            GlobalKeybindingsHandler.handleGlobalTap(),
                        child: Focus(
                          autofocus: true,
                          child: InactivityShell(child: child!),
                        ),
                      )
                    : CallbackShortcuts(
                        bindings: {
                          const SingleActivator(
                            LogicalKeyboardKey.keyL,
                            control: true,
                          ): GlobalKeybindingsHandler.showDebugOverlay,
                        },
                        child: Focus(
                          autofocus: true,
                          child: InactivityShell(child: child!),
                        ),
                      );
              } else {
                return InactivityShell(child: child!);
              }
            },
          );
        },
      ),
    );
  }
}

final class _AppLifecycleObserver extends WidgetsBindingObserver {
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ClipboardService.instance.checkOnResume();
    } else if (state == AppLifecycleState.detached) {
      ClipboardService.instance.dispose();
    }
  }

  @override
  Future<AppExitResponse> didRequestAppExit() async {
    try {
      await ClipboardService.instance.dispose();
      await BridgeLauncher.stopProcess();
      await ApiServer.stop();
    } catch (e) {
      AppLogger.error('$e');
    }
    return super.didRequestAppExit();
  }
}
