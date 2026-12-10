import 'package:crypto/crypto.dart';
import 'package:pool/pool.dart';
import 'package:safebox/data/hibp/hibp_cache.dart';
import 'package:safebox/data/hibp/hibp_client.dart';
import 'package:safebox/domain/security/hibp_checker.dart';

class HibpCheckerImpl implements HibpChecker {
  HibpCheckerImpl({required HibpClient client})
    : _client = client,
      _cache = HibpCache();

  final HibpClient _client;
  final HibpCache _cache;
  bool _hasNetworkError = false;

  @override
  bool get hasNetworkError => _hasNetworkError;

  @override
  Future<HibpCheckResult?> checkPassword(String password) async {
    final hash = _hashPassword(password);

    // Проверяем кэш
    final cached = _cache.get(hash);
    if (cached != null && !cached.isNetworkError) {
      _hasNetworkError = false;
      return HibpCheckResult(
        isPwned: cached.isPwned,
        pwnedCount: cached.pwnedCount,
      );
    }

    // Делаем запрос
    final result = await _client.checkPassword(password);

    if (result.isNetworkError) {
      _hasNetworkError = true;
      return null;
    }

    // Кэшируем только успешные результаты
    _cache.set(hash, result);
    _hasNetworkError = false;

    return HibpCheckResult(
      isPwned: result.isPwned,
      pwnedCount: result.pwnedCount,
    );
  }

  @override
  Future<Map<String, HibpCheckResult>> checkPasswordsBatch(
    List<String> passwords, {
    void Function(HibpCheckProgress)? onProgress,
    int concurrency = 5,
  }) async {
    if (passwords.isEmpty) return {};

    final results = <String, HibpCheckResult>{};
    final pool = Pool(concurrency);
    var checked = 0;
    var found = 0;

    final futures = passwords.map((password) async {
      await pool.withResource(() async {
        final result = await checkPassword(password);
        if (result != null) {
          results[password] = result;
          if (result.isPwned) found++;
        }
        checked++;
        onProgress?.call(
          HibpCheckProgress(
            checked: checked,
            total: passwords.length,
            found: found,
          ),
        );
      });
    });

    await Future.wait(futures);
    return results;
  }

  String _hashPassword(String password) {
    // Используем SHA-1 хеш для кэширования (не логировать!)
    return sha1.convert(password.codeUnits).toString();
  }
}
