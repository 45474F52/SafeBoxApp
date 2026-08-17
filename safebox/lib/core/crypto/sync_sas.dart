import 'dart:convert';

import 'package:crypto/crypto.dart';

abstract final class SyncSas {
  /// SAS = первые 6 hex-символов SHA-256 от отсортированной пары публичных
  /// ключей. Сортировка нужна, чтобы обе стороны получили одинаковый отпечаток
  /// без дополнительных переговоров. 6 hex = 24 бита — пользователь сравнивает
  /// визуально и подтверждает или отказывается.
  static String compute({
    required String localPublicKeyBase64,
    required String remotePublicKeyBase64,
  }) {
    final sorted = [localPublicKeyBase64, remotePublicKeyBase64]..sort();

    final bytes = utf8.encode('safebox-sas-v1|${sorted.join('|')}');
    final hash = sha256.convert(bytes);

    return hash.bytes
        .take(3)
        .map((b) => b.toRadixString(16).padLeft(2, '0'))
        .join()
        .toUpperCase();
  }
}