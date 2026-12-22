import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as hashing;
import 'package:safebox/core/error/vault_exception.dart';

/// Бинарный контейнер per-entry frames.
/// Layout: 'SBFR' | ver u8 | count u32le |
///   count × (idLen u32le | idUtf8 | payloadLen u32le | payloadAscii) |
///   manifestLen u32le | manifestAscii.
/// payload/manifest — base64-конверты VaultCipher (AAD = purpose).
/// id открытым текстом: entity id уже не секрет (sync_state.json plain).
/// Manifest аутентифицирован GCM и покрывает count + root над frame-хешами:
/// reorder / truncate / splice между файлами детектируются.
abstract final class VaultContainer {
  static const int version = 1;
  static const List<int> _magic = [0x53, 0x42, 0x46, 0x52]; // SBFR
  static const int _maxFrames = 1 << 20;
  static const int _maxIdBytes = 4096;

  static Uint8List build({
    required List<({String id, String payload})> frames,
    required String manifestPayload,
  }) {
    final builder = BytesBuilder(copy: false)
      ..add(_magic)
      ..addByte(version)
      ..add(_u32(frames.length));
    for (final frame in frames) {
      final id = Uint8List.fromList(utf8.encode(frame.id));
      final payload = Uint8List.fromList(utf8.encode(frame.payload));
      builder
        ..add(_u32(id.length))
        ..add(id)
        ..add(_u32(payload.length))
        ..add(payload);
    }
    final manifest = Uint8List.fromList(utf8.encode(manifestPayload));
    builder
      ..add(_u32(manifest.length))
      ..add(manifest);
    return builder.toBytes();
  }

  static ({List<({String id, String payload})> frames, String manifest}) parse(
    Uint8List bytes,
  ) {
    try {
      if (bytes.length < 9) throw const VaultException('container too short');
      for (var i = 0; i < 4; i++) {
        if (bytes[i] != _magic[i]) {
          throw const VaultException('container magic mismatch');
        }
      }
      final data = ByteData.sublistView(bytes);
      var offset = 4;
      if (bytes[offset++] != version) {
        throw const VaultException('container version unsupported');
      }
      final count = data.getUint32(offset, Endian.little);
      offset += 4;
      if (count > _maxFrames) {
        throw const VaultException('container frame count invalid');
      }
      final frames = <({String id, String payload})>[];
      for (var i = 0; i < count; i++) {
        final idLen = data.getUint32(offset, Endian.little);
        offset += 4;
        if (idLen == 0 || idLen > _maxIdBytes) {
          throw const VaultException('container id length invalid');
        }
        final id = utf8.decode(bytes.sublist(offset, offset + idLen));
        offset += idLen;
        final payloadLen = data.getUint32(offset, Endian.little);
        offset += 4;
        final payload = utf8.decode(bytes.sublist(offset, offset + payloadLen));
        offset += payloadLen;
        frames.add((id: id, payload: payload));
      }
      final manifestLen = data.getUint32(offset, Endian.little);
      offset += 4;
      final manifest = utf8.decode(bytes.sublist(offset, offset + manifestLen));
      offset += manifestLen;
      if (offset != bytes.length) {
        throw const VaultException('container trailing bytes');
      }
      return (frames: frames, manifest: manifest);
    } on VaultException {
      rethrow;
    } catch (_) {
      throw const VaultException('container corrupt');
    }
  }

  /// SHA-256 над (idUtf8 + payloadBytes). Кэшируется на frame, не на файл.
  static Uint8List frameHash(String id, Uint8List payloadBytes) {
    final builder = BytesBuilder(copy: false)
      ..add(utf8.encode(id))
      ..add(payloadBytes);
    return Uint8List.fromList(hashing.sha256.convert(builder.toBytes()).bytes);
  }

  /// Root = SHA-256 над конкатенацией 32-байтных frame-хешей в порядке файла.
  /// На мутации пересчитывается только над N×32 байт, не над всем файлом.
  static String rootHash(List<Uint8List> frameHashes) {
    final builder = BytesBuilder(copy: false);
    for (final hash in frameHashes) {
      builder.add(hash);
    }
    return hashing.sha256.convert(builder.toBytes()).toString();
  }

  static String manifestJson({required int count, required String root}) =>
      jsonEncode({'v': version, 'count': count, 'root': root});

  static ({int count, String root}) parseManifest(String raw) {
    try {
      final map = jsonDecode(raw);
      if (map is! Map<String, dynamic>) {
        throw const VaultException('manifest invalid');
      }
      final v = map['v'];
      final count = map['count'];
      final root = map['root'];
      if (v != version || count is! int || count < 0 || root is! String) {
        throw const VaultException('manifest invalid');
      }
      return (count: count, root: root);
    } on VaultException {
      rethrow;
    } catch (_) {
      throw const VaultException('manifest corrupt');
    }
  }

  static Uint8List _u32(int value) {
    final bytes = Uint8List(4);
    ByteData.sublistView(bytes).setUint32(0, value, Endian.little);
    return bytes;
  }
}
