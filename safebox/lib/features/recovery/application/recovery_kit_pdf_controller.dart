import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:safebox/app/l10n/recovery_kit_pdf_l10n.dart';
import 'package:safebox/app/providers/contracts.dart';
import 'package:safebox/app/providers/providers.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/core/utils/sensitive.dart';
import 'package:safebox/domain/session/session_state.dart';

/// Состояние — isBusy. Screen-scoped: используется backup/shares экранами.
final recoveryKitPdfControllerProvider =
    NotifierProvider.autoDispose<RecoveryKitPdfController, bool>(
      RecoveryKitPdfController.new,
    );

final class RecoveryKitPdfController extends Notifier<bool> {
  @override
  bool build() => false;

  /// null — сохранён; 'cancelled' — пользователь отменил диалог сохранения;
  /// 'failed' — ошибка генерации/записи.
  ///
  /// Если [mnemonic] не передан и сессия открыта — мнемоника добирается
  /// из MasterKeyService (shares_screen → полный kit для печати).
  Future<String?> download({
    Sensitive<String>? mnemonic,
    List<Sensitive<String>> shares = const [],
    int threshold = 0,
  }) async {
    if (state) return null;
    state = true;
    try {
      var phrase = mnemonic;
      if (phrase == null) {
        final session = ref.read(sessionControllerProvider);
        if (session is SessionUnlocked) {
          try {
            phrase = await ref
                .read(sessionMasterKeyProvider)
                .getMnemonic(session.key);
          } catch (_) {
            // Мнемоника недоступна — PDF только с фрагментами.
          }
        }
      }
      if (phrase == null && shares.isEmpty) return 'failed';

      final locale =
          ref.read(appLocaleProvider) ?? PlatformDispatcher.instance.locale;
      final bytes = await ref
          .read(recoveryKitPdfWriterProvider)
          .write(
            mnemonic: phrase,
            shares: shares,
            threshold: threshold,
            total: shares.length,
            deviceName: ref.read(syncDeviceAliasProvider),
            createdAt: DateTime.now(),
            l10n: (key, [args = const {}]) =>
                resolveRecoveryKitPdfL10n(locale, key, args),
          );

      final stamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
      final saved = await ref
          .read(fileSaveServiceProvider)
          .saveFile(
            suggestedName: 'safebox-recovery-kit-$stamp',
            extension: 'pdf',
            bytes: bytes,
          );
      return saved ? null : 'cancelled';
    } catch (e) {
      AppLogger.error('Recovery Kit PDF failed (${e.runtimeType})');
      return 'failed';
    } finally {
      if (ref.mounted) state = false;
    }
  }
}
