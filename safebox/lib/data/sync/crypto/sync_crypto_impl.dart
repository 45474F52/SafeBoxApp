import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as hashing;
import 'package:pointycastle/export.dart';
import 'package:safebox/core/crypto/sync_crypto.dart';
import 'package:safebox/core/error/sync_exception.dart';
import 'package:safebox/data/sync/crypto/sync_identity_store.dart';

/// Единый префикс AAD сессионного канала.
const _aadPrefix = 'safebox-sync-v2';

/// ECDH P-256 (static identity) → HKDF-SHA256(salt: nonces, info: sessionId)
/// → AES-256-GCM. SAS — 6 цифр из хеша сессионного ключа и публичных данных.
/// Forward secrecy нет осознанно: identity долговременный, свежесть дают nonces.
final class SyncCryptoImpl implements SyncCrypto {
  SyncCryptoImpl({required SyncIdentityStore store})
    : _store = store,
      _domain = ECDomainParameters('secp256r1');

  static const _sessionKeyInfoPrefix = 'safebox-sync-session-key-v2';
  static const _saltPrefix = 'safebox-sync-v2';
  static const _sasPrefix = 'safebox-sas-v2';

  final SyncIdentityStore _store;
  final ECDomainParameters _domain;

  SyncIdentity? _identity;
  ECPrivateKey? _privateKey;
  Future<SyncIdentity>? _pendingIdentity;

  @override
  Future<SyncIdentity> identity() async {
    final cached = _identity;
    if (cached != null) return cached;
    final pending = _pendingIdentity ??= _loadOrCreate();
    try {
      final identity = await pending;
      _identity = identity;
      return identity;
    } finally {
      _pendingIdentity = null;
    }
  }

  @override
  String fingerprintOf(String publicKeyBase64) {
    try {
      return _fingerprint(base64Decode(publicKeyBase64));
    } catch (_) {
      throw const SyncCryptoException();
    }
  }

  @override
  String newNonce() {
    final random = Random.secure();
    return base64Encode(
      Uint8List.fromList(List.generate(16, (_) => random.nextInt(256))),
    );
  }

  @override
  Future<SyncSession> openSession({
    required String sessionId,
    required String remotePublicKeyBase64,
    required String localNonce,
    required String remoteNonce,
  }) async {
    final identity = await this.identity();
    final privateKey = _privateKey;
    if (privateKey == null) throw const SyncCryptoException();

    Uint8List? shared;
    Uint8List? keyBytes;
    try {
      final remote = _decodePublicKey(remotePublicKeyBase64);
      final agreement = ECDHBasicAgreement()..init(privateKey);
      shared = _bigIntToBytes(
        agreement.calculateAgreement(remote),
        _domain.curve.fieldSize ~/ 8,
      );

      final nonces = [localNonce, remoteNonce]..sort();
      final publics = [identity.publicKeyBase64, remotePublicKeyBase64]..sort();

      final hkdf = HKDFKeyDerivator(SHA256Digest())
        ..init(
          HkdfParameters(
            shared,
            32,
            Uint8List.fromList(utf8.encode('$_saltPrefix|${nonces.join('|')}')),
            Uint8List.fromList(
              utf8.encode('$_sessionKeyInfoPrefix|$sessionId'),
            ),
          ),
        );
      keyBytes = hkdf.process(Uint8List(0));

      final sas = _computeSas(
        keyBytes: keyBytes,
        sortedPublicKeys: publics,
        sortedNonces: nonces,
      );
      return _SyncSessionImpl(
        sessionId: sessionId,
        keyBytes: keyBytes,
        sas: sas,
      );
    } on SyncException {
      rethrow;
    } catch (_) {
      keyBytes?.fillRange(0, keyBytes.length, 0);
      throw const SyncCryptoException();
    } finally {
      shared?.fillRange(0, shared.length, 0);
    }
  }

  @override
  Future<void> wipeIdentity() async {
    await _store.delete();
    _identity = null;
    _privateKey = null;
  }

  Future<SyncIdentity> _loadOrCreate() async {
    final stored = await _store.read();
    if (stored != null && stored.isNotEmpty) {
      try {
        final scalar = _bytesToBigInt(base64Decode(stored));
        final key = _privateKeyFromScalar(scalar);
        _privateKey = key;
        return _identityFrom(key);
      } on SyncException {
        rethrow;
      } catch (_) {
        // Повреждённая запись: создаём новую identity (пары придётся повторить).
      }
    }

    final generator = ECKeyGenerator()
      ..init(
        ParametersWithRandom(
          ECKeyGeneratorParameters(_domain),
          _secureRandom(),
        ),
      );
    final pair = generator.generateKeyPair();
    final private = pair.privateKey as ECPrivateKey;
    final scalar = private.d;
    if (scalar == null) throw const SyncCryptoException();

    await _store.write(base64Encode(_bigIntToBytes(scalar, 32)));
    _privateKey = private;
    return _identityFrom(private);
  }

  ECPrivateKey _privateKeyFromScalar(BigInt scalar) {
    if (scalar <= BigInt.zero || scalar >= _domain.n) {
      throw const SyncCryptoException();
    }
    return ECPrivateKey(scalar, _domain);
  }

  SyncIdentity _identityFrom(ECPrivateKey key) {
    final scalar = key.d;
    if (scalar == null) throw const SyncCryptoException();
    final ECPoint? point = _domain.G * scalar;
    if (point == null || point.isInfinity) throw const SyncCryptoException();
    final bytes = point.getEncoded(false);
    return SyncIdentity(
      publicKeyBase64: base64Encode(bytes),
      fingerprint: _fingerprint(bytes),
    );
  }

  ECPublicKey _decodePublicKey(String base64Key) {
    final Uint8List bytes;
    try {
      bytes = base64Decode(base64Key);
    } catch (_) {
      throw const SyncCryptoException();
    }
    if (bytes.length != 65 || bytes.first != 0x04) {
      throw const SyncCryptoException();
    }
    final ECPoint? point = _domain.curve.decodePoint(bytes);
    if (point == null || point.isInfinity) throw const SyncCryptoException();
    // Защита от invalid-curve: n*P обязан быть точкой на бесконечности.
    final ECPoint? check = point * _domain.n;
    if (check == null || !check.isInfinity) throw const SyncCryptoException();
    return ECPublicKey(point, _domain);
  }

  String _fingerprint(Uint8List publicKeyBytes) =>
      hashing.sha256.convert(publicKeyBytes).toString();

  String _computeSas({
    required Uint8List keyBytes,
    required List<String> sortedPublicKeys,
    required List<String> sortedNonces,
  }) {
    final label = utf8.encode(
      '$_sasPrefix|${sortedPublicKeys.join('|')}|${sortedNonces.join('|')}|',
    );
    final digest = hashing.sha256.convert([...label, ...keyBytes]).bytes;
    final value =
        ((digest[0] << 24) | (digest[1] << 16) | (digest[2] << 8) | digest[3]) &
        0x7fffffff;
    return (value % 1000000).toString().padLeft(6, '0');
  }

  SecureRandom _secureRandom() {
    final random = Random.secure();
    final seed = Uint8List.fromList(
      List.generate(32, (_) => random.nextInt(256)),
    );
    return SecureRandom('Fortuna')..seed(KeyParameter(seed));
  }

  Uint8List _bigIntToBytes(BigInt number, int length) {
    final result = Uint8List(length);
    var value = number;
    for (var i = length - 1; i >= 0; i--) {
      result[i] = (value & BigInt.from(0xff)).toInt();
      value = value >> 8;
    }
    return result;
  }

  BigInt _bytesToBigInt(Uint8List bytes) {
    var result = BigInt.zero;
    for (final byte in bytes) {
      result = (result << 8) | BigInt.from(byte);
    }
    return result;
  }
}

final class _SyncSessionImpl implements SyncSession {
  _SyncSessionImpl({
    required this.sessionId,
    required Uint8List keyBytes,
    required String sas,
  }) : _keyBytes = keyBytes,
       _keyParameter = KeyParameter(keyBytes),
       _sas = sas;

  @override
  final String sessionId;

  final Uint8List _keyBytes;
  final KeyParameter _keyParameter;
  final String _sas;
  bool _destroyed = false;

  @override
  String get sas => _sas;

  @override
  bool get isDestroyed => _destroyed;

  @override
  SyncSealedPayload seal(Uint8List plaintext, {required String route}) {
    _requireAlive();
    try {
      final iv = _randomIv();
      final cipher = GCMBlockCipher(AESEngine())
        ..init(true, AEADParameters(_keyParameter, 128, iv, _aad(route)));
      return SyncSealedPayload(iv: iv, cipherText: cipher.process(plaintext));
    } catch (_) {
      throw const SyncCryptoException();
    }
  }

  @override
  Uint8List open(SyncSealedPayload payload, {required String route}) {
    _requireAlive();
    if (payload.iv.length != 12 || payload.cipherText.length < 16) {
      throw const SyncCryptoException();
    }
    try {
      final cipher = GCMBlockCipher(AESEngine())
        ..init(
          false,
          AEADParameters(_keyParameter, 128, payload.iv, _aad(route)),
        );
      return cipher.process(payload.cipherText);
    } catch (_) {
      throw const SyncCryptoException();
    }
  }

  @override
  void destroy() {
    if (_destroyed) return;
    _destroyed = true;
    _keyBytes.fillRange(0, _keyBytes.length, 0);
    try {
      _keyParameter.key.fillRange(0, _keyParameter.key.length, 0);
    } catch (_) {
      // Реализация KeyParameter может отдавать копию —best effort.
    }
  }

  Uint8List _aad(String route) =>
      Uint8List.fromList(utf8.encode('$_aadPrefix|$sessionId|$route'));

  Uint8List _randomIv() {
    final random = Random.secure();
    return Uint8List.fromList(List.generate(12, (_) => random.nextInt(256)));
  }

  void _requireAlive() {
    if (_destroyed) throw const SyncCryptoException();
  }
}
