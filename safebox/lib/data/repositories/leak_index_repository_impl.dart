import 'dart:async';
import 'dart:convert';

import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/data/mappers/leak_index_mapper.dart';
import 'package:safebox/data/storage/plain_json_storage.dart';
import 'package:safebox/domain/entities/password_leak_info.dart';
import 'package:safebox/domain/repositories/leak_index_repository.dart';

final class LeakIndexRepositoryImpl implements LeakIndexRepository {
  LeakIndexRepositoryImpl({required PlainJsonStorage storage})
    : _storage = storage;

  final PlainJsonStorage _storage;
  Map<String, PasswordLeakInfo>? _cache;
  Future<void> _queue = Future<void>.value();

  @override
  Future<Map<String, PasswordLeakInfo>> getAll() => _serialized(() async {
    final cached = _cache;
    if (cached != null) return cached;
    return _cache = await _load();
  });

  @override
  Future<void> putAll(Map<String, PasswordLeakInfo> entries) =>
      _serialized(() async {
        if (entries.isEmpty) return;
        final current = await _load();
        await _write({...current, ...entries});
      });

  @override
  Future<void> removeMany(Iterable<String> ids) => _serialized(() async {
    final victims = ids.toSet();
    if (victims.isEmpty) return;
    final current = await _load();
    if (!current.keys.any(victims.contains)) return;
    await _write({...current}..removeWhere((k, _) => victims.contains(k)));
  });

  @override
  Future<void> clear() => _serialized(() async {
    await _storage.delete();
    _cache = const {};
  });

  Future<Map<String, PasswordLeakInfo>> _load() async {
    final cached = _cache;
    if (cached != null) return cached;
    try {
      final raw = await _storage.read();
      if (raw == null) return const {};
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return const {};
      return LeakIndexMapper.fromJson(decoded);
    } catch (e) {
      AppLogger.warning('Leak index corrupt (${e.runtimeType})');
      return const {};
    }
  }

  Future<void> _write(Map<String, PasswordLeakInfo> next) async {
    await _storage.write(jsonEncode(LeakIndexMapper.toJson(next)));
    _cache = next;
  }

  Future<T> _serialized<T>(Future<T> Function() action) {
    final completer = Completer<T>();
    _queue = _queue.then((_) async {
      try {
        completer.complete(await action());
      } catch (e, s) {
        completer.completeError(e, s);
      }
    });
    return completer.future;
  }
}
