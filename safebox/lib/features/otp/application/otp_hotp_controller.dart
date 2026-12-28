import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/providers/contracts.dart';
import 'package:safebox/app/providers/providers.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/domain/entities/otp_account.dart';
import 'package:safebox/domain/entities/vault_entity_type.dart';

/// Состояние — isBusy. Инкремент HOTP-счётчика с персистом.
final otpHotpControllerProvider = NotifierProvider<OtpHotpController, bool>(
  OtpHotpController.new,
);

final class OtpHotpController extends Notifier<bool> {
  @override
  bool build() => false;

  /// counter + 1 → repo.update (без history-записи на каждый тап) → revision.
  Future<void> increment(OtpAccount item) async {
    if (state) return;
    if (item.type != OtpType.hotp) return;
    state = true;
    try {
      await ref
          .read(otpRepositoryProvider)
          .update(
            item.copyWith(counter: item.counter + 1),
            recordHistory: false,
          );
      ref
          .read(vaultRevisionProvider.notifier)
          .touch(VaultEntityType.otp, withHistory: false);
    } catch (e) {
      AppLogger.error('HOTP counter increment failed (${e.runtimeType})');
    } finally {
      state = false;
    }
  }
}
