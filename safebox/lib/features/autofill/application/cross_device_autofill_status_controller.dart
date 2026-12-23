import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/domain/autofill/cross_device_autofill_status.dart';

final crossDeviceAutofillStatusProvider =
    NotifierProvider<
      CrossDeviceAutofillStatusController,
      CrossDeviceAutofillStatus?
    >(CrossDeviceAutofillStatusController.new);

/// Последний итог фонового поиска — для диагностики в настройках.
final class CrossDeviceAutofillStatusController
    extends Notifier<CrossDeviceAutofillStatus?> {
  @override
  CrossDeviceAutofillStatus? build() => null;

  void set(CrossDeviceAutofillStatus status) => state = status;
}
