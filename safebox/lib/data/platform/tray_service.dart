import 'dart:async';
import 'dart:io';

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
    Future<void> Function()? beforeExit,
  }) : _settings = settings,
       _labels = initialLabels,
       _isSessionUnlocked = isSessionUnlocked,
       _lockSession = lockSession,
       _beforeExit = beforeExit;

  static const _iconAsset = 'assets/icons/app_icon.png';

  /// Сколько ждём graceful-остановку обвязки (autofill IPC и т.п.).
  static const _shutdownTimeout = Duration(seconds: 2);

  /// Абсолютный предел: процесс обязан умереть, что бы ни зависло.
  static const _exitDeadline = Duration(seconds: 3);

  final SettingsRepository _settings;
  final bool Function() _isSessionUnlocked;
  final void Function() _lockSession;

  /// Останавливает фоновые изоляты/серверы перед смертью процесса.
  /// Инжектится из composition root; сама обвязка не меняется.
  final Future<void> Function()? _beforeExit;

  TrayMenuLabels _labels;
  Window? _window;
  TrayIcon? _tray;

  // Menu/MenuItem/Image — Finalizable: нативный handle жив, только пока жив
  // Dart-объект. Трею передаётся лишь int, поэтому ссылки держим сами.
  Menu? _menu;
  Image? _iconImage;
  MenuItem? _openItem;
  MenuItem? _lockItem;
  MenuItem? _exitItem;

  ListenerId? _windowListener;
  ListenerId? _trayListener;
  ListenerId? _openListener;
  ListenerId? _lockListener;
  ListenerId? _exitListener;

  Timer? _exitTimer;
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
      _iconImage = ImageAsset.fromAsset(_iconAsset);
      tray.icon = _iconImage;
      tray.setTooltip(_labels.tooltip);
      _buildMenu(tray);
      // Дефолтный триггер — none; без этого меню не откроется.
      tray.setContextMenuTrigger(ContextMenuTrigger.rightClicked);
      _trayListener = tray.addListener(_onTrayEvent);
      if (!tray.setVisible(true)) throw StateError('tray setVisible failed');
      _trayReady = true;
    } catch (e) {
      // Трея нет (например, GNOME без расширения) — X завершает приложение,
      // окно в трей не прячем. Слушатель окна при этом остаётся живым.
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
    _exitTimer?.cancel();
    _exitTimer = null;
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

    _openListener = open.addListener((event) {
      if (event is MenuItemClickedEvent) _showWindow();
    });
    _lockListener = lock.addListener((event) {
      if (event is MenuItemClickedEvent && _isSessionUnlocked()) _lockSession();
    });
    _exitListener = exit.addListener((event) {
      if (event is MenuItemClickedEvent) _exit();
    });
    lock.isEnabled = _lockEnabled;

    menu.addItem(open);
    menu.addItem(lock);
    menu.addSeparator();
    menu.addItem(exit);
    tray.setContextMenu(menu);

    _menu = menu; // без этой ссылки GC убивает нативное меню
    _openItem = open;
    _lockItem = lock;
    _exitItem = exit;
  }

  void _onTrayEvent(TrayIconEvent event) {
    // Double-click → показать/скрыть. Linux клики не доставляет — там меню.
    // Одиночный клик сознательно без действия.
    if (event is TrayIconDoubleClickedEvent) _toggleWindow();
  }

  void _onWindowEvent(WindowEvent event) {
    if (_exiting) return; // выход уже идёт, закрытию не мешаем
    if (event is! WindowCloseRequestedEvent) return;

    // Отмена строго СИНХРОННО: после await нативный запрос может уйти в
    // закрытие окна, и прятать в трей будет уже нечего.
    event.request.cancel();
    unawaited(_resolveCloseRequest());
  }

  Future<void> _resolveCloseRequest() async {
    var closeToTray = false;
    try {
      closeToTray = (await _settings.get()).closeToTray;
    } catch (e) {
      AppLogger.error('Tray: settings read failed (${e.runtimeType})');
    }
    if (_exiting) return;
    if (closeToTray && _trayReady) {
      _window?.hide();
      return;
    }
    _exit(); // closeToTray = false или трея нет → завершаемся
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
    _disposeTray(); // иконка уходит из трея сразу
    _window?.hide(); // окно уходит сразу, shutdown ждём без UI
    // close() не зовём: shutdown Flutter-раннера упрётся в тот же Dart_Cleanup.
    _exitTimer ??= Timer(_exitDeadline, _hardExit);
    unawaited(_shutdown());
  }

  Future<void> _shutdown() async {
    final hook = _beforeExit;
    if (hook != null) {
      try {
        // Разблокирует ConnectNamedPipe → изолят safebox-autofill-pipe
        // завершается сам._best-effort: мог не подключиться к пайпу.
        await hook().timeout(_shutdownTimeout);
      } catch (e) {
        AppLogger.error('Tray: shutdown hook failed (${e.runtimeType})');
      }
    }
    _hardExit();
  }

  Never _hardExit() {
    _exitTimer?.cancel();
    _exitTimer = null;
    // exit(0) сначала гасит изоляты и вечно ждёт safepoint от изолята,
    // застрявшего в блокирующем ConnectNamedPipe. TerminateProcess/SIGKILL
    // не трогает Dart VM — процесс уходит вместе со всеми изолятами.
    Process.killPid(pid, ProcessSignal.sigkill);
    exit(0); // страховка; в норме недостижимо
  }

  void _disposeTray() {
    _trayReady = false;

    final tray = _tray;
    final trayListener = _trayListener;
    if (tray != null && trayListener != null) tray.removeListener(trayListener);
    _trayListener = null;

    _removeItemListener(_openItem, _openListener);
    _removeItemListener(_lockItem, _lockListener);
    _removeItemListener(_exitItem, _exitListener);
    _openListener = null;
    _lockListener = null;
    _exitListener = null;

    tray?.setContextMenu(null);
    tray?.dispose();
    _tray = null;

    _openItem?.dispose();
    _lockItem?.dispose();
    _exitItem?.dispose();
    _openItem = null;
    _lockItem = null;
    _exitItem = null;

    _menu?.dispose();
    _menu = null;

    _iconImage?.dispose();
    _iconImage = null;
  }

  void _removeItemListener(MenuItem? item, ListenerId? listener) {
    if (item != null && listener != null) item.removeListener(listener);
  }
}
