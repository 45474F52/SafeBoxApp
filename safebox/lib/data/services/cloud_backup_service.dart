import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:intl/intl.dart';
import 'package:safebox/core/error/vault_exception.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/data/mappers/app_settings_dto.dart';
import 'package:safebox/domain/entities/audit_event.dart';
import 'package:safebox/domain/repositories/audit_log_repository.dart';
import 'package:safebox/domain/repositories/cards_repository.dart';
import 'package:safebox/domain/repositories/history_repository.dart';
import 'package:safebox/domain/repositories/identities_repository.dart';
import 'package:safebox/domain/repositories/notes_repository.dart';
import 'package:safebox/domain/repositories/otp_repository.dart';
import 'package:safebox/domain/repositories/passwords_repository.dart';
import 'package:safebox/domain/repositories/settings_repository.dart';
import 'package:safebox/domain/export_import/full_vault_backup_writer.dart';
import 'package:safebox/domain/export_import/full_vault_backup_reader.dart';

final class CloudBackupService {
  CloudBackupService({
    required PasswordsRepository passwords,
    required CardsRepository cards,
    required NotesRepository notes,
    required IdentitiesRepository identities,
    required OtpRepository otp,
    required HistoryRepository history,
    required SettingsRepository settings,
    required AuditLogRepository audit,
    required FullVaultBackupWriter writer,
    required FullVaultBackupReader reader,
  }) : _passwords = passwords,
       _cards = cards,
       _notes = notes,
       _identities = identities,
       _otp = otp,
       _history = history,
       _settings = settings,
       _audit = audit,
       _writer = writer,
       _reader = reader;

  final PasswordsRepository _passwords;
  final CardsRepository _cards;
  final NotesRepository _notes;
  final IdentitiesRepository _identities;
  final OtpRepository _otp;
  final HistoryRepository _history;
  final SettingsRepository _settings;
  final AuditLogRepository _audit;
  final FullVaultBackupWriter _writer;
  final FullVaultBackupReader _reader;

  Future<void> ensureFolderExists(String folderPath) async {
    final dir = Directory(folderPath);
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
  }

  Future<String> runBackup({required String password}) async {
    final settings = await _settings.get();
    final folderPath = settings.cloudBackupFolderPath;
    if (folderPath == null || folderPath.isEmpty) {
      throw VaultException('cloud backup folder not set');
    }

    await ensureFolderExists(folderPath);

    final payload = {
      'settings': jsonEncode(AppSettingsMapper.fromEntity(settings).toJson()),
      'passwords': await _passwords.exportRawJson(),
      'cards': await _cards.exportRawJson(),
      'notes': await _notes.exportRawJson(),
      'identities': await _identities.exportRawJson(),
      'otp': await _otp.exportRawJson(),
      'history': await _history.exportRawJson(),
    };

    final plaintext = Uint8List.fromList(utf8.encode(jsonEncode(payload)));
    final ciphertext = await _writer.encrypt(
      plaintext: plaintext,
      password: password,
    );

    final timestamp = DateFormat(
      'yyyyMMdd_HHmmss',
    ).format(DateTime.now().toLocal());
    final fileName = 'safebox_backup_$timestamp.sbx';
    final filePath = '$folderPath${Platform.pathSeparator}$fileName';

    await File(filePath).writeAsBytes(ciphertext, flush: true);
    await _rotateBackups(folderPath, settings.cloudBackupRetentionCount);

    final now = DateTime.now().toUtc();
    await _settings.save(settings.copyWith(lastCloudBackupAt: now));

    await _audit.log(
      AuditEventType.cloudBackupCreated,
      details: 'file: $fileName',
    );

    return filePath;
  }

  Future<void> restoreFromBackup({
    required String filePath,
    required String password,
  }) async {
    final file = File(filePath);
    if (!await file.exists()) {
      throw VaultException('backup file not found');
    }

    final ciphertext = await file.readAsBytes();
    Uint8List plaintext;
    try {
      plaintext = await _reader.decrypt(
        ciphertext: ciphertext,
        password: password,
      );
    } catch (e) {
      throw VaultException('invalid password or corrupted backup');
    }

    Map<String, dynamic> payload;
    try {
      payload = jsonDecode(utf8.decode(plaintext)) as Map<String, dynamic>;
    } catch (_) {
      throw VaultException('invalid backup format');
    }

    await _passwords.clear();
    await _cards.clear();
    await _notes.clear();
    await _identities.clear();
    await _otp.clear();
    await _history.clear();

    if (payload['settings'] != null) {
      final dto = AppSettingsDto.fromJson(
        jsonDecode(payload['settings'] as String) as Map<String, dynamic>,
      );
      final restored = AppSettingsMapper.toEntity(dto);
      final current = await _settings.get();
      await _settings.save(
        restored.copyWith(
          cloudBackupFolderPath: current.cloudBackupFolderPath,
          lastCloudBackupAt: current.lastCloudBackupAt,
          cloudBackupRetentionCount: current.cloudBackupRetentionCount,
        ),
      );
    }

    if (payload['passwords'] != null) {
      await _passwords.importRawJson(payload['passwords'] as String);
    }
    if (payload['cards'] != null) {
      await _cards.importRawJson(payload['cards'] as String);
    }
    if (payload['notes'] != null) {
      await _notes.importRawJson(payload['notes'] as String);
    }
    if (payload['identities'] != null) {
      await _identities.importRawJson(payload['identities'] as String);
    }
    if (payload['otp'] != null) {
      await _otp.importRawJson(payload['otp'] as String);
    }
    if (payload['history'] != null) {
      await _history.importRawJson(payload['history'] as String);
    }

    await _audit.log(
      AuditEventType.cloudBackupRestored,
      details: 'file: ${file.path.split(Platform.pathSeparator).last}',
    );
  }

  Future<void> _rotateBackups(String folderPath, int keepCount) async {
    final dir = Directory(folderPath);
    final files = await dir.list().toList();
    final backups =
        files.whereType<File>().where((f) => f.path.endsWith('.sbx')).toList()
          ..sort((a, b) => b.path.compareTo(a.path));

    if (backups.length > keepCount) {
      for (final file in backups.sublist(keepCount)) {
        try {
          await file.delete();
        } catch (e) {
          AppLogger.error('Failed to delete old backup: ${file.path}');
        }
      }
    }
  }
}
