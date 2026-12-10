import 'package:riverpod/riverpod.dart';

/// Результат проверки пароля на утечки
class HibpCheckResult {
  const HibpCheckResult({required this.isPwned, required this.pwnedCount});

  final bool isPwned;
  final int pwnedCount;
}

/// Прогресс batch-проверки паролей
class HibpCheckProgress {
  const HibpCheckProgress({
    required this.checked,
    required this.total,
    required this.found,
  });

  final int checked;
  final int total;
  final int found;
}

/// Контракт для проверки паролей на утечки
abstract interface class HibpChecker {
  /// Проверить один пароль
  Future<HibpCheckResult?> checkPassword(
    String password, {
    bool Function()? shouldContinue,
  });

  /// Batch-проверка списка паролей с прогрессом
  Future<Map<String, HibpCheckResult>> checkPasswordsBatch(
    List<String> passwords, {
    void Function(HibpCheckProgress progress)? onProgress,
    bool Function()? shouldContinue,
    int concurrency = 5,
  });

  /// Проверить, была ли ошибка сети в последней проверке
  bool get hasNetworkError;
}

final hibpCheckerProvider = Provider<HibpChecker>(
  (ref) =>
      throw UnimplementedError('HibpChecker: нужен override в app/providers'),
);
