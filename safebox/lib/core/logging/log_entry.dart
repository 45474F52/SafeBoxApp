import 'package:safebox/core/logging/log_level.dart';

final class LogEntry {
  final String message;
  final LogLevel level;
  final String time;

  LogEntry(this.level, this.message)
    : time = DateTime.now().toString().split(' ').last.substring(0, 8);

  @override
  String toString() => '[$time] [${level.label}]: $message';
}