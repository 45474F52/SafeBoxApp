import 'dart:typed_data';

import 'package:safebox/core/utils/sensitive.dart';

/// Резолвер ARB-ключей для PDF без BuildContext. Неизвестный ключ → сам ключ.
typedef RecoveryKitPdfL10n =
    String Function(String key, [Map<String, Object> args]);

/// Recovery Kit для печати/сейфа. ВНИМАНИЕ: PDF содержит секреты открытым
/// текстом — это осознанное требование для офлайн-хранения.
abstract interface class RecoveryKitPdfWriter {
  /// [mnemonic] — если есть; [shares] — SSS-фрагменты (QR + текст).
  /// Секреты раскрываются только внутри реализации (граница экспорта).
  Future<Uint8List> write({
    Sensitive<String>? mnemonic,
    required List<Sensitive<String>> shares,
    required int threshold,
    required int total,
    required String deviceName,
    required DateTime createdAt,
    required RecoveryKitPdfL10n l10n,
  });
}
