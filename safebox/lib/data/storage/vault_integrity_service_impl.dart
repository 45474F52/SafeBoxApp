import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hashlib/hashlib.dart';
import 'package:safebox/core/crypto/crypto_purpose.dart';
import 'package:safebox/core/crypto/vault_cipher.dart';
import 'package:safebox/core/crypto/vault_key.dart';
import 'package:safebox/core/crypto/vault_metadata.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/data/mappers/brute_force_state_mapper.dart';
import 'package:safebox/data/storage/encrypted_file_storage.dart';
import 'package:safebox/data/storage/vault_files.dart';
import 'package:safebox/domain/vault/integrity_report.dart';
import 'package:safebox/domain/vault/vault_integrity_service.dart';

typedef _PurposeSpec = ({String file, String purpose, bool inUse});

/// Только чтение. BruteForceProtector НЕ инстансим: его _tamperFallback
/// пишет lockout на 2 часа. Подпись security_state проверяем вручную.
final class VaultIntegrityServiceImpl implements VaultIntegrityService {
  VaultIntegrityServiceImpl({
    required Directory directory,
    required VaultCipher cipher,
    required VaultKeyGetter keyGetter,
    required FlutterSecureStorage secureStorage,
  }) : _directory = directory,
       _cipher = cipher,
       _keyGetter = keyGetter,
       _secureStorage = secureStorage;

  static const String _metaFileName = 'vault_meta.json';
  static const String _securityFileName = 'security_state.json';
  static const String _macKeyStorageKey = 'safebox.security_state.mac_key';
  static const int _macKeyLength = 32;

  static const List<_PurposeSpec> _specs = [
    (
      file: VaultFiles.passwords,
      purpose: CryptoPurpose.vaultPasswords,
      inUse: true,
    ),
    (file: VaultFiles.cards, purpose: CryptoPurpose.vaultCards, inUse: true),
    (file: VaultFiles.notes, purpose: CryptoPurpose.vaultNotes, inUse: true),
    (
      file: VaultFiles.identities,
      purpose: CryptoPurpose.vaultIdentities,
      inUse: true,
    ),
    (file: VaultFiles.otp, purpose: CryptoPurpose.vaultOtp, inUse: true),
    (
      file: VaultFiles.history,
      purpose: CryptoPurpose.vaultHistory,
      inUse: true,
    ),
  ];

  final Directory _directory;
  final VaultCipher _cipher;
  final VaultKeyGetter _keyGetter;
  final FlutterSecureStorage _secureStorage;

  @override
  Future<IntegrityReport> run() async {
    final now = DateTime.now().toUtc();
    if (_keyGetter() == null) {
      return IntegrityReport(
        items: const [
          IntegrityItem(
            name: 'vault',
            status: IntegrityStatus.failed,
            messageKey: 'integrityReasonLocked',
          ),
        ],
        checkedAt: now,
      );
    }

    final items = <IntegrityItem>[];
    for (final spec in _specs) {
      items.add(await _checkEncrypted(spec));
    }
    items.add(await _checkMeta());
    items.add(await _checkSecurityState());
    items.addAll(await _checkOrphans());

    return IntegrityReport(items: items, checkedAt: DateTime.now().toUtc());
  }

  File _file(String name) =>
      File('${_directory.path}${Platform.pathSeparator}$name');

  Future<IntegrityItem> _checkEncrypted(_PurposeSpec spec) async {
    final key = _keyGetter();
    if (key == null) {
      return IntegrityItem(
        name: spec.file,
        status: IntegrityStatus.failed,
        messageKey: 'integrityReasonLocked',
      );
    }

    // readRaw() вместо read(): read() при битом current перезаписывает
    // его из .bak — диагностика не должна менять диск.
    final storage = EncryptedFileStorage(
      purpose: spec.purpose,
      fileName: spec.file,
      directory: _directory,
      cipher: _cipher,
      keyGetter: _keyGetter,
    );

    try {
      final raw = await storage.readRaw();
      if (raw == null) {
        return IntegrityItem(
          name: spec.file,
          status: IntegrityStatus.skipped,
          messageKey: spec.inUse
              ? 'integrityReasonMissing'
              : 'integrityReasonUnused',
        );
      }
      if (raw.trim().isEmpty) {
        return IntegrityItem(
          name: spec.file,
          status: IntegrityStatus.ok,
          messageKey: 'integrityReasonEmpty',
        );
      }

      final plaintext = await _decryptOrNull(raw, key, spec.purpose);
      if (plaintext != null) {
        return IntegrityItem(
          name: spec.file,
          status: _isJson(plaintext)
              ? IntegrityStatus.ok
              : IntegrityStatus.failed,
          messageKey: _isJson(plaintext)
              ? 'integrityStatusOk'
              : 'integrityReasonJsonInvalid',
        );
      }

      final backup = _file('${spec.file}.bak');
      if (await backup.exists()) {
        final backupRaw = await backup.readAsString();
        final restored = await _decryptOrNull(backupRaw, key, spec.purpose);
        if (restored != null && _isJson(restored)) {
          return IntegrityItem(
            name: spec.file,
            status: IntegrityStatus.warning,
            messageKey: 'integrityReasonBackupUsed',
          );
        }
      }

      return IntegrityItem(
        name: spec.file,
        status: IntegrityStatus.failed,
        messageKey: 'integrityReasonDecryptFailed',
      );
    } catch (e) {
      AppLogger.error('Integrity read failed (${e.runtimeType})');
      return IntegrityItem(
        name: spec.file,
        status: IntegrityStatus.failed,
        messageKey: 'integrityReasonReadFailed',
      );
    }
  }

  Future<String?> _decryptOrNull(
    String raw,
    VaultKey key,
    String purpose,
  ) async {
    try {
      return await _cipher.decrypt(raw, key: key, purpose: purpose);
    } catch (_) {
      return null;
    }
  }

  bool _isJson(String raw) {
    try {
      final decoded = jsonDecode(raw);
      return decoded is List || decoded is Map<String, dynamic>;
    } catch (_) {
      return false;
    }
  }

  Future<IntegrityItem> _checkMeta() async {
    final file = _file(_metaFileName);
    try {
      if (!await file.exists()) {
        return const IntegrityItem(
          name: _metaFileName,
          status: IntegrityStatus.failed,
          messageKey: 'integrityReasonMissing',
        );
      }
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! Map<String, dynamic>) {
        return const IntegrityItem(
          name: _metaFileName,
          status: IntegrityStatus.failed,
          messageKey: 'integrityReasonMetaInvalid',
        );
      }
      final meta = VaultMetadata.fromJson(decoded);
      final valid =
          meta.version > 0 &&
          meta.iterations > 0 &&
          meta.kdf.isNotEmpty &&
          meta.salt.isNotEmpty &&
          meta.verifier.isNotEmpty &&
          meta.encryptedVaultKey.isNotEmpty &&
          meta.encryptedMnemonic.isNotEmpty;
      return IntegrityItem(
        name: _metaFileName,
        status: valid ? IntegrityStatus.ok : IntegrityStatus.failed,
        messageKey: valid ? 'integrityStatusOk' : 'integrityReasonMetaInvalid',
      );
    } catch (e) {
      AppLogger.error('Integrity meta check failed (${e.runtimeType})');
      return const IntegrityItem(
        name: _metaFileName,
        status: IntegrityStatus.failed,
        messageKey: 'integrityReasonMetaInvalid',
      );
    }
  }

  Future<IntegrityItem> _checkSecurityState() async {
    final file = _file(_securityFileName);
    final Uint8List? macKey;
    try {
      final rawKey = await _secureStorage.read(key: _macKeyStorageKey);
      macKey = rawKey == null ? null : base64Decode(rawKey);
    } catch (e) {
      AppLogger.error('Integrity keystore read failed (${e.runtimeType})');
      return const IntegrityItem(
        name: _securityFileName,
        status: IntegrityStatus.failed,
        messageKey: 'integrityReasonKeystoreUnavailable',
      );
    }

    final keyValid = macKey != null && macKey.length == _macKeyLength;

    try {
      if (!await file.exists()) {
        return IntegrityItem(
          name: _securityFileName,
          status: keyValid ? IntegrityStatus.failed : IntegrityStatus.skipped,
          messageKey: keyValid
              ? 'integrityReasonTampered'
              : 'integrityReasonNotInitialized',
        );
      }
      if (!keyValid) {
        return const IntegrityItem(
          name: _securityFileName,
          status: IntegrityStatus.failed,
          messageKey: 'integrityReasonMacInvalid',
        );
      }

      final envelope = jsonDecode(await file.readAsString());
      if (envelope is! Map<String, dynamic>) {
        return const IntegrityItem(
          name: _securityFileName,
          status: IntegrityStatus.failed,
          messageKey: 'integrityReasonJsonInvalid',
        );
      }
      final data = envelope['data'];
      final mac = envelope['mac'];
      if (data is! String || mac is! String) {
        return const IntegrityItem(
          name: _securityFileName,
          status: IntegrityStatus.failed,
          messageKey: 'integrityReasonJsonInvalid',
        );
      }

      final expected = HMAC(sha256).sign(macKey, utf8.encode(data)).bytes;
      if (!_constantTimeEqual(expected, base64Decode(mac))) {
        return const IntegrityItem(
          name: _securityFileName,
          status: IntegrityStatus.failed,
          messageKey: 'integrityReasonMacInvalid',
        );
      }

      final payload = jsonDecode(data);
      if (payload is! Map<String, dynamic>) {
        return const IntegrityItem(
          name: _securityFileName,
          status: IntegrityStatus.failed,
          messageKey: 'integrityReasonJsonInvalid',
        );
      }
      bruteForceStateFromDto(BruteForceStateDto.fromJson(payload));

      return const IntegrityItem(
        name: _securityFileName,
        status: IntegrityStatus.ok,
        messageKey: 'integrityStatusOk',
      );
    } catch (e) {
      AppLogger.error('Integrity security check failed (${e.runtimeType})');
      return const IntegrityItem(
        name: _securityFileName,
        status: IntegrityStatus.failed,
        messageKey: 'integrityReasonJsonInvalid',
      );
    }
  }

  Future<List<IntegrityItem>> _checkOrphans() async {
    final items = <IntegrityItem>[];
    try {
      if (!await _directory.exists()) return items;
      await for (final entity in _directory.list()) {
        if (entity is! File) continue;
        final name = entity.uri.pathSegments.last;
        // .bak — штатный продукт атомарной записи (tmp → bak → rename),
        // его создаёт каждое сохранение настроек и sync-состояния.
        // Осиротевшие — только .tmp и .new.
        if (name.endsWith('.tmp') || name.endsWith('.new')) {
          items.add(
            IntegrityItem(
              name: name,
              status: IntegrityStatus.failed,
              messageKey: 'integrityReasonOrphanTemp',
            ),
          );
        }
      }
    } catch (e) {
      AppLogger.error('Integrity orphan scan failed (${e.runtimeType})');
      items.add(
        const IntegrityItem(
          name: '*.tmp / *.new',
          status: IntegrityStatus.failed,
          messageKey: 'integrityReasonReadFailed',
        ),
      );
    }

    if (items.isEmpty) {
      items.add(
        const IntegrityItem(
          name: '*.tmp / *.new',
          status: IntegrityStatus.ok,
          messageKey: 'integrityStatusOk',
        ),
      );
    }
    return items;
  }

  bool _constantTimeEqual(Uint8List a, Uint8List b) {
    if (a.length != b.length) return false;
    var result = 0;
    for (var i = 0; i < a.length; i++) {
      result |= a[i] ^ b[i];
    }
    return result == 0;
  }
}
