import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:provider/provider.dart';
import 'package:safebox/l10n/locale_provider.dart';
import 'package:safebox/l10n/strings.dart';
import 'package:safebox/screen/splash_screen.dart';
import 'package:safebox/services/api/api_server.dart';
import 'package:safebox/services/api/bridge_launcher.dart';
import 'package:safebox/services/api/tray_service.dart';
import 'package:safebox/services/app_settings.dart';
import 'package:safebox/services/autofill_service_handler.dart';
import 'package:safebox/services/helpers/env.dart';
import 'package:safebox/services/log/app_logger.dart';
import 'package:safebox/services/sync/device_info_service.dart';
import 'package:safebox/services/global_keybindings_handler.dart';
import 'package:safebox/services/inactivity_shell.dart';
import 'package:safebox/services/session_manager.dart';
import 'package:safebox/services/theme_provider.dart';
import 'package:window_manager/window_manager.dart';
import 'l10n/app_localizations.dart';
import 'package:safebox/services/helpers/platform_extensions.dart';

final navigatorKey = GlobalKey<NavigatorState>();
bool _isAppRunning = false;

void main(List<String> args) async {
  final binding = WidgetsFlutterBinding.ensureInitialized();

  WidgetsBinding.instance.addObserver(_AppExitObserver());

  if (Platform.isAndroid) {
    FlutterNativeSplash.preserve(widgetsBinding: binding);
  }

  await Env.load();

  bool isTrayMode = args.contains('--tray');

  if (isTrayMode) {
    if (PlatformExtensions.isDesktop) {
      await TrayService.instance.init(
        onShow: () {
          if (_isAppRunning == false) {
            _isAppRunning = true;
            runApp(const SafeBoxApp());
          } else {
            windowManager.show();
            windowManager.focus();
          }
        },
        onQuit: () async {
          await ApiServer.stop();
          await BridgeLauncher.stopProcess();
          await windowManager.destroy();
          exit(0);
        },
      );
    } else {
      throw UnimplementedError();
    }
  } else {
    if (Platform.isAndroid) {
      final locale = PlatformDispatcher.instance.locale;
      final strings = await AppLocalizations.delegate.load(locale);
      AutofillServiceHandler.register(strings);
    }
    _isAppRunning = true;
    runApp(const SafeBoxApp());
  }

  unawaited(_initializeAsync());
}

Future<void> _initializeAsync() async {
  await Future.wait([
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]),
    if (PlatformExtensions.isDesktop) BridgeLauncher.startProcess(),
    if (PlatformExtensions.isDesktop) ApiServer.start(),
    DeviceInfoService.init(),
    AppSettings.load(),
  ]);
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
      ],
      child: Builder(
        builder: (context) {
          final localeProvider = Provider.of<LocaleProvider>(context);
          final themeProvider = Provider.of<ThemeProvider>(context);

          return MaterialApp(
            onGenerateTitle: (context) => Strings.of(context).appName,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            locale: localeProvider.locale,
            themeMode: themeProvider.theme,
            theme: ThemeData.light(useMaterial3: true),
            darkTheme: ThemeData.dark(useMaterial3: true),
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

final class _AppExitObserver extends WidgetsBindingObserver {
  @override
  Future<AppExitResponse> didRequestAppExit() async {
    try {
      await BridgeLauncher.stopProcess();
      await ApiServer.stop();
    } catch (e) {
      AppLogger.error('$e');
    }
    return super.didRequestAppExit();
  }
}
