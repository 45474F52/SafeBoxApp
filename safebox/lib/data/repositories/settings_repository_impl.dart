import 'dart:async';
import 'dart:convert';

import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/data/mappers/app_settings_dto.dart';
import 'package:safebox/data/storage/plain_json_storage.dart';
import 'package:safebox/domain/entities/app_settings.dart';
import 'package:safebox/domain/entities/hotkey_action.dart';
import 'package:safebox/domain/entities/hotkey_config.dart';
import 'package:safebox/domain/entities/hotkeys_defaults.dart';
import 'package:safebox/domain/entities/nav_section.dart';
import 'package:safebox/domain/repositories/settings_repository.dart';

/// Настройки UI не шифруются: файл — plain JSON AppSettingsDto.
/// Читаются до unlock (тема/язык/флаг биометрии нужны на LoginScreen).
final class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl({required PlainJsonStorage storage})
    : _storage = storage;

  final PlainJsonStorage _storage;

  AppSettings? _cache;
  Future<void> _queue = Future<void>.value();

  Future<void> warmUp() => _serialized(() async {
    _cache ??= await _load();
  });

  @override
  Future<AppSettings> get() async {
    final cached = _cache;
    if (cached != null) return cached;
    await warmUp();
    return _cache!;
  }

  @override
  Future<void> save(AppSettings settings) => _serialized(() async {
    final normalized = settings.copyWith(
      bottomNavSections: NavSection.normalizeBottomBar(
        settings.bottomNavSections,
      ),
    );
    _validateHotkeys(normalized.hotkeys);
    await _storage.write(
      jsonEncode(AppSettingsMapper.fromEntity(normalized).toJson()),
    );
    _cache = normalized;
  });

  @override
  Future<void> reset() => save(const AppSettings());

  @override
  Future<void> resetHotkeysToDefaults() => _serialized(() async {
    final current = _cache ?? await _load();
    final next = current.copyWith(hotkeys: HotkeysDefaults.configs);
    await _storage.write(
      jsonEncode(AppSettingsMapper.fromEntity(next).toJson()),
    );
    _cache = next;
  });

  /// Дубликаты сочетаний недопустимы (контроллер проверяет заранее,
  /// это защита инварианта на границе хранилища).
  static void _validateHotkeys(Map<HotkeyAction, HotKeyConfig> hotkeys) {
    final seen = <String>{};
    for (final config in hotkeys.values) {
      if (!seen.add(config.signature)) {
        throw ArgumentError('Duplicate hotkey combination');
      }
    }
  }

  Future<AppSettings> _load() async {
    final raw = await _storage.read();
    if (raw == null) return const AppSettings();
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return const AppSettings();
      final settings = AppSettingsMapper.toEntity(
        AppSettingsDto.fromJson(decoded),
      );
      // Порядок/состав навигации нормализуем и при чтении:
      // битый файл не должен ронять нижнюю панель.
      return settings.copyWith(
        bottomNavSections: NavSection.normalizeBottomBar(
          settings.bottomNavSections,
        ),
      );
    } catch (e) {
      // Битые настройки не критичны — откат к дефолтам, содержимое не логируем.
      AppLogger.error('Settings file corrupt (${e.runtimeType})');
      return const AppSettings();
    }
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
