import 'dart:convert';
import 'dart:io';

import 'package:safebox/core/error/sync_exception.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/data/mappers/paired_device_dto.dart';
import 'package:safebox/data/storage/plain_json_storage.dart';
import 'package:safebox/domain/entities/paired_device.dart';
import 'package:safebox/domain/repositories/paired_devices_repository.dart';

/// Доверенные устройства: fingerprint + публичный ключ + alias.
/// Секретов нет, поэтому plain JSON (как настройки). Кэш в памяти сессии.
final class PairedDevicesRepositoryImpl implements PairedDevicesRepository {
  PairedDevicesRepositoryImpl({required PlainJsonStorage storage})
    : _storage = storage;

  static const _formatVersion = 1;

  final PlainJsonStorage _storage;
  Map<String, PairedDevice>? _cache;

  @override
  Future<List<PairedDevice>> getAll() async {
    await _load();
    final list = _cache!.values.toList()
      ..sort((a, b) => a.alias.compareTo(b.alias));
    return List.unmodifiable(list);
  }

  @override
  Future<PairedDevice?> getByFingerprint(String fingerprint) async {
    await _load();
    return _cache![fingerprint];
  }

  @override
  Future<void> save(PairedDevice device) async {
    await _load();
    _cache![device.fingerprint] = device;
    await _persist();
  }

  @override
  Future<void> remove(String fingerprint) async {
    await _load();
    if (_cache!.remove(fingerprint) == null) return;
    await _persist();
  }

  @override
  Future<void> clear() async {
    _cache = {};
    await _persist();
  }

  @override
  Future<void> refresh() async {
    _cache = null;
    await _load();
  }

  Future<void> _load() async {
    if (_cache != null) return;
    final String? raw;
    try {
      raw = await _storage.read();
    } on FileSystemException catch (e) {
      AppLogger.error('Paired devices read failed (${e.osError?.errorCode})');
      throw const SyncStorageException();
    }

    if (raw == null || raw.isEmpty) {
      _cache = {};
      return;
    }

    try {
      final file = PairedDevicesFileDto.fromJson(
        syncJsonMapLocal(jsonDecode(raw)),
      );
      _cache = {
        for (final dto in file.devices) dto.fingerprint: dto.toEntity(),
      };
    } catch (e) {
      // Битый список доверия не должен ронять приложение: начинаем с пустого,
      // сопряжения придётся повторить (fail-safe, не fail-open).
      AppLogger.warning('Paired devices file unreadable (${e.runtimeType})');
      _cache = {};
    }
  }

  Future<void> _persist() async {
    final payload = jsonEncode(
      PairedDevicesFileDto(
        version: _formatVersion,
        devices: _cache!.values.map((d) => d.toDto()).toList(),
      ).toJson(),
    );
    try {
      await _storage.write(payload);
    } on FileSystemException catch (e) {
      AppLogger.error('Paired devices write failed (${e.osError?.errorCode})');
      throw const SyncStorageException();
    }
  }
}

/// Локальный хелпер: JSON-карта или FormatException.
Map<String, dynamic> syncJsonMapLocal(Object? value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  throw const FormatException('not a json object');
}
