import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:safebox/core/logging/app_logger.dart';

const String _assetPath = 'assets/files/third_party_licenses.json';

bool _loaded = false;

/// Регистрирует лицензии пакетов (файл генерируется
/// scripts/generate_licenses.dart) в LicenseRegistry перед showLicensePage.
/// Идемпотентно; при ошибке повторит попытку при следующем открытии.
Future<void> ensureThirdPartyLicensesLoaded() async {
  if (_loaded) return;
  try {
    final raw = await rootBundle.loadString(_assetPath);
    final entries = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
    LicenseRegistry.addLicense(() async* {
      for (final entry in entries) {
        yield LicenseEntryWithLineBreaks([
          entry['package'] as String,
        ], entry['license'] as String);
      }
    });
    _loaded = true;
  } catch (e) {
    AppLogger.error('Third-party licenses load failed (${e.runtimeType})');
  }
}
