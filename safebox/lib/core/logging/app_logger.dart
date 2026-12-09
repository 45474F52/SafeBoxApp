import 'package:flutter/foundation.dart';
import 'package:safebox/core/logging/log_entry.dart';
import 'package:safebox/core/logging/log_level.dart';

abstract final class AppLogger {
  static const _maxLogsDebug = 100;
  static const _maxLogsRelease = 1000;

  static final logs = ValueNotifier(<LogEntry>[]);

  static int get maxLogs => kDebugMode ? _maxLogsDebug : _maxLogsRelease;

  static LogEntry get lastLog => logs.value.last;
  static LogEntry? get lastError =>
      logs.value.where((e) => e.level == LogLevel.error).lastOrNull;

  static void _add(String message, LogLevel level) {
    final entry = LogEntry(level, message);
    final current = List<LogEntry>.from(logs.value);

    if (current.length >= maxLogs) {
      current.removeAt(0);
    }

    current.add(entry);
    logs.value = current;

    if (kDebugMode) debugPrint(entry.toString());
  }

  static void clear() => logs.value = [];

  static void debug(String message) => _add(message, LogLevel.debug);
  static void info(String message) => _add(message, LogLevel.info);
  static void warning(String message) => _add(message, LogLevel.warning);
  static void error(String message) => _add(message, LogLevel.error);
}
