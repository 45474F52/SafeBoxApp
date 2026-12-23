import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hotkey_manager/hotkey_manager.dart';
import 'package:path_provider/path_provider.dart';
import 'package:safebox/app/app.dart';
import 'package:safebox/app/providers/app_overrides.dart';
import 'package:safebox/app/providers/contracts.dart';
import 'package:safebox/app/providers/providers.dart';
import 'package:safebox/app/router/app_router.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/core/platform/notification_l10n.dart';
import 'package:safebox/core/utils/platform_extensions.dart';
import 'package:safebox/data/autofill/instance_lock.dart';
import 'package:safebox/data/platform/notification_service.dart';
import 'package:safebox/data/sync/background_receiver.dart';
import 'package:safebox/features/autofill/application/autofill_controller.dart';
import 'package:safebox/features/settings/application/settings_controller.dart';
import 'package:window_manager/window_manager.dart' as native;

Future<void> _setMinWindowSize() async {
  final window = native.WindowManager.instance.getCurrent();
  if (window == null) {
    AppLogger.warning('Set min window size error: current window is empty.');
    return;
  }
  window.minimumSize = const Size(360, 500).toNative();
}

Future<void> main(List<String> args) async {
  final binding = WidgetsFlutterBinding.ensureInitialized();
  final startInTray = args.contains('--tray');

  final instance = Platform.environment['SAFEBOX_INSTANCE'] ?? '';
  final base = await getApplicationSupportDirectory();
  final supportDir = instance.isEmpty
      ? base
      : Directory('${base.path}${Platform.pathSeparator}$instance');
  if (!await supportDir.exists()) await supportDir.create(recursive: true);

  if (PlatformExtensions.isDesktop) {
    if (!await acquireInstanceLock(supportDir)) {
      await wakeExistingInstance();
      exit(0);
    }
  }

  final container = ProviderContainer(
    overrides: [
      appSupportDirProvider.overrideWithValue(supportDir),
      ...appOverrides,
    ],
  );

  if (PlatformExtensions.isMobile) {
    FlutterNativeSplash.preserve(widgetsBinding: binding);

    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    bool screenshotProtectionEnabled = true;

    try {
      final settings = await container.read(settingsRepositoryProvider).get();
      screenshotProtectionEnabled = settings.screenshotProtectionEnabled;
    } catch (e) {
      AppLogger.error('Settings load at boot failed ($e)');
    }

    await container
        .read(screenshotProtectionProvider)
        .setEnabled(screenshotProtectionEnabled);
  } else if (PlatformExtensions.isDesktop) {
    container.listen(trayServiceProvider, (_, _) {});
    try {
      await container.read(trayServiceProvider).init();
    } catch (e) {
      AppLogger.error('Tray init failed ($e)');
    }

    try {
      await hotKeyManager.unregisterAll();
    } catch (e) {
      AppLogger.warning('Hotkey cleanup failed ($e)');
    }

    await _setMinWindowSize();

    if (startInTray) {
      try {
        final window = native.WindowManager.instance.getCurrent();
        window?.hide();
      } catch (e) {
        AppLogger.warning('Start in tray failed ($e)');
      }
    }
  }

  // Android: инициализируем flutter_background_service до runApp.
  // Автозапуск на загрузке устройства управляется флагом в настройках.
  if (Platform.isAndroid) {
    final initialized = await BackgroundServiceManager.initialize();
    if (initialized) {
      try {
        final settings = await container.read(settingsRepositoryProvider).get();
        if (settings.crossDeviceAutofillBackgroundEnabled) {
          unawaited(BackgroundServiceManager.start());
        }
      } catch (e) {
        AppLogger.warning('Background service start failed (${e.runtimeType})');
      }
    }
  }

  container.listen(autofillControllerProvider, (_, _) {});

  final locale = container.read(settingsControllerProvider).value?.locale;

  await container
      .read(notificationServiceProvider)
      .setup(
        l10n: (key, args) => resolveNotificationL10n(
          locale == null ? PlatformDispatcher.instance.locale : Locale(locale),
          key,
          args,
        ),
        onOpenSyncReport: () => container.read(appRouterProvider).go('/sync'),
      );

  runApp(
    UncontrolledProviderScope(container: container, child: const SafeBoxApp()),
  );
}
