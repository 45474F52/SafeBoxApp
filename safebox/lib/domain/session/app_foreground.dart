import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Приложение в foreground? Гейт для pairing/sync-уведомлений.
/// mobile: AppLifecycleState == resumed;
/// desktop: окно не свёрнуто/не скрыто в трей.
final appForegroundProvider = NotifierProvider<AppForegroundController, bool>(
  AppForegroundController.new,
);

final class AppForegroundController extends Notifier<bool> {
  bool _lifecycleForeground = true;
  bool _windowHidden = false;

  @override
  bool build() => true;

  void setLifecycleForeground(bool value) {
    if (_lifecycleForeground == value) return;
    _lifecycleForeground = value;
    _apply();
  }

  /// Свёрнуто в трей / скрыто / минимизировано (desktop).
  void setWindowHidden(bool value) {
    if (_windowHidden == value) return;
    _windowHidden = value;
    _apply();
  }

  void _apply() {
    final next = _lifecycleForeground && !_windowHidden;
    if (state != next) state = next;
  }
}
