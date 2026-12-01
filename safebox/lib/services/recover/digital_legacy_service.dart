import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/app/l10n/strings.dart';
import 'package:safebox/app/theme/app_colors.dart';
import 'package:safebox/models/digital_legacy_config.dart';
import 'package:safebox/core/utils/app_files_helper.dart';
import 'package:safebox/core/utils/path_helper.dart';
import 'package:safebox/core/utils/platform_extensions.dart';
import 'package:safebox/core/utils/snackbar_provider.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/services/recover/shamir_secret_sharing.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

final class DigitalLegacyService {
  static const _storage = FlutterSecureStorage();
  static const _configKey = 'sb_digital_legacy_config';

  final ShamirSecretSharing shamir;
  final List<File> _files = [];

  int totalShares;
  int threshold;

  DigitalLegacyService({
    required this.shamir,
    required this.totalShares,
    required this.threshold,
  });

  // ==================== Генерация файлов (QR и txt) ====================

  Future<void> setupFiles(BuildContext context, encrypt.Key key) async {
    _files.clear();

    final secret = key.base64;
    final shares = shamir.split(secret);

    final config = {
      'threshold': shamir.threshold,
      'totalShares': shamir.totalShares,
    };

    final configFile = await AppFilesHelper.initializeFile(
      PathHelper.combineAll(['DigitalLegacy', 'config.json']),
    );

    await configFile.writeAsString(jsonEncode(config));
    _files.add(configFile);

    for (int i = 0; i < shares.length; i++) {
      final filePath = PathHelper.combineAll([
        'DigitalLegacy',
        'txt',
        'emergency_share_${i + 1}.txt',
      ]);
      final file = await AppFilesHelper.initializeFile(filePath);
      await file.writeAsString(shares[i]);
      _files.add(file);

      final qr = QrPainter(
        data: shares[i],
        version: QrVersions.auto,
        errorCorrectionLevel: QrErrorCorrectLevel.H,
      );

      final imgBytes = await qr.toImageData(300.0, format: ImageByteFormat.png);
      if (imgBytes == null) {
        final error = 'QR-image byte data is null';
        AppLogger.error(error);
        throw Exception(error);
      }

      final data = imgBytes.buffer.asUint8List(
        imgBytes.offsetInBytes,
        imgBytes.lengthInBytes,
      );

      final qrPath = PathHelper.combineAll([
        'DigitalLegacy',
        'qr',
        'emergency_share_${i + 1}.png',
      ]);

      final qrFile = await AppFilesHelper.initializeFile(qrPath);
      await qrFile.writeAsBytes(data);
      _files.add(qrFile);
    }

    if (context.mounted) {
      _showDistributionInstructions(context);
    }
  }

  // ==================== Восстановление ====================

  encrypt.Key? recoverFromFiles(List<String> shares) {
    final secret = shamir.combine(shares);
    if (secret != null) {
      return encrypt.Key.fromBase64(secret);
    }
    return null;
  }

  // ==================== Управление конфигурацией ====================

  static Future<void> saveConfig(DigitalLegacyConfig config) async {
    await _storage.write(key: _configKey, value: jsonEncode(config.toJson()));
  }

  static Future<DigitalLegacyConfig?> getConfig() async {
    final jsonStr = await _storage.read(key: _configKey);
    if (jsonStr == null) return null;
    return DigitalLegacyConfig.fromJson(jsonDecode(jsonStr));
  }

  static Future<void> setup({
    required int inactivityDays,
    required int totalShares,
    required int threshold,
  }) async {
    final config = DigitalLegacyConfig(
      isEnabled: true,
      inactivityDays: inactivityDays,
      lastActivity: DateTime.now().toUtc(),
      totalShares: totalShares,
      threshold: threshold,
      createdAt: DateTime.now().toUtc(),
    );

    await saveConfig(config);
  }

  static Future<bool> isEmergencyModeActive() async {
    final config = await getConfig();
    if (config == null || !config.isEnabled) return false;

    final daysInactive = DateTime.now()
        .toUtc()
        .difference(config.lastActivity)
        .inDays;
    return daysInactive >= config.inactivityDays;
  }

  static Future<void> updateLastActivity() async {
    final config = await getConfig();
    if (config == null || !config.isEnabled) return;

    final updatedConfig = DigitalLegacyConfig(
      isEnabled: config.isEnabled,
      inactivityDays: config.inactivityDays,
      lastActivity: DateTime.now().toUtc(),
      totalShares: config.totalShares,
      threshold: config.threshold,
      createdAt: config.createdAt,
    );

    await saveConfig(updatedConfig);
  }

  static Future<void> disableEmergencyAccess() async {
    await _storage.delete(key: _configKey);
  }

  static Future<bool> hasEmergencyAccess() async {
    return await getConfig() != null;
  }

  // ==================== UI методы ====================

  void _showDistributionInstructions(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        final strings = Strings.of(context);

        return AlertDialog(
          title: Text(strings.emergencyAccessSetup),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(strings.qrSharesHints(totalShares)),
                const SizedBox(height: 16.0),
                ...List.generate(
                  totalShares,
                  (i) => Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Text(
                      '${i + 1}️⃣ ${_getDefaultLocation(strings, i)}',
                    ),
                  ),
                ),
                const SizedBox(height: 16.0),
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(12.0),
                    decoration: BoxDecoration(
                      color: context.colors.errorContainer,
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    child: Text(
                      '${strings.qrSharesExplanationFirst(threshold, totalShares)}\n'
                      '${strings.qrSharesExplanationSecond}',
                      style: TextStyle(
                        color: context.colors.textOnErrorContainer,
                        fontSize: 12.0,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            if (PlatformExtensions.isMobile) ...[
              TextButton.icon(
                onPressed: () => _shareQRsDigitally(strings),
                icon: const Icon(Icons.share),
                label: Text(strings.shareQRs),
              ),
            ] else ...[
              TextButton.icon(
                onPressed: () => _openQrDir(context),
                icon: const Icon(Icons.folder_open),
                label: Text(strings.openFolder),
              ),
            ],
            TextButton(
              onPressed: Navigator.of(context).pop,
              style: TextButton.styleFrom(
                foregroundColor: context.colors.textDisabled,
              ),
              child: Text(strings.alreadyShared),
            ),
          ],
        );
      },
    );
  }

  String _getDefaultLocation(AppLocalizations strings, int index) {
    final locations = strings.shareSuggestions.split(', ');

    if (index < locations.length) {
      return locations[index];
    }
    return strings.storeInSecureLocation((index + 1));
  }

  Future<void> _openQrDir(BuildContext context) async {
    if (_files.isEmpty) return;

    final uri = Uri.directory(
      _files.first.parent.absolute.path,
      windows: Platform.isWindows,
    );

    try {
      await launchUrl(uri);
    } on PlatformException catch (e) {
      if (context.mounted) {
        SnackBarProvider.showError(context, e);
      }
    }
  }

  Future<void> _shareQRsDigitally(AppLocalizations strings) async {
    final files = List<XFile>.generate(
      _files.length,
      (i) => XFile(_files[i].absolute.path),
      growable: false,
    );

    final params = ShareParams(
      title: strings.emergencySharesTitle,
      text: strings.emergencySharesDescription(
        shamir.totalShares,
        shamir.threshold,
      ),
      files: files,
    );

    await SharePlus.instance.share(params);
  }

  List<File> get files => _files;
}
