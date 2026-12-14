import 'dart:convert';
import 'dart:io';

import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox_bridge/autofill_ipc.dart';

RandomAccessFile? _lockHandle; // держим открытым до конца процесса

/// Захвачен ли lock текущим процессом.
bool get hasInstanceLock => _lockHandle != null;

/// false — уже запущена другая копия этого instance.
Future<bool> acquireInstanceLock(Directory supportDir) async {
  try {
    final f = File('${supportDir.path}${Platform.pathSeparator}app.lock');
    final h = await f.open(mode: FileMode.write);
    try {
      await h.lock(FileLock.exclusive);
    } catch (_) {
      await h.close();
      return false;
    }
    _lockHandle = h;
    return true;
  } catch (e) {
    AppLogger.error('Instance lock failed (${e.runtimeType})');
    return true; // проблема с ФС не должна блокировать запуск
  }
}

/// Просим уже работающую копию показать окно.
Future<void> wakeExistingInstance() async {
  try {
    final f = AutofillPaths.discoveryFile();
    if (!f.existsSync()) return;
    final ep = AutofillEndpoint.fromJson(
      jsonDecode(f.readAsStringSync()) as Map<String, dynamic>,
    );
    const req = {'action': 'show'};
    if (ep.transport == 'pipe') {
      final h = openPipeClient(ep.address, timeoutMs: 500);
      if (h == -1) return;
      writePipeFrame(h, req);
      flushPipe(h);
      closePipeHandle(h);
    } else {
      final s = await Socket.connect(
        InternetAddress(ep.address, type: InternetAddressType.unix),
        0,
        timeout: const Duration(seconds: 1),
      );
      s.add(encodeFrame(req));
      await s.flush();
      s.destroy();
    }
  } catch (_) {}
}

/// Явное освобождение (ОС снимает lock и при выходе процесса).
Future<void> releaseInstanceLock() async {
  final h = _lockHandle;
  _lockHandle = null;
  if (h == null) return;
  try {
    await h.unlock();
  } catch (_) {}
  try {
    await h.close();
  } catch (_) {}
}
