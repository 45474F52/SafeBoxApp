import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:safebox/app/app.dart';
import 'package:safebox/app/providers/app_dirs_provider.dart';
import 'package:safebox/app/providers/app_overrides.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/core/utils/env.dart';
import 'package:safebox/core/utils/platform_extensions.dart';
import 'package:safebox/data/sync/pairing/device_info_service.dart';
import 'package:safebox/services/desktop_api/bridge_launcher.dart';
import 'package:safebox/services/screenshot_service.dart';
import 'package:safebox/services/tray_service.dart';
import 'package:window_manager/window_manager.dart';

bool _isAppRunning = false;

Future<void> main(List<String> args) async {
  final binding = WidgetsFlutterBinding.ensureInitialized();

  if (Platform.isAndroid) {
    FlutterNativeSplash.preserve(widgetsBinding: binding);
  }

  await Env.load();
  final dir = await getApplicationSupportDirectory();

  if (PlatformExtensions.isDesktop) {
    await windowManager.ensureInitialized();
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
          runApp(_buildProviderScope(dir));
        } else {
          windowManager.show();
          windowManager.focus();
        }
      },
      onQuit: _quit,
    );
  } else {
    _isAppRunning = true;
    runApp(_buildProviderScope(dir));
  }
}

/*
Прогреть настроки до runApp, если spashScreen моргает цветом

final container = ProviderContainer(overrides: [...]);
await container.read(settingsRepositoryProvider).warmUp();
await container.read(settingsControllerProvider.future);
runApp(UncontrolledProviderScope(container: container, child: const SafeBoxApp()));
*/

Widget _buildProviderScope(Directory dir) {
  return ProviderScope(
    overrides: [appSupportDirProvider.overrideWithValue(dir), ...appOverrides],
    child: const SafeBoxApp(),
  );
}

Future<void> _tryStartApiServer() async {
  try {
    //await ApiServer.start();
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
    _guarded(() => ScreenshotService.initialize()),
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
  //await ApiServer.stop();
  await BridgeLauncher.stopProcess();
  await windowManager.destroy();
  exit(0);
}
