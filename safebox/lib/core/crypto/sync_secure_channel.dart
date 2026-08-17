import 'dart:convert';
import 'dart:typed_data';

import 'package:safebox/core/crypto/aes_gcm_cipher.dart';
import 'package:safebox/core/crypto/ecdh_key_exchange.dart';

final class SyncSecureChannel {
  SyncSecureChannel._(
    this._keyExchange,
    this._keyPair,
  );

  factory SyncSecureChannel.create() {
    final keyExchange = EcdhKeyExchange();

    return SyncSecureChannel._(
      keyExchange,
      keyExchange.generateKeyPair(),
    );
  }

  final EcdhKeyExchange _keyExchange;
  final EcdhKeyPair _keyPair;

  AesGcmCipher? _cipher;

  String get localPublicKeyBase64 => _keyPair.publicKeyBase64;

  bool get isEstablished => _cipher != null;

  void establish(String remotePublicKeyBase64) {
    final remotePublicKey =
        _keyExchange.decodePublicKey(remotePublicKeyBase64);

    final sessionKey = _keyExchange.deriveSessionKey(
      privateKey: _keyPair.privateKey,
      remotePublicKey: remotePublicKey,
    );

    _cipher = AesGcmCipher(sessionKey);
  }

  SealedPayload seal(
    Uint8List plaintext, {
    required Uint8List associatedData,
  }) {
    return _requireCipher().seal(
      plaintext,
      associatedData: associatedData,
    );
  }

  Uint8List open(
    SealedPayload payload, {
    required Uint8List associatedData,
  }) {
    return _requireCipher().open(
      payload,
      associatedData: associatedData,
    );
  }

  static Uint8List buildAad({
    required String sessionToken,
    required String route,
  }) {
    return utf8.encode(
      'safebox-sync-v1|$sessionToken|$route',
    );
  }

  AesGcmCipher _requireCipher() {
    final cipher = _cipher;

    if (cipher == null) {
      throw StateError('SyncSecureChannel is not established');
    }

    return cipher;
  }
}