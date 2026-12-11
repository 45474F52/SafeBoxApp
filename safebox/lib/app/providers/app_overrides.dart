import 'package:flutter_riverpod/misc.dart';
import 'package:safebox/app/providers/audit_override.dart';
import 'package:safebox/app/providers/crypto_overrides.dart';
import 'package:safebox/app/providers/data_providers.dart';
import 'package:safebox/app/providers/export_archive_providers.dart';
import 'package:safebox/app/providers/export_import_overrides.dart';
import 'package:safebox/app/providers/hibp_providers.dart';
import 'package:safebox/app/providers/integrity_providers.dart';
import 'package:safebox/app/providers/qr_image_decoder_port_override.dart';
import 'package:safebox/app/providers/repositories_overrides.dart';
import 'package:safebox/app/providers/reset_providers.dart';
import 'package:safebox/app/providers/scanner_bindings.dart';
import 'package:safebox/app/providers/screenshot_protection_override.dart';
import 'package:safebox/app/providers/settings_backup_override.dart';
import 'package:safebox/app/providers/share_override.dart';
import 'package:safebox/app/providers/sync_providers.dart';

final List<Override> appOverrides = [
  ...cryptoOverrides,
  ...repositoriesOverrides,
  ...dataProviderOverrides,
  ...syncOverrides,
  ...integrityOverrides,
  ...exportArchiveOverrides,
  ...resetOverrides,
  ...exportImportOverrides,
  ...hibpOverrides,
  ...scannerOverrides,
  shareOverride,
  screenshotProtectionOverride,
  qrImageDecoderPortOverride,
  auditLoggerOverride,
  settingsBackupOverride,
];
