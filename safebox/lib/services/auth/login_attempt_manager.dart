import 'package:shared_preferences/shared_preferences.dart';

class LoginAttemptManager {
  static const _attemptsKey = 'sb_login_attempts';
  static const _lockoutKey = 'sb_lockout_time';

  static final _prefs = SharedPreferencesAsync();

  /// (порог попыток, длительность локирования).
  /// Порог срабатывает, когда attempts >= threshold.
  static const List<(int, Duration)> _tiers = [
    (5, Duration(seconds: 30)),
    (10, Duration(minutes: 5)),
    (15, Duration(minutes: 30)),
    (20, Duration(hours: 2)),
  ];

  static Duration _lockoutForAttempts(int attempts) {
    var duration = Duration.zero;

    for (final (threshold, tierDuration) in _tiers) {
      if (attempts >= threshold) {
        duration = tierDuration;
      } else {
        break;
      }
    }

    return duration;
  }

  /// Возвращает оставшееся время локирования в секундах.
  /// 0 — локирования нет, попытка разрешена.
  static Future<int> getRemainingLockoutSeconds() async {
    final lockoutTime = await _getLockoutTime();

    if (lockoutTime == null) return 0;

    final remaining = lockoutTime - DateTime.now().microsecondsSinceEpoch;

    if (remaining <= 0) {
      // Локирование истекло — сбрасываем счётчик.
      await resetAttempts();
      return 0;
    }

    return remaining ~/ Duration.microsecondsPerSecond;
  }

  static Future<bool> canAttemptLogin() async {
    return (await getRemainingLockoutSeconds()) == 0;
  }

  static Future<void> incrementAttempts() async {
    final attempts = await _getAttemptsCount() + 1;

    await _prefs.setInt(_attemptsKey, attempts);

    final lockout = _lockoutForAttempts(attempts);

    if (lockout > Duration.zero) {
      final lockoutTime =
          DateTime.now().add(lockout).microsecondsSinceEpoch;

      await _prefs.setInt(_lockoutKey, lockoutTime);
    }
  }

  static Future<void> resetAttempts() async {
    await _prefs.remove(_attemptsKey);
    await _prefs.remove(_lockoutKey);
  }

  static Future<int> _getAttemptsCount() async {
    return await _prefs.getInt(_attemptsKey) ?? 0;
  }

  static Future<int?> _getLockoutTime() async {
    return await _prefs.getInt(_lockoutKey);
  }
}