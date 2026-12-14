import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

const String kAutofillHostName = 'com.safebox.bridge';
const int kAutofillProtocolVersion = 1;
const int kMaxAutofillMessageBytes = 1024 * 1024; // лимит host->Chrome
const int kAutofillMaxResults = 50;

/// Пути/адреса вычисляются одинаково приложением и bridge (без path_provider).
abstract final class AutofillPaths {
  static String get instance {
    final raw = Platform.environment['SAFEBOX_INSTANCE'] ?? '';
    final clean = raw.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '');
    return clean.isEmpty ? 'default' : clean;
  }

  static Directory baseDir() {
    if (Platform.isWindows) {
      final appData = Platform.environment['APPDATA'];
      if (appData == null || appData.isEmpty) {
        throw StateError('APPDATA is not set');
      }

      return Directory('$appData${Platform.pathSeparator}SafeBox');
    }

    if (Platform.isLinux) {
      final xdg = Platform.environment['XDG_RUNTIME_DIR'];
      if (xdg != null && xdg.isNotEmpty) return Directory('$xdg/safebox');
    }

    final home = Platform.environment['HOME'];
    if (home == null || home.isEmpty) throw StateError('HOME is not set');

    return Directory('$home/.safebox');
  }

  static File discoveryFile() =>
      File('${baseDir().path}${Platform.pathSeparator}autofill-$instance.json');

  static File installFile() => File(
    '${baseDir().path}${Platform.pathSeparator}autofill-install-$instance.json',
  );

  static File launchStampFile() => File(
    '${baseDir().path}${Platform.pathSeparator}autofill-launch-$instance.stamp',
  );

  static String socketPath() =>
      '${baseDir().path}${Platform.pathSeparator}autofill-$instance.sock';

  static String newPipeName() {
    final rnd = Random.secure();
    final nonce = List.generate(
      8,
      (_) => rnd.nextInt(16).toRadixString(16),
    ).join();
    return r'\\.\pipe\safebox_autofill_'
        '${instance}_$nonce';
  }
}

class AutofillInstall {
  const AutofillInstall({required this.appPath, required this.instance});

  factory AutofillInstall.fromJson(Map<String, dynamic> j) => AutofillInstall(
    appPath: j['appPath'] as String,
    instance: (j['instance'] as String?) ?? 'default',
  );

  final String appPath;
  final String instance;

  Map<String, dynamic> toJson() => {
    'version': kAutofillProtocolVersion,
    'appPath': appPath,
    'instance': instance,
  };
}

class AutofillEndpoint {
  const AutofillEndpoint({
    required this.transport,
    required this.address,
    required this.pid,
    required this.instance,
  });

  factory AutofillEndpoint.fromJson(Map<String, dynamic> j) => AutofillEndpoint(
    transport: j['transport'] as String,
    address: j['address'] as String,
    pid: (j['pid'] as num?)?.toInt() ?? 0,
    instance: (j['instance'] as String?) ?? 'default',
  );

  final String transport; // 'pipe' | 'unix'
  final String address;
  final int pid;
  final String instance;

  Map<String, dynamic> toJson() => {
    'version': kAutofillProtocolVersion,
    'transport': transport,
    'address': address,
    'pid': pid,
    'instance': instance,
  };
}

/// Кадр: 4 байта длины (native byte order) + UTF-8 JSON.
Uint8List encodeFrame(Object? message) {
  final payload = utf8.encode(jsonEncode(message));
  final out = Uint8List(4 + payload.length);
  ByteData.sublistView(out, 0, 4).setUint32(0, payload.length, Endian.host);
  out.setRange(4, out.length, payload);
  return out;
}

/// Читает ровно один кадр из потока (stdin bridge / Unix-сокет).
Future<Map<String, dynamic>?> readFrameFromStream(
  Stream<List<int>> stream,
) async {
  final it = StreamIterator<List<int>>(stream);
  final buf = BytesBuilder(copy: false);
  try {
    while (buf.length < 4) {
      if (!await it.moveNext()) return null;
      buf.add(it.current);
    }
    final head = buf.takeBytes();
    final len = ByteData.sublistView(head, 0, 4).getUint32(0, Endian.host);
    if (len == 0 || len > kMaxAutofillMessageBytes) return null;
    var body = head.sublist(4);
    while (body.length < len) {
      if (!await it.moveNext()) return null;
      body = Uint8List.fromList([...body, ...it.current]);
    }
    final payload = Uint8List.sublistView(body, 0, len);
    final decoded = jsonDecode(utf8.decode(payload));
    return decoded is Map<String, dynamic> ? decoded : null;
  } catch (_) {
    return null;
  } finally {
    await it.cancel();
  }
}

abstract final class AutofillMatcher {
  static String? _host(String raw) {
    var s = raw.trim();
    if (s.isEmpty) return null;
    if (!s.contains('://')) s = 'https://$s';
    final uri = Uri.tryParse(s);
    var h = (uri?.host ?? '').toLowerCase();
    if (h.isEmpty) return null;
    if (h.startsWith('www.')) h = h.substring(4);
    return h;
  }

  static bool matches(String pageUrl, String itemUrl) {
    final p = _host(pageUrl);
    final i = _host(itemUrl);
    if (p == null || i == null) return false;
    return p == i || p.endsWith('.$i') || i.endsWith('.$p');
  }
}
