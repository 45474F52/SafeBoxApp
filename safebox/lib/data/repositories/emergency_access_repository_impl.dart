import 'dart:convert';
import 'dart:io';

import 'package:safebox/core/error/storage_exception.dart';
import 'package:safebox/domain/entities/audit_event.dart';
import 'package:safebox/domain/entities/emergency_access_config.dart';
import 'package:safebox/domain/repositories/audit_log_repository.dart';
import 'package:safebox/domain/repositories/emergency_access_repository.dart';

final class EmergencyAccessRepositoryImpl implements EmergencyAccessRepository {
  final String _configPath;
  final AuditLogRepository _audit;
  final DateTime Function() _now;

  EmergencyAccessRepositoryImpl({
    required String configPath,
    required AuditLogRepository audit,
    DateTime Function()? now,
  }) : _configPath = configPath,
       _audit = audit,
       _now = now ?? DateTime.now;

  /// Авто-check-in не чаще раза в час — не пишем файл на каждое действие.
  static const _checkInMinInterval = Duration(hours: 1);

  @override
  Future<EmergencyAccessConfig?> getConfig() async {
    final file = File(_configPath);
    if (!await file.exists()) return null;
    try {
      final raw = await file.readAsString();
      final json = jsonDecode(raw) as Map<String, dynamic>;
      final rawCheckIn = json['lastCheckInAt'] as String?;
      return EmergencyAccessConfig(
        inactivityDays: json['inactivityDays'] as int? ?? 30,
        totalShares: json['totalShares'] as int? ?? 5,
        threshold: json['threshold'] as int? ?? 3,
        lastActivity: DateTime.parse(
          json['lastActivity'] as String? ??
              DateTime.now().toUtc().toIso8601String(),
        ).toUtc(),
        isEnabled: json['isEnabled'] as bool? ?? false,
        needsReenrollment: json['needsReenrollment'] as bool? ?? false,
        checkInEnabled: json['checkInEnabled'] as bool? ?? false,
        lastCheckInAt: rawCheckIn == null
            ? null
            : DateTime.parse(rawCheckIn).toUtc(),
      );
    } on FileSystemException catch (_) {
      throw StorageException('emergency_access_config_io');
    } catch (_) {
      throw StorageException('emergency_access_config_corrupt');
    }
  }

  @override
  Future<void> saveConfig(EmergencyAccessConfig config) async {
    if (config.inactivityDays < 7 || config.inactivityDays > 90) {
      throw StorageException('emergency_access_invalid_config');
    }
    await _writeConfig(config);
    await _audit.log(AuditEventType.emergencyAccessActivated);
  }

  @override
  Future<void> checkIn({bool force = false}) async {
    final config = await getConfig();
    if (config == null || !config.isEnabled || !config.checkInEnabled) return;
    final now = _now().toUtc();
    final last = config.lastCheckInAt;
    if (!force && last != null && now.difference(last) < _checkInMinInterval) {
      return;
    }
    // Без audit: частое событие, замусорит security-лог.
    await _writeConfig(config.copyWith(lastCheckInAt: now, lastActivity: now));
  }

  @override
  Future<void> updateLastActivity() async {
    final config = await getConfig();
    if (config == null || !config.isEnabled) {
      return;
    }
    await saveConfig(config.copyWith(lastActivity: _now().toUtc()));
  }

  @override
  Future<bool> isEmergencyModeActive() async {
    final config = await getConfig();
    if (config == null || !config.isEnabled) {
      return false;
    }
    final daysInactive = _now().toUtc().difference(config.lastActivity).inDays;
    return daysInactive >= config.inactivityDays;
  }

  @override
  Future<void> disable() async {
    final config = await getConfig();
    if (config == null) return;
    await saveConfig(
      config.copyWith(isEnabled: false, needsReenrollment: false),
    );
  }

  @override
  Future<void> markNeedsReenrollment() async {
    final config = await getConfig();
    if (config == null) return;
    await saveConfig(config.copyWith(needsReenrollment: true));
  }

  @override
  Future<void> clearNeedsReenrollment() async {
    final config = await getConfig();
    if (config == null) return;
    await saveConfig(config.copyWith(needsReenrollment: false));
  }

  /// Atomic write (tmp → bak → rename) без audit-записи.
  Future<void> _writeConfig(EmergencyAccessConfig config) async {
    final file = File(_configPath);
    final tmp = File('$_configPath.tmp');
    final bak = File('$_configPath.bak');
    await file.parent.create(recursive: true);
    final payload = jsonEncode({
      'inactivityDays': config.inactivityDays,
      'totalShares': config.totalShares,
      'threshold': config.threshold,
      'lastActivity': config.lastActivity.toUtc().toIso8601String(),
      'isEnabled': config.isEnabled,
      'needsReenrollment': config.needsReenrollment,
      'checkInEnabled': config.checkInEnabled,
      'lastCheckInAt': config.lastCheckInAt?.toUtc().toIso8601String(),
    });
    var backedUp = false;
    try {
      await tmp.writeAsString(payload, flush: true);
      if (await file.exists()) {
        if (await bak.exists()) {
          await bak.delete();
        }
        await file.rename(bak.path);
        backedUp = true;
      }
      await tmp.rename(file.path);
      if (backedUp && await bak.exists()) {
        await bak.delete();
      }
    } catch (_) {
      if (backedUp && !await file.exists() && await bak.exists()) {
        await bak.rename(file.path);
      }
      if (await tmp.exists()) {
        await tmp.delete();
      }
      throw StorageException('emergency_access_config_io');
    }
  }
}
