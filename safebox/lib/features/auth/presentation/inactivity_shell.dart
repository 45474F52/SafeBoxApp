import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/providers/contracts.dart';
import 'package:safebox/app/providers/providers.dart';
import 'package:safebox/core/utils/platform_extensions.dart';
import 'package:safebox/domain/session/session_state.dart';
import 'package:safebox/features/auth/application/lock_controller.dart';

/// Глобальная обёртка (MaterialApp.router.builder): автоблокировка по wall-clock.
/// Активность: pointer down / move / hover (десктопный курсор) / scroll / клавиатура.
class InactivityShell extends ConsumerStatefulWidget {
  const InactivityShell({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<InactivityShell> createState() => _InactivityShellState();
}

class _InactivityShellState extends ConsumerState<InactivityShell>
    with WidgetsBindingObserver {
  static const _tick = Duration(seconds: 1);
  static const _emergencyWriteInterval = Duration(minutes: 5);

  Timer? _timer;
  DateTime? _lastActivity;
  DateTime? _lastEmergencyWrite;
  Duration? _timeout; // null = «Никогда»
  bool _lockOnBackground = true;
  bool _tickBusy = false;
  bool _locking = false;
  bool _sessionInitialized = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    HardwareKeyboard.instance.addHandler(_onKey);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }

  bool _onKey(KeyEvent event) {
    _markActivity();
    return false; // событие не перехватываем
  }

  void _markActivity() {
    if (ref.read(sessionControllerProvider) is! SessionUnlocked) return;
    if (_lastActivity != null) _lastActivity = DateTime.now();
    _touchEmergencyActivity();
  }

  void _onSession(SessionState session) {
    if (session is SessionUnlocked) {
      _lastActivity = DateTime.now();
      _lastEmergencyWrite = DateTime.now();
      _timer ??= Timer.periodic(_tick, (_) => _onTick());
      unawaited(() async {
        try {
          await ref
              .read(emergencyAccessRepositoryProvider)
              .updateLastActivity();
        } catch (_) {
          // best effort: конфиг выключен или недоступен
        }
      }());
    } else {
      _timer?.cancel();
      _timer = null;
      _lastActivity = null;
      _lastEmergencyWrite = null;
      _timeout = null;
      _lockOnBackground = true;
    }
  }

  void _touchEmergencyActivity() {
    if (ref.read(sessionControllerProvider) is! SessionUnlocked) return;
    final now = DateTime.now();
    final last = _lastEmergencyWrite;
    if (last != null && now.difference(last) < _emergencyWriteInterval) return;
    _lastEmergencyWrite = now;
    unawaited(() async {
      try {
        await ref.read(emergencyAccessRepositoryProvider).updateLastActivity();
      } catch (_) {
        // best effort: конфиг выключен или недоступен
      }
    }());
  }

  Future<void> _onTick() async {
    if (_tickBusy || _locking) return;
    if (ref.read(sessionControllerProvider) is! SessionUnlocked) return;
    if (ref.read(vaultBusyProvider)) {
      _lastActivity = DateTime.now(); // критическая секция — не блокируем
      return;
    }
    _tickBusy = true;
    try {
      // get() бьёт в кэш репозитория: настройки подхватываются без IO.
      final settings = await ref.read(settingsRepositoryProvider).get();
      _timeout = settings.autoLockTimeout;
      _lockOnBackground = settings.lockOnBackground;

      final timeout = _timeout;
      final last = _lastActivity;
      if (timeout == null || timeout <= Duration.zero || last == null) return;
      if (DateTime.now().difference(last) >= timeout) await _lock();
    } catch (_) {
      // Репозиторий недоступен (lock/invalidate) — ждём следующий такт.
    } finally {
      _tickBusy = false;
    }
  }

  Future<void> _lock() async {
    if (_locking) return;
    if (ref.read(sessionControllerProvider) is! SessionUnlocked) return;
    if (ref.read(vaultBusyProvider)) return;
    _locking = true;
    try {
      await ref
          .read(lockControllerProvider.notifier)
          .lock(reason: LockReason.timeout);
    } finally {
      _locking = false;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
        // Свернули → сразу (если пользователь не запретил). Решение из кэша,
        // синхронно: на мобильных таймеры в фоне могут не тикать.
        if (PlatformExtensions.isMobile && _lockOnBackground) _lock();
      case AppLifecycleState.resumed:
        _onResume();
      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
        break; // inactive = потеря фокуса/системный диалог, не блокируем
    }
  }

  void _onResume() {
    if (ref.read(sessionControllerProvider) is! SessionUnlocked) return;
    final timeout = _timeout;
    final last = _lastActivity;
    if (timeout != null &&
        timeout > Duration.zero &&
        last != null &&
        DateTime.now().difference(last) >= timeout) {
      _lock();
      return;
    }
    _lastActivity = DateTime.now();
    _timer ??= Timer.periodic(_tick, (_) => _onTick());
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<SessionState>(
      sessionControllerProvider,
      (_, next) => _onSession(next),
    );

    if (!_sessionInitialized) {
      _sessionInitialized = true;
      _onSession(ref.read(sessionControllerProvider));
    }
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _markActivity(),
      onPointerMove: (_) => _markActivity(),
      onPointerHover: (_) => _markActivity(),
      onPointerSignal: (_) => _markActivity(),
      child: widget.child,
    );
  }
}
