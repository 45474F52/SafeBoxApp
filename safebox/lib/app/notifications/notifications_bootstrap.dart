import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/providers/notification_providers.dart';
import 'package:safebox/core/utils/platform_extensions.dart';
import 'package:safebox/domain/session/app_foreground.dart';
import 'package:window_manager/window_manager.dart' as native;

/// Трекает foreground/background (гейт pairing/sync) и делает catch-up
/// проверок при возврате в приложение.
///
/// mobile: AppLifecycleState == resumed.
/// desktop: окно видимо и не свёрнуто (скрытие в трей ловим опросом —
/// Flutter не меняет lifecycle при window.hide()).
class NotificationsBootstrap extends ConsumerStatefulWidget {
  const NotificationsBootstrap({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<NotificationsBootstrap> createState() =>
      _NotificationsBootstrapState();
}

class _NotificationsBootstrapState extends ConsumerState<NotificationsBootstrap>
    with WidgetsBindingObserver {
  static const _windowPoll = Duration(seconds: 1);

  Timer? _windowTimer;
  AppLifecycleState? _lifecycle;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _lifecycle = WidgetsBinding.instance.lifecycleState;
    if (PlatformExtensions.isDesktop) {
      _windowTimer = Timer.periodic(_windowPoll, (_) => _syncWindow());
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _applyForeground();
      unawaited(ref.read(notificationSchedulerProvider).runDue());
    });
  }

  @override
  void dispose() {
    _windowTimer?.cancel();
    _windowTimer = null;
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _lifecycle = state;
    _applyForeground();
    if (state == AppLifecycleState.resumed) {
      unawaited(ref.read(notificationSchedulerProvider).runDue());
    }
  }

  void _syncWindow() {
    if (!mounted || !PlatformExtensions.isDesktop) return;
    final window = native.WindowManager.instance.getCurrent();
    final hidden = window == null
        ? false
        : (!window.isVisible || window.isMinimized);
    ref.read(appForegroundProvider.notifier).setWindowHidden(hidden);
  }

  void _applyForeground() {
    final state = _lifecycle;
    final foreground = state == null || state == AppLifecycleState.resumed;
    ref.read(appForegroundProvider.notifier).setLifecycleForeground(foreground);
    _syncWindow();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
