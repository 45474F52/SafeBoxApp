import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/core/utils/mime_type_converter.dart';
import 'package:safebox/core/utils/platform_extensions.dart';
import 'package:safebox/data/mappers/app_settings_dto.dart';
import 'package:safebox/domain/entities/app_settings.dart';
import 'package:safebox/domain/export_import/settings_backup.dart';
import 'package:safebox/domain/repositories/settings_repository.dart';

/// Формат файла: {format, version, exportedAt, settings: AppSettingsDto}.
/// Plain JSON: секретов в настройках нет, файл читается без ключа сессии.
/// Устройство-специфичные поля не переносим (см. _sanitize).
final class SettingsBackupServiceImpl implements SettingsBackupService {
  SettingsBackupServiceImpl({required SettingsRepository settings})
    : _settings = settings;

  static const _format = 'safebox-settings-backup';
  static const _version = 1;
  static const _fileName = 'safebox_settings.json';

  final SettingsRepository _settings;

  @override
  Future<SettingsBackupExportResult> exportToFile({String? dialogTitle}) async {
    try {
      final sanitized = _sanitize(await _settings.get());
      final payload = utf8.encode(
        jsonEncode({
          'format': _format,
          'version': _version,
          'exportedAt': DateTime.now().toUtc().toIso8601String(),
          'settings': AppSettingsMapper.fromEntity(sanitized).toJson(),
        }),
      );

      final uri = await FilePickerPlatform.instance.saveFile(
        fileName: _fileName,
        bytes: payload,
        mimeType: MimeTypeConverter.fromExtensionOrDefault('json'),
        dialogTitle: dialogTitle,
      );

      if (uri == null) return SettingsBackupExportResult.cancelled;

      if (PlatformExtensions.isDesktop) {
        await File(
          uri.toFilePath(windows: Platform.isWindows),
        ).writeAsBytes(payload, flush: true);
      }
      return SettingsBackupExportResult.saved;
    } catch (e) {
      AppLogger.error('Settings export failed (${e.runtimeType})');
      return SettingsBackupExportResult.failed;
    }
  }

  @override
  Future<SettingsBackupImportResult?> importFromFile({
    String? dialogTitle,
  }) async {
    final String payload;
    try {
      final picked = await FilePickerPlatform.instance.pickFiles(
        dialogTitle: dialogTitle,
        type: FileType.custom,
        allowedExtensions: const ['json'],
      );
      if (picked.isEmpty) return null;
      final bytes = await picked.single.readAsBytes();
      if (bytes.isEmpty) return SettingsBackupImportResult.ioError;
      payload = utf8.decode(bytes);
    } catch (e) {
      AppLogger.error('Settings import pick failed (${e.runtimeType})');
      return SettingsBackupImportResult.ioError;
    }
    return _restore(payload);
  }

  Future<SettingsBackupImportResult> _restore(String payload) async {
    final AppSettings restored;
    final int version;
    try {
      final decoded = jsonDecode(payload);
      if (decoded is! Map<String, dynamic>) {
        return SettingsBackupImportResult.invalidFormat;
      }
      if (decoded['format'] != _format) {
        return SettingsBackupImportResult.invalidFormat;
      }
      final rawVersion = decoded['version'];
      if (rawVersion is! int || rawVersion < 1) {
        return SettingsBackupImportResult.invalidFormat;
      }
      if (rawVersion > _version) {
        return SettingsBackupImportResult.unsupportedVersion;
      }
      final raw = decoded['settings'];
      if (raw is! Map<String, dynamic>) {
        return SettingsBackupImportResult.invalidFormat;
      }
      version = rawVersion;
      restored = _sanitize(
        AppSettingsMapper.toEntity(AppSettingsDto.fromJson(raw)),
      );
    } catch (e) {
      // Битый/несовместимый файл — статус, не краш. Содержимое не логируем.
      AppLogger.error('Settings backup parse failed (${e.runtimeType})');
      return SettingsBackupImportResult.invalidFormat;
    }

    try {
      await _settings.save(restored);
    } catch (e) {
      AppLogger.error('Settings restore save failed (${e.runtimeType})');
      return SettingsBackupImportResult.ioError;
    }
    return version < _version
        ? SettingsBackupImportResult.restoredOlderVersion
        : SettingsBackupImportResult.restored;
  }

  /// Устройство-специфичное не переносим:
  /// biometrics — привязка к secure storage конкретного устройства;
  /// sync-курсоры — состояние конкретного пира;
  /// reminderShownAt — локальное UX-состояние (напоминание перевзводится).
  AppSettings _sanitize(AppSettings s) => s.copyWith(
    biometricsEnabled: false,
    lastSyncedRevision: 0,
    peerSyncCursors: const {},
    masterPasswordReminderShownAt: null,
  );
}
