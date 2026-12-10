import 'package:safebox/data/hibp/hibp_client.dart';

/// In-memory кэш результатов HIBP проверок
class HibpCache {
  final Map<String, HibpResult> _cache = {};

  /// Получить кэшированный результат для хеша пароля
  HibpResult? get(String passwordHash) => _cache[passwordHash];

  /// Сохранить результат в кэш
  void set(String passwordHash, HibpResult result) {
    _cache[passwordHash] = result;
  }

  /// Проверить, есть ли результат в кэше
  bool has(String passwordHash) => _cache.containsKey(passwordHash);

  /// Очистить весь кэш
  void clear() => _cache.clear();

  /// Количество кэшированных записей
  int get length => _cache.length;
}
