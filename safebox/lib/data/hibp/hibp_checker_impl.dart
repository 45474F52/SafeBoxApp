import 'package:crypto/crypto.dart';
import 'package:pool/pool.dart';
import 'package:safebox/data/hibp/hibp_cache.dart';
import 'package:safebox/data/hibp/hibp_client.dart';
import 'package:safebox/domain/security/hibp_checker.dart';

final class HibpCheckerImpl implements HibpChecker {
  HibpCheckerImpl({required HibpClient client, required HibpCache cache})
    : _client = client,
      _cache = cache;

  final HibpClient _client;
  final HibpCache _cache;

  bool _hasNetworkError = false;

  @override
  bool get hasNetworkError => _hasNetworkError;

  @override
  Future<HibpCheckResult?> checkPassword(
    String password, {
    bool Function()? shouldContinue,
  }) async {
    if (shouldContinue != null && !shouldContinue()) {
      return null;
    }

    final hash = _hashPassword(password);

    final cached = _cache.get(hash);
    if (cached != null && !cached.isNetworkError) {
      if (shouldContinue != null && !shouldContinue()) {
        return null;
      }

      _hasNetworkError = false;
      return HibpCheckResult(
        isPwned: cached.isPwned,
        pwnedCount: cached.pwnedCount,
      );
    }

    final result = await _client.checkPassword(password);

    // Даже если отменили во время запроса, успешный результат можно закэшировать.
    if (!result.isNetworkError) {
      _cache.set(hash, result);
    }

    if (shouldContinue != null && !shouldContinue()) {
      return null;
    }

    if (result.isNetworkError) {
      _hasNetworkError = true;
      return null;
    }

    _hasNetworkError = false;

    return HibpCheckResult(
      isPwned: result.isPwned,
      pwnedCount: result.pwnedCount,
    );
  }

  @override
  Future<Map<String, HibpCheckResult>> checkPasswordsBatch(
    List<String> passwords, {
    void Function(HibpCheckProgress progress)? onProgress,
    bool Function()? shouldContinue,
    int concurrency = 5,
  }) async {
    _hasNetworkError = false;

    if (passwords.isEmpty) return const {};

    final results = <String, HibpCheckResult>{};
    final pool = Pool(concurrency);

    var checked = 0;
    var found = 0;

    bool alive() => shouldContinue == null || shouldContinue();

    try {
      await Future.wait(
        passwords.map((password) async {
          if (!alive()) return;

          await pool.withResource(() async {
            if (!alive()) return;

            final result = await checkPassword(
              password,
              shouldContinue: shouldContinue,
            );

            if (!alive()) return;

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
        }),
      );
    } finally {
      await pool.close();
    }

    return results;
  }

  String _hashPassword(String password) {
    return sha1.convert(password.codeUnits).toString();
  }
}
