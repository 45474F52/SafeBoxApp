import 'dart:convert';
import 'dart:io';

import 'package:safebox_bridge/autofill_ipc.dart';

const _launchCooldown = Duration(seconds: 20);

void _log(String m) => stderr.writeln('[safebox_bridge] $m');

Future<Map<String, dynamic>> _viaUnix(
  String path,
  Map<String, dynamic> req,
) async {
  Socket? socket;
  try {
    socket = await Socket.connect(
      InternetAddress(path, type: InternetAddressType.unix),
      0,
      timeout: const Duration(seconds: 3),
    );
    socket.add(encodeFrame(req));
    await socket.flush();
    final resp = await readFrameFromStream(socket);
    return resp ?? {'error': 'not_running'};
  } catch (e) {
    _log('unix connect failed: ${e.runtimeType}');
    return {'error': 'not_running'};
  } finally {
    socket?.destroy();
  }
}

Future<Map<String, dynamic>> _viaPipe(
  String name,
  Map<String, dynamic> req,
) async {
  final h = openPipeClient(name);
  if (h == -1) {
    _log('pipe open failed: ${pipeLastError()}');
    return {'error': 'not_running'};
  }
  try {
    if (!writePipeFrame(h, req)) return {'error': 'not_running'};
    flushPipe(h);
    return readPipeFrame(h) ?? {'error': 'not_running'};
  } finally {
    closePipeHandle(h);
  }
}

/// Приложение не запущено: поднимаем его в трее и просим браузер повторить.
Future<Map<String, dynamic>?> _tryLaunchApp() async {
  try {
    final install = AutofillPaths.installFile();
    if (!install.existsSync()) {
      return null; // автозаполнение выключено в приложении
    }
    final info = AutofillInstall.fromJson(
      jsonDecode(install.readAsStringSync()) as Map<String, dynamic>,
    );
    if (!File(info.appPath).existsSync()) return null;

    final stamp = AutofillPaths.launchStampFile();
    final now = DateTime.now();
    if (stamp.existsSync() &&
        now.difference(stamp.lastModifiedSync()) < _launchCooldown) {
      return {'error': 'starting'}; // уже поднимаем, не плодим процессы
    }
    stamp.parent.createSync(recursive: true);
    stamp.writeAsStringSync(now.toIso8601String());

    await Process.start(
      info.appPath,
      ['--tray'],
      mode: ProcessStartMode.detached, // Chrome убьёт хост, но не приложение
    );
    return {'error': 'starting'};
  } catch (e) {
    _log('launch failed: ${e.runtimeType}');
    return null;
  }
}

Future<void> main(List<String> args) async {
  final request = await readFrameFromStream(stdin);
  if (request == null) {
    _log('no request on stdin');
    return;
  }

  Map<String, dynamic> response;
  try {
    final f = AutofillPaths.discoveryFile();
    if (!f.existsSync()) {
      response = await _tryLaunchApp() ?? {'error': 'not_running'};
    } else {
      final ep = AutofillEndpoint.fromJson(
        jsonDecode(f.readAsStringSync()) as Map<String, dynamic>,
      );
      final req = Map<String, dynamic>.from(request);
      response = ep.transport == 'pipe'
          ? await _viaPipe(ep.address, req)
          : await _viaUnix(ep.address, req);
      if (response['error'] == 'not_running') {
        response = await _tryLaunchApp() ?? response; // протухший discovery
      }
    }
  } catch (e) {
    _log('error: ${e.runtimeType}');
    response = {'error': 'not_running'};
  }

  var bytes = encodeFrame(response);
  if (bytes.length - 4 > kMaxAutofillMessageBytes) {
    bytes = encodeFrame({'error': 'response too large'});
  }
  stdout.add(bytes);
  await stdout.flush();
}
