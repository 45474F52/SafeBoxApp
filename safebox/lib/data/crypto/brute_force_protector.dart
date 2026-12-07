import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hashlib/hashlib.dart';
import 'package:safebox/core/error/auth_exception.dart';
import 'package:safebox/core/error/storage_exception.dart';
import 'package:safebox/data/mappers/brute_force_state_mapper.dart';
import 'package:safebox/domain/entities/brute_force_state.dart';

/// Progressive backoff против подбора мастер-пароля.
///
/// Файл security_state.json подписан HMAC-SHA256; ключ подписи живёт
/// в системном keystore (DPAPI / Keychain / Keystore), не на диске.
/// Подделать файл или перенести на другую машину/пользователя нельзя.
/// Все публичные операции сериализованы внутренним gate — lost update невозможен.
final class BruteForceProtector {
  BruteForceProtector({
    required Directory appSupportDir,
    required FlutterSecureStorage secureStorage,
  }) : _appSupportDir = appSupportDir,
       _secureStorage = secureStorage;

  /// Неудач до первой блокировки.
  static const int freeAttempts = 3;

  static const String _stateFileName = 'security_state.json';
  static const String _macKeyStorageKey = 'safebox.security_state.mac_key';
  static const int _macKeyLength = 32;

  static const Duration _tier3 = Duration(seconds: 30);
  static const Duration _tier4 = Duration(minutes: 5);
  static const Duration _tier5 = Duration(minutes: 30);
  static const Duration _tierMax = Duration(hours: 2);
  static const int _maxTierAttempts = 6;

  final Directory _appSupportDir;
  final FlutterSecureStorage _secureStorage;

  BruteForceState? _cached;
  Uint8List? _macKey;
  Future<void> _gate = Future<void>.value();

  // --- Public API ---

  /// Бросает AuthException('locked_out', retryAfter: ...), если вход запрещён.
  /// Вызывается ДО KDF — заблокированный отказ дешёвый.
  Future<BruteForceState> checkCanAttempt() => _synchronized(() async {
    final state = await _load();
    final remaining = _remaining(state);
    if (remaining != null) {
      throw AuthException(AuthErrorCode.lockedOut, retryAfter: remaining);
    }
    return state;
  });

  /// Read-only для UI: сколько осталось блокировки, null — не заблокирован.
  Future<Duration?> lockoutRemaining() =>
      _synchronized(() async => _remaining(await _load()));

  /// Неверный пароль. Персист ДО возврата — краш не теряет счётчик.
  Future<BruteForceState> recordFailure() => _synchronized(() async {
    final state = await _load();
    final now = _now(state);
    final attempts = state.failedAttempts + 1;
    final next = BruteForceState(
      failedAttempts: attempts,
      lockoutUntil: attempts >= freeAttempts
          ? now.add(_lockoutDuration(attempts))
          : null,
      lastAttemptAt: now,
    );
    await _save(next);
    return next;
  });

  /// Верный пароль — полный сброс.
  Future<void> recordSuccess() => _synchronized(() async {
    final state = await _load();
    await _save(
      BruteForceState(
        failedAttempts: 0,
        lockoutUntil: null,
        lastAttemptAt: _now(state),
      ),
    );
  });

  Future<BruteForceState> currentState() => _synchronized(_load);

  // --- Internals ---

  Duration _lockoutDuration(int attempts) => switch (attempts) {
    3 => _tier3,
    4 => _tier4,
    5 => _tier5,
    _ => _tierMax, // 6+
  };

  Duration? _remaining(BruteForceState state) {
    final until = state.lockoutUntil;
    if (until == null) return null;
    final now = _now(state);
    return now.isBefore(until) ? until.difference(now) : null;
  }

  /// Монотонные часы: откат системного времени не сокращает блокировку.
  /// Обгон вперёд — принятое ограничение (нужен trusted time).
  DateTime _now(BruteForceState state) {
    final wall = DateTime.now().toUtc();
    return wall.isBefore(state.lastAttemptAt) ? state.lastAttemptAt : wall;
  }

  Future<File> get _file async {
    final dir = _appSupportDir;
    if (!await dir.exists()) await dir.create(recursive: true);
    return File('${dir.path}${Platform.pathSeparator}$_stateFileName');
  }

  Future<BruteForceState> _load() async {
    final cached = _cached;
    if (cached != null) return cached;

    final file = await _file;
    final fileExists = await file.exists();
    final storedKey = await _readMacKey();

    if (!fileExists && storedKey == null) {
      // Первый запуск / апгрейд: ни файла, ни ключа — чистое состояние.
      final key = await _createMacKey();
      final initial = BruteForceState.initial();
      await _saveWithKey(initial, key);
      return initial;
    }

    if (!fileExists) {
      // Ключ есть, файл удалён → вмешательство. Fail-closed.
      return _tamperFallback(storedKey!);
    }

    if (storedKey == null) {
      // Файл есть, ключ утрачен → подпись не проверить. Fail-closed.
      final key = await _createMacKey();
      return _tamperFallback(key);
    }

    final String raw;
    try {
      raw = await file.readAsString();
    } on FileSystemException {
      throw const StorageException('security state read failed');
    }

    final state = _decodeVerified(raw, storedKey);
    if (state == null) return _tamperFallback(storedKey);
    _cached = state;
    return state;
  }

  /// Подписываем точную строку payload — без канонизации JSON.
  BruteForceState? _decodeVerified(String raw, Uint8List key) {
    try {
      final envelope = jsonDecode(raw);
      if (envelope is! Map<String, dynamic>) return null;
      final data = envelope['data'];
      final mac = envelope['mac'];
      if (data is! String || mac is! String) return null;

      final Uint8List actualMac;
      try {
        actualMac = base64Decode(mac);
      } on FormatException {
        return null;
      }
      if (!_constantTimeEqual(_mac(key, data), actualMac)) return null;

      final payload = jsonDecode(data);
      if (payload is! Map<String, dynamic>) return null;
      return bruteForceStateFromDto(BruteForceStateDto.fromJson(payload));
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }

  Future<BruteForceState> _tamperFallback(Uint8List key) async {
    final now = DateTime.now().toUtc();
    final state = BruteForceState(
      failedAttempts: _maxTierAttempts,
      lockoutUntil: now.add(_tierMax),
      lastAttemptAt: now,
    );
    await _saveWithKey(state, key);
    return state;
  }

  Future<Uint8List?> _readMacKey() async {
    final cached = _macKey;
    if (cached != null) return cached;
    final String? raw;
    try {
      raw = await _secureStorage.read(key: _macKeyStorageKey);
    } catch (_) {
      // Keystore недоступен — тихий сброс запрещён (fail-closed).
      throw const StorageException('security keystore unavailable');
    }
    if (raw == null) return null;
    try {
      final key = base64Decode(raw);
      if (key.length != _macKeyLength) return null; // повреждён → утрачен
      _macKey = key;
      return key;
    } on FormatException {
      return null;
    }
  }

  Future<Uint8List> _createMacKey() async {
    final random = Random.secure();
    final key = Uint8List.fromList(
      List.generate(_macKeyLength, (_) => random.nextInt(256)),
    );
    try {
      await _secureStorage.write(
        key: _macKeyStorageKey,
        value: base64Encode(key),
      );
    } catch (_) {
      throw const StorageException('security keystore unavailable');
    }
    _macKey = key;
    return key;
  }

  Uint8List _mac(Uint8List key, String data) =>
      HMAC(sha256).sign(key, utf8.encode(data)).bytes;

  Future<void> _save(BruteForceState state) async {
    final key = _macKey ?? await _readMacKey() ?? await _createMacKey();
    await _saveWithKey(state, key);
  }

  Future<void> _saveWithKey(BruteForceState state, Uint8List key) async {
    _cached = state; // счётчик живёт в памяти даже при сбое записи
    _macKey = key;
    final data = jsonEncode(bruteForceStateToDto(state).toJson());
    final envelope = jsonEncode({
      'data': data,
      'mac': base64Encode(_mac(key, data)),
    });
    final file = await _file;
    final tmp = File('${file.path}.tmp');
    try {
      await tmp.writeAsString(envelope, flush: true);
      await tmp.rename(file.path);
    } on FileSystemException {
      throw const StorageException('security state write failed');
    }
  }

  bool _constantTimeEqual(Uint8List a, Uint8List b) {
    if (a.length != b.length) return false;
    var result = 0;
    for (var i = 0; i < a.length; i++) {
      result |= a[i] ^ b[i];
    }
    return result == 0;
  }

  Future<T> _synchronized<T>(Future<T> Function() action) {
    final previous = _gate;
    final completer = Completer<void>();
    _gate = completer.future;
    return previous
        .then((_) => action())
        .whenComplete(() => completer.complete());
  }
}
