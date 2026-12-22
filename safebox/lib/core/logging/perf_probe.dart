import 'package:safebox/core/logging/app_logger.dart';

/// Debug-only Stopwatch-инструментация горячего пути vault.
/// В release условие const → no-op без накладных расходов.
final class PerfProbe {
  static const bool _enabled = !bool.fromEnvironment('dart.vm.product');

  PerfProbe._(this._label, this._sw);

  final String _label;
  final Stopwatch _sw;

  static PerfProbe? start(String label) =>
      _enabled ? PerfProbe._(label, Stopwatch()..start()) : null;

  void stop([Map<String, Object?> details = const {}]) {
    if (!_enabled) return;
    _sw.stop();
    final extra = details.entries.map((e) => '${e.key}=${e.value}').join(' ');
    AppLogger.debug(
      'PERF $_label: ${_sw.elapsedMilliseconds}ms'
      '${extra.isEmpty ? '' : ' $extra'}',
    );
  }
}
