import 'dart:io';
import 'dart:ui';

import 'package:package_info_plus/package_info_plus.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:tray_manager/tray_manager.dart';
import 'package:window_manager/window_manager.dart';

final class TrayService extends TrayListener with WindowListener {
  TrayService._();
  static final _instance = TrayService._();
  static TrayService get instance => _instance;
  
  static const _showAppKey = 'show_app_item';
  static const _quitAppKey = 'quit_app_item';

  static bool _isInitialized = false;

  VoidCallback? onShow;
  VoidCallback? onQuit;

  static bool get isInitialized => _isInitialized;

  Future<void> init({VoidCallback? onShow, VoidCallback? onQuit}) async {
    if (_isInitialized) {
      return;
    }

    AppLogger.info('Start tray initialization');

    this.onShow = onShow;
    this.onQuit = onQuit;

    final info = await PackageInfo.fromPlatform();

    await trayManager.setIcon(
      'assets/icons/appicon.${Platform.isWindows ? 'ico' : 'png'}',
    );
    await trayManager.setTitle(
      Platform.isWindows ? info.appName : '${info.appName} v.${info.version}',
    );
    if (Platform.isWindows) {
      await trayManager.setToolTip('${info.appName} v.${info.version}');
    }

    await trayManager.setContextMenu(
      Menu(
        items: [
          MenuItem(
            key: _showAppKey,
            label: 'Show',
            sublabel: 'Show SafeBox App',
            onClick: (_) => _showWindow(),
          ),
          MenuItem.separator(),
          MenuItem(
            key: _quitAppKey,
            label: 'Quit',
            sublabel: 'Quit of SafeBox App',
            onClick: (_) => _quitApp(),
          ),
        ],
      ),
    );

    trayManager.addListener(this);

    _isInitialized = true;

    await windowManager.ensureInitialized();
    windowManager.addListener(this);
    await windowManager.setSkipTaskbar(false);
    await windowManager.setPreventClose(true);
    await windowManager.hide();
  }

  void dispose() {
    windowManager.removeListener(this);
    trayManager.removeListener(this);
    trayManager.destroy();
    _isInitialized = false;
  }

  Future<void> _showWindow() async {
    await windowManager.show();
    await windowManager.focus();
    onShow?.call();
  }

  Future<void> _quitApp() async {
    onQuit?.call();
    dispose();
  }

  Future<void> _hideWindowIfClosePrevent() async {
    bool isPreventClose = await windowManager.isPreventClose();
    if (isPreventClose) {
      await windowManager.hide();
    }
  }

  @override
  void onTrayMenuItemClick(MenuItem menuItem) {
    menuItem.onClick?.call(menuItem);
  }

  @override
  void onWindowClose() async {
    await _hideWindowIfClosePrevent();
  }

  @override
  void onWindowMinimize() async {
    await _hideWindowIfClosePrevent();
  }
}
