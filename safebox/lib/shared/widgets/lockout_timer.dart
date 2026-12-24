import 'dart:async';
import 'dart:ui';
import 'package:safebox/app/l10n/app_localizations.dart';

/// Формат оставшегося времени блокировки (общий для login/usb).
String formatLockoutRetry(AppLocalizations s, Duration left) {
  final total = (left.inMilliseconds / 1000).ceil();
  if (total < 60) return s.loginRetrySeconds(total);
  return s.loginRetryClock(
    (total ~/ 60).toString(),
    (total % 60).toString().padLeft(2, '0'),
  );
}

/// Тикающий лок-аут. [onTick] — перерисовка владельца.
class LockoutTimer {
  LockoutTimer({required this.onTick});
  final VoidCallback onTick;

  Timer? _timer;
  DateTime? _end;

  DateTime? get endsAt => _end;
  bool get isActive {
    final end = _end;
    return end != null && DateTime.now().isBefore(end);
  }

  Duration get remaining =>
      isActive ? _end!.difference(DateTime.now()) : Duration.zero;

  void start(Duration retryAfter) {
    _end = DateTime.now().add(retryAfter);
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => onTick());
  }

  void dispose() => _timer?.cancel();
}
