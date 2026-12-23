import 'dart:async';
import 'dart:io';

/// Метка «главный (UI) транспорт жив». Фоновый приёмник по ней решает,
/// поднимать ли свой сервер: два сервера в одном процессе = split-brain
/// (разные порты, разные реестры сессий, мигающий discovery).
abstract final class ReceiverHeartbeat {
  static const _period = Duration(seconds: 2);
  static const ttl = Duration(seconds: 6);
  static const _fileName = 'receiver_main.heartbeat';

  static File _file(Directory dir) =>
      File('${dir.path}${Platform.pathSeparator}$_fileName');

  /// Пишет метку, пока жив UI-транспорт. Возвращает таймер для отмены.
  static Timer startWriter(Directory dir) {
    void write() {
      try {
        _file(
          dir,
        ).writeAsStringSync('${DateTime.now().millisecondsSinceEpoch}');
      } catch (_) {
        // Диск недоступен — фоновый приёмник просто не увидит метку.
      }
    }

    write();
    return Timer.periodic(_period, (_) => write());
  }

  static Future<void> clear(Directory dir) async {
    try {
      await _file(dir).delete();
    } catch (_) {}
  }

  static Future<bool> isMainAlive(Directory dir) async {
    try {
      final raw = await _file(dir).readAsString();
      final ms = int.tryParse(raw.trim());
      if (ms == null) return false;
      return DateTime.now().millisecondsSinceEpoch - ms < ttl.inMilliseconds;
    } catch (_) {
      return false;
    }
  }
}
