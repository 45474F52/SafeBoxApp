import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:uuid/uuid.dart';

abstract final class VaultGeneration {
  static const _key = 'sb_vault_generation';
  static const _storage = FlutterSecureStorage();

  static String? _cached;

  static Future<String?> id() async {
    if (_cached != null) return _cached;

    try {
      _cached = await _storage.read(key: _key);
    } catch (_) {
      _cached = null;
    }

    return _cached;
  }

  static Future<String> getOrCreate() async {
    final existing = await id();

    if (existing != null) return existing;

    final fresh = const Uuid().v4();

    await _storage.write(key: _key, value: fresh);

    _cached = fresh;

    return fresh;
  }

  static void dropCache() {
    _cached = null;
  }
}