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
import 'package:safebox/data/notifications/notification_background_worker.dart';
import 'package:safebox/data/platform/notification_service.dart';
import 'package:safebox/data/sync/background_receiver.dart';
import 'package:safebox/domain/session/app_foreground.dart';
import 'package:safebox/features/autofill/application/autofill_controller.dart';
import 'package:window_manager/window_manager.dart' as native;

Future<void> _setMinWindowSize() async {
  final window = native.WindowManager.instance.getCurrent();
  if (window == null) {
    AppLogger.warning('Set min window size error: current window is empty.');
    return;
  }
  window.minimumSize = const Size(360, 500).toNative();
}

Future<void> _guarded(
  String label,
  Future<void> Function() op, {
  Duration timeout = const Duration(seconds: 5),
}) async {
  try {
    await op().timeout(timeout);
  } on TimeoutException {
    AppLogger.warning('$label timed out after ${timeout.inSeconds}s');
  } catch (e) {
    AppLogger.warning('$label failed (${e.runtimeType})');
  }
}

Future<void> _initMobileUi(ProviderContainer container) async {
  await _guarded(
    'setPreferredOrientations',
    () => SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]),
  );

  bool screenshotProtectionEnabled = true;
  try {
    final settings = await container.read(settingsRepositoryProvider).get();
    screenshotProtectionEnabled = settings.screenshotProtectionEnabled;
  } catch (e) {
    AppLogger.error('Settings load at boot failed (${e.runtimeType})');
  }

  await _guarded(
    'screenshotProtection',
    () => container
        .read(screenshotProtectionProvider)
        .setEnabled(screenshotProtectionEnabled),
  );
}

Future<void> _initDesktopUi(
  ProviderContainer container, {
  required bool startInTray,
}) async {
  container.listen(trayServiceProvider, (_, _) {});
  await _guarded('tray init', () => container.read(trayServiceProvider).init());
  await _guarded('hotkey cleanup', () => hotKeyManager.unregisterAll());
  await _guarded('min window size', _setMinWindowSize);

  // Windows: SetWindowDisplayAffinity до первого кадра. Linux: no-op.
  await _guarded('screenshotProtection', () async {
    final settings = await container.read(settingsRepositoryProvider).get();
    await container
        .read(screenshotProtectionProvider)
        .setEnabled(settings.screenshotProtectionEnabled);
  });

  if (startInTray) {
    await _guarded('start in tray', () async {
      final window = native.WindowManager.instance.getCurrent();
      window?.hide();
    });
  }
}

Future<void> _initBackgroundServices(ProviderContainer container) async {
  if (Platform.isAndroid) {
    bool initialized = false;
    try {
      initialized = await BackgroundServiceManager.initialize().timeout(
        const Duration(seconds: 5),
      );
    } on TimeoutException {
      AppLogger.warning('Background service init timed out');
    } catch (e) {
      AppLogger.warning('Background service init failed (${e.runtimeType})');
    }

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

    await _guarded(
      'notification worker init',
      NotificationBackgroundWorker.initialize,
    );
  }

  await _guarded(
    'notification setup',
    () => container
        .read(notificationServiceProvider)
        .setup(
          // Локаль читается на каждый вызов — смена языка применяется сразу.
          l10n: (key, args) => resolveNotificationL10n(
            container.read(appLocaleProvider) ??
                PlatformDispatcher.instance.locale,
            key,
            args,
          ),
          onOpenSyncReport: () =>
              container.read(appRouterProvider).go('/vault/sync'),
          settings: container.read(settingsRepositoryProvider),
          isAppInBackground: () => !container.read(appForegroundProvider),
        ),
  );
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
    await _initMobileUi(container);
  } else if (PlatformExtensions.isDesktop) {
    await _initDesktopUi(container, startInTray: startInTray);
  }

  container.listen(autofillControllerProvider, (_, _) {});

  runApp(
    UncontrolledProviderScope(container: container, child: const SafeBoxApp()),
  );

  binding.addPostFrameCallback((_) {
    unawaited(_initBackgroundServices(container));
  });
}
