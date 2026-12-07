import 'package:tray_manager/tray_manager.dart';
import 'package:window_manager/window_manager.dart';

import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/core/platform/tray_menu_labels.dart';
import 'package:safebox/domain/repositories/settings_repository.dart';

/// Трей + поведение окна.
final class TrayService {
  TrayService({
    required SettingsRepository settings,
    required TrayMenuLabels initialLabels,
    required bool Function() isSessionUnlocked,
    required void Function() lockSession,
  }) : _settings = settings,
       _labels = initialLabels,
       _isSessionUnlocked = isSessionUnlocked,
       _lockSession = lockSession;

  static const _iconAsset = 'assets/icons/app_icon.png';

  final SettingsRepository _settings;
  final bool Function() _isSessionUnlocked;
  final void Function() _lockSession;

  TrayMenuLabels _labels;
  Window? _window;
  TrayIcon? _tray;
  MenuItem? _openItem;
  MenuItem? _lockItem;
  MenuItem? _exitItem;
  ListenerId? _windowListener;
  ListenerId? _trayListener;
  bool _trayReady = false;
  bool _lockEnabled = false;
  bool _exiting = false;

  bool get isTrayReady => _trayReady;

  Future<void> init() async {
    try {
      final window = WindowManager.instance.getCurrent();
      if (window == null) {
        AppLogger.error('Tray: main window not found');
        return;
      }
      _window = window;
      _windowListener = window.addListener(_onWindowEvent);

      final tray = TrayIcon.create();
      if (tray == null) throw StateError('TrayIcon.create() failed');
      _tray = tray;
      tray.icon = ImageAsset.fromAsset(_iconAsset);
      tray.setTooltip(_labels.tooltip);
      _buildMenu(tray);
      // Дефолтный триггер — none; без этого меню не откроется.
      tray.setContextMenuTrigger(ContextMenuTrigger.rightClicked);
      _trayListener = tray.addListener(_onTrayEvent);
      if (!tray.setVisible(true)) throw StateError('tray setVisible failed');
      _trayReady = true;
    } catch (e) {
      // Трея нет (например, GNOME без расширения) — X закрывает приложение
      // обычным образом, окно в трей не прячем.
      _disposeTray();
      AppLogger.error('Tray unavailable ($e)');
    }
  }

  /// Вызывается при смене локали (keepAlive-провайдер слушает locale).
  void updateLabels(TrayMenuLabels labels) {
    _labels = labels;
    _openItem?.label = labels.open;
    _lockItem?.label = labels.lock;
    _exitItem?.label = labels.exit;
    _tray?.setTooltip(labels.tooltip);
  }

  /// «Заблокировать» активен только при разблокированной сессии.
  void setLockEnabled(bool enabled) {
    _lockEnabled = enabled;
    _lockItem?.isEnabled = enabled;
  }

  void dispose() {
    _disposeTray();
    final window = _window;
    final listener = _windowListener;
    if (window != null && listener != null) window.removeListener(listener);
    _windowListener = null;
    _window = null;
  }

  void _buildMenu(TrayIcon tray) {
    final open = MenuItem.createWithLabelAndType(
      _labels.open,
      MenuItemType.normal,
    );
    final lock = MenuItem.createWithLabelAndType(
      _labels.lock,
      MenuItemType.normal,
    );
    final exit = MenuItem.createWithLabelAndType(
      _labels.exit,
      MenuItemType.normal,
    );
    final menu = Menu.create();
    if (open == null || lock == null || exit == null || menu == null) {
      throw StateError('tray menu creation failed');
    }

    open.addListener((event) {
      if (event is MenuItemClickedEvent) _showWindow();
    });
    lock.addListener((event) {
      if (event is MenuItemClickedEvent && _isSessionUnlocked()) _lockSession();
    });
    exit.addListener((event) {
      if (event is MenuItemClickedEvent) _exit();
    });
    lock.isEnabled = _lockEnabled;

    menu.addItem(open);
    menu.addItem(lock);
    menu.addSeparator();
    menu.addItem(exit);
    tray.setContextMenu(menu);

    _openItem = open;
    _lockItem = lock;
    _exitItem = exit;
  }

  void _onTrayEvent(TrayIconEvent event) {
    // Double-click → показать/скрыть. Linux клики не доставляет — там меню.
    // Одиночный клик сознательно без действия.
    if (event is TrayIconDoubleClickedEvent) _toggleWindow();
  }

  Future<void> _onWindowEvent(WindowEvent event) async {
    if (event is! WindowCloseRequestedEvent) return;
    if (_exiting || !_trayReady) return; // не мешаем закрытию
    final settings = await _settings.get();
    if (!settings.closeToTray) return; // обычное закрытие → выход
    event.request.cancel();
    _window?.hide();
  }

  void _showWindow() {
    final window = _window;
    if (window == null) return;
    if (window.isMinimized) window.restore();
    window.show();
    window.focus();
  }

  void _toggleWindow() {
    final window = _window;
    if (window == null) return;
    if (window.isVisible && window.isFocused) {
      window.hide();
    } else {
      _showWindow();
    }
  }

  void _exit() {
    if (_exiting) return;
    _exiting = true;
    _disposeTray();
    // Запрос на закрытие не отменяется (_exiting) → последнее окно
    // закрывается → приложение завершается. Выход только отсюда.
    _window?.close();
  }

  void _disposeTray() {
    _trayReady = false;
    final tray = _tray;
    final listener = _trayListener;
    if (tray != null && listener != null) tray.removeListener(listener);
    _trayListener = null;
    tray?.dispose();
    // Menu/MenuItem — Finalizable: после отсоединения от иконки их native-
    // handles освобождаются сборщиком; явный dispose не дублируем.
    _tray = null;
    _openItem = null;
    _lockItem = null;
    _exitItem = null;
  }
}
