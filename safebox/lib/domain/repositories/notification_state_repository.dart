import 'package:safebox/domain/notifications/notification_state.dart';

abstract interface class NotificationStateRepository {
  Future<NotificationState> get();

  /// Отметить запуск/показ (персист до показа не нужен: дедуп по факту показа).
  Future<void> markRun(String key, {DateTime? at});

  Future<void> setMarker(String key, String value);

  Future<void> clear();
}
