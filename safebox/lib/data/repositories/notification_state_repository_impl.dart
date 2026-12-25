import 'dart:async';
import 'dart:convert';

import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/data/mappers/notification_state_mapper.dart';
import 'package:safebox/data/storage/plain_json_storage.dart';
import 'package:safebox/domain/notifications/notification_state.dart';
import 'package:safebox/domain/repositories/notification_state_repository.dart';

final class NotificationStateRepositoryImpl
    implements NotificationStateRepository {
  NotificationStateRepositoryImpl({required PlainJsonStorage storage})
    : _storage = storage;

  final PlainJsonStorage _storage;
  NotificationState? _cache;
  Future<void> _queue = Future<void>.value();

  @override
  Future<NotificationState> get() => _serialized(() async {
    final cached = _cache;
    if (cached != null) return cached;
    return _cache = await _load();
  });

  @override
  Future<void> markRun(String key, {DateTime? at}) => _serialized(() async {
    final current = await _load();
    final next = current.copyWith(
      lastRun: {...current.lastRun, key: (at ?? DateTime.now()).toUtc()},
    );
    await _write(next);
  });

  @override
  Future<void> setMarker(String key, String value) => _serialized(() async {
    final current = await _load();
    await _write(current.copyWith(markers: {...current.markers, key: value}));
  });

  @override
  Future<void> clear() => _serialized(() async {
    await _storage.delete();
    _cache = const NotificationState();
  });

  Future<NotificationState> _load() async {
    final cached = _cache;
    if (cached != null) return cached;
    try {
      final raw = await _storage.read();
      if (raw == null) return const NotificationState();
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return const NotificationState();
      return NotificationStateMapper.fromJson(decoded);
    } catch (e) {
      AppLogger.warning('Notification state corrupt (${e.runtimeType})');
      return const NotificationState();
    }
  }

  Future<void> _write(NotificationState next) async {
    await _storage.write(jsonEncode(NotificationStateMapper.toJson(next)));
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
