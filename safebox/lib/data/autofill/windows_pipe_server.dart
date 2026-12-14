import 'dart:async';
import 'dart:isolate';

import 'package:safebox_bridge/autofill_ipc.dart';

import 'named_pipe_server.dart';

final class WindowsPipeServer implements AutofillIpcServer {
  ReceivePort? _port;
  Isolate? _iso;
  String _pipeName = '';
  AutofillHandler? _handler;
  Completer<void>? _stopped;

  WindowsPipeServer({required this.log});

  @override
  String get transport => 'pipe';
  @override
  String get address => _pipeName;
  @override
  final void Function(String msg) log;

  @override
  Future<void> start(AutofillHandler handler) async {
    _handler = handler;
    _pipeName = AutofillPaths.newPipeName();
    _port = ReceivePort();
    final ready = Completer<void>();

    _port!.listen((dynamic msg) async {
      final m = (msg as Map).cast<String, dynamic>();
      switch (m['type']) {
        case 'ready':
          if (!ready.isCompleted) ready.complete();
        case 'request':
          final reply = m['reply'] as SendPort;
          Map<String, dynamic> resp;
          try {
            resp = await _handler!(
              (m['request'] as Map).cast<String, dynamic>(),
            );
          } catch (e) {
            log('Autofill handler failed (${e.runtimeType})');
            resp = {'error': 'lookup failed'};
          }
          reply.send(resp);
        case 'stopped':
          if (!(_stopped?.isCompleted ?? true)) _stopped!.complete();
        case 'error':
          if (!ready.isCompleted) {
            ready.completeError(StateError(m['message'] as String));
          }
      }
    });

    _iso = await Isolate.spawn(_pipeMain, (
      _port!.sendPort,
      _pipeName,
    ), debugName: 'safebox-autofill-pipe');
    await ready.future.timeout(const Duration(seconds: 5));
  }

  @override
  Future<void> stop() async {
    _stopped = Completer<void>();
    final name = _pipeName;
    try {
      await Isolate.run(() => _sendShutdown(name));
      await _stopped!.future.timeout(const Duration(seconds: 3));
    } catch (_) {
      _iso?.kill(priority: Isolate.immediate);
    }
    _port?.close();
    _port = null;
    _iso = null;
    _handler = null;
  }
}

void _sendShutdown(String name) {
  final h = openPipeClient(name, timeoutMs: 3000);
  if (h == -1) return;
  writePipeFrame(h, {'action': '__shutdown'});
  flushPipe(h);
  closePipeHandle(h);
}

Future<void> _pipeMain((SendPort, String) init) async {
  final mainPort = init.$1;
  final name = init.$2;

  final h = createServerPipe(name);
  if (h == -1) {
    mainPort.send({
      'type': 'error',
      'message': 'CreateNamedPipe failed: ${pipeLastError()}',
    });
    return;
  }
  mainPort.send({'type': 'ready'});

  while (true) {
    if (!connectPipe(h)) break;
    final req = readPipeFrame(h);
    if (req == null) {
      disconnectPipe(h);
      continue;
    }
    if (req['action'] == '__shutdown') {
      disconnectPipe(h);
      break;
    }
    final resp = await _askMain(mainPort, req);
    writePipeFrame(h, resp);
    flushPipe(h);
    disconnectPipe(h);
  }

  closePipeHandle(h);
  mainPort.send({'type': 'stopped'});
}

Future<Map<String, dynamic>> _askMain(
  SendPort mainPort,
  Map<String, dynamic> req,
) async {
  final rp = ReceivePort();
  mainPort.send({'type': 'request', 'request': req, 'reply': rp.sendPort});
  final resp = await rp.first;
  rp.close();
  return (resp as Map).cast<String, dynamic>();
}
