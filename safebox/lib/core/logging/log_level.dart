import 'package:material_ui/material_ui.dart';

enum LogLevel {
  debug('D', Colors.grey),
  info('I', Colors.blueAccent),
  warning('W', Colors.orangeAccent),
  error('E', Colors.redAccent);

  final String label;
  final Color color;

  const LogLevel(this.label, this.color);
}
