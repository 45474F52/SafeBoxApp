import 'dart:async';
import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:safebox/core/logging/app_logger.dart';

/// Результат проверки пароля через HIBP API
class HibpResult {
  const HibpResult({
    required this.isPwned,
    required this.pwnedCount,
    required this.isNetworkError,
  });

  final bool isPwned;
  final int pwnedCount;
  final bool isNetworkError;

  factory HibpResult.networkError() =>
      const HibpResult(isPwned: false, pwnedCount: 0, isNetworkError: true);
}

/// Клиент для проверки паролей через Have I Been Pwned API с k-anonymity
class HibpClient {
  HibpClient({
    http.Client? httpClient,
    this.timeout = const Duration(seconds: 5),
  }) : _httpClient = httpClient ?? http.Client();

  final http.Client _httpClient;
  final Duration timeout;

  static const _apiBaseUrl = 'https://api.pwnedpasswords.com/range/';
  static const _userAgent = 'SafeBox/1.0';

  /// Проверяет пароль на утечки через HIBP API
  /// Пароль и полный хеш никогда не покидают устройство
  Future<HibpResult> checkPassword(String password) async {
    try {
      // 1. Хешируем пароль SHA-1 локально
      final hashBytes = utf8.encode(password);
      final sha1Hash = sha1.convert(hashBytes).toString().toUpperCase();

      // 2. Отправляем только первые 5 символов (k-anonymity)
      final prefix = sha1Hash.substring(0, 5);
      final suffix = sha1Hash.substring(5);

      final uri = Uri.parse('$_apiBaseUrl$prefix');

      final response = await _httpClient
          .get(
            uri,
            headers: {
              'Add-Padding': 'true', // Защита от traffic analysis
              'User-Agent': _userAgent,
            },
          )
          .timeout(timeout);

      if (response.statusCode != 200) {
        AppLogger.warning('HIBP API: HTTP ${response.statusCode}');
        return HibpResult.networkError();
      }

      // 3. Парсим ответ: ищем наш суффикс в списке
      final lines = response.body.split('\n');
      for (final line in lines) {
        if (line.isEmpty) continue;
        final parts = line.split(':');
        if (parts.length != 2) continue;

        final hashSuffix = parts[0].trim().toUpperCase();
        if (hashSuffix == suffix) {
          final count = int.tryParse(parts[1].trim()) ?? 0;
          return HibpResult(
            isPwned: count > 0,
            pwnedCount: count,
            isNetworkError: false,
          );
        }
      }

      // Суффикс не найден — пароль не утёк
      return const HibpResult(
        isPwned: false,
        pwnedCount: 0,
        isNetworkError: false,
      );
    } on TimeoutException {
      AppLogger.warning('HIBP API: timeout');
      return HibpResult.networkError();
    } catch (e, s) {
      AppLogger.error('HIBP API error: ${e.runtimeType}, stackTrace: $s');
      return HibpResult.networkError();
    }
  }

  void dispose() {
    _httpClient.close();
  }
}
