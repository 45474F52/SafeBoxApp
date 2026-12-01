import 'package:riverpod/riverpod.dart';

/// Сервис буфера обмена. Реализация — в data/services.
/// Автоочистка обязательна для секретов; содержимое не логируется.
abstract interface class ClipboardService {
  /// Положить [text] в буфер. Если [autoClear] задан — через указанное
  /// время буфер очищается (если с тех пор не было новой записи).
  Future<void> copy(String text, {Duration? autoClear});

  /// Прочитать текущее содержимое. Для секретов не использовать —
  /// вместо этого копировать через [copy] и не читать обратно.
  Future<String?> read();

  /// Очистить буфер. Отменяет запланированную автоочистку.
  Future<void> clear();
}

final clipboardServiceProvider = Provider<ClipboardService>(
  (ref) => throw UnimplementedError(
    'ClipboardService: нужен override в app/providers',
  ),
);
