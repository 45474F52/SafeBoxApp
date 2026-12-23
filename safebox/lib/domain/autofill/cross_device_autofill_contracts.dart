import 'package:safebox/domain/autofill/autofill_remote_result.dart';

/// Один id на весь lookup: каждое обновление статуса заменяет предыдущее.
const kCrossDeviceAutofillNotificationId = 4101;

/// Отдельный id для запроса подтверждения на принимающей стороне.
const kCrossDeviceAutofillConfirmationNotificationId = 4102;

abstract interface class CrossDeviceAutofillLookup {
  /// Полный итог с причиной — нужен для уведомлений Android.
  Future<CrossDeviceAutofillOutcome> request(String url);

  /// Только результат — для desktop autofill.
  Future<AutofillRemoteResult?> lookup(String url);
}

/// Локальное подтверждение на принимающем устройстве. Pure Dart.
abstract interface class CrossDeviceAutofillConfirmationService {
  Future<bool> requestConfirmation({
    required String peerAlias,
    required String host,
    required Duration timeout,
  });
}
