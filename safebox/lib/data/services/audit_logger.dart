import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:safebox/core/error/storage_exception.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/data/mappers/audit_event_dto.dart';
import 'package:safebox/data/mappers/audit_event_mapper.dart';
import 'package:safebox/domain/entities/audit_event.dart';
import 'package:safebox/domain/repositories/audit_log_repository.dart';

final class AuditLoggerImpl implements AuditLogRepository {
  AuditLoggerImpl({required Directory appSupportDir})
    : _appSupportDir = appSupportDir;

  static const String _fileName = 'security_audit.log';
  static const String _archiveFileName = 'security_audit.1.log';
  static const int _maxBytes = 1024 * 1024;
  static const int _maxDetailsLength = 256;

  final Directory _appSupportDir;

  Future<void> _tail = Future<void>.value();

  File get _currentFile {
    return File('${_appSupportDir.path}${Platform.pathSeparator}$_fileName');
  }

  File get _archiveFile {
    return File(
      '${_appSupportDir.path}${Platform.pathSeparator}$_archiveFileName',
    );
  }

  Future<T> _synchronized<T>(Future<T> Function() action) {
    final result = _tail.then((_) => action());
    _tail = result.then((_) {}, onError: (_) {});
    return result;
  }

  @override
  Future<void> log(AuditEventType type, {String? details}) {
    return _synchronized(() async {
      try {
        await _appSupportDir.create(recursive: true);
        await _rotateIfNeeded();

        final event = AuditEvent(
          timestamp: DateTime.now().toUtc(),
          type: type,
          details: _sanitizeDetails(details),
        );

        final dto = AuditEventMapper.toDto(event);
        final line = jsonEncode(dto.toJson());

        await _currentFile.writeAsString(
          '$line\n',
          mode: FileMode.append,
          flush: true,
        );
      } catch (e) {
        AppLogger.error('Audit log write failed (${e.runtimeType})');
      }
    });
  }

  @override
  Future<List<AuditEvent>> getEvents({int limit = 100, int offset = 0}) {
    if (limit <= 0) return Future.value(const <AuditEvent>[]);
    if (offset < 0) offset = 0;

    return _synchronized(() async {
      try {
        final lines = <String>[];

        for (final file in [_archiveFile, _currentFile]) {
          if (!await file.exists()) continue;

          final content = await file.readAsString();
          for (final line in const LineSplitter().convert(content)) {
            if (line.trim().isEmpty) continue;
            lines.add(line);
          }
        }

        final result = <AuditEvent>[];
        int validSeen = 0;

        for (final line in lines.reversed) {
          AuditEvent? event;

          try {
            final decoded = jsonDecode(line);
            if (decoded is Map<String, dynamic>) {
              event = AuditEventMapper.toEntity(
                AuditEventDto.fromJson(decoded),
              );
            }
          } catch (_) {
            event = null;
          }

          if (event == null) continue;

          if (validSeen < offset) {
            validSeen++;
            continue;
          }

          if (result.length >= limit) break;

          result.add(event);
          validSeen++;
        }

        return result;
      } catch (_) {
        throw const StorageException('audit log read failed');
      }
    });
  }

  @override
  Future<void> clear() {
    return _synchronized(() async {
      try {
        for (final file in [_currentFile, _archiveFile]) {
          if (await file.exists()) {
            await file.delete();
          }
        }
      } catch (_) {
        throw const StorageException('audit log clear failed');
      }
    });
  }

  Future<void> _rotateIfNeeded() async {
    final current = _currentFile;

    if (!await current.exists()) return;

    final stat = await current.stat();
    if (stat.size < _maxBytes) return;

    final archive = _archiveFile;

    if (await archive.exists()) {
      await archive.delete();
    }

    await current.rename(archive.path);
  }

  String? _sanitizeDetails(String? details) {
    if (details == null) return null;

    final cleaned = details.replaceAll('\r', ' ').replaceAll('\n', ' ').trim();

    if (cleaned.isEmpty) return null;

    if (cleaned.length <= _maxDetailsLength) return cleaned;

    return cleaned.substring(0, _maxDetailsLength);
  }
}
