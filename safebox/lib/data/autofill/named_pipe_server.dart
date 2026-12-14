import 'dart:async';
import 'dart:io';

import 'package:safebox_bridge/autofill_ipc.dart';

import 'windows_pipe_server.dart';

typedef AutofillHandler =
    Future<Map<String, dynamic>> Function(Map<String, dynamic> request);

abstract interface class AutofillIpcServer {
  String get transport; // 'pipe' | 'unix'
  String get address;
  Future<void> start(AutofillHandler handler);
  Future<void> stop();
  void Function(String msg) get log;
}

AutofillIpcServer createAutofillServer(void Function(String msg) log) =>
    Platform.isWindows
    ? WindowsPipeServer(log: log)
    : UnixAutofillServer(log: log);

/// Linux/macOS: Unix domain socket в каталоге 0700.
final class UnixAutofillServer implements AutofillIpcServer {
  ServerSocket? _server;
  String _path = '';
  final _subs = <StreamSubscription<Socket>>[];

  UnixAutofillServer({required this.log});

  @override
  String get transport => 'unix';
  @override
  String get address => _path;
  @override
  final void Function(String msg) log;

  @override
  Future<void> start(AutofillHandler handler) async {
    final dir = AutofillPaths.baseDir();
    if (!dir.existsSync()) dir.createSync(recursive: true);
    await _chmod(dir.path, '700');

    _path = AutofillPaths.socketPath();
    final stale = File(_path);
    if (stale.existsSync()) stale.deleteSync();

    _server = await ServerSocket.bind(
      InternetAddress(_path, type: InternetAddressType.unix),
      0,
    );
    await _chmod(_path, '600');

    _server!.listen(
      (socket) {
        _serve(socket, handler);
      },
      onError: (Object e) {
        log('Autofill unix server error (${e.runtimeType})');
      },
    );
  }

  Future<void> _serve(Socket socket, AutofillHandler handler) async {
    try {
      final req = await readFrameFromStream(socket);
      if (req == null) return;
      final resp = await handler(req);
      socket.add(encodeFrame(resp));
      await socket.flush();
    } catch (e) {
      log('Autofill serve failed (${e.runtimeType})');
    }
  }

  Future<void> _chmod(String path, String mode) async {
    try {
      await Process.run('chmod', [mode, path]);
    } catch (_) {
      /* не критично: каталог уже приватный */
    }
  }

  @override
  Future<void> stop() async {
    for (final s in _subs) {
      await s.cancel();
    }
    _subs.clear();
    await _server?.close();
    _server = null;
    try {
      final f = File(_path);
      if (f.existsSync()) f.deleteSync();
    } catch (_) {}
  }
}
