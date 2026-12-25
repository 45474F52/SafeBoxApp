import 'dart:ui';

import 'package:safebox/app/l10n/app_localizations.dart';

/// ARB → строки PDF. Паттерн notification_l10n: рендер без BuildContext.
///
/// ВНИМАНИЕ: gen-l10n сортирует позиционные параметры методов
/// по АЛФАВИТУ имён placeholder'ов, а не по порядку в строке.
/// Порядок аргументов ниже сверен с алфавитом (см. @key в app_en.arb).
String resolveRecoveryKitPdfL10n(
  Locale locale,
  String key,
  Map<String, Object> args,
) {
  final l10n = lookupAppLocalizations(locale);
  return switch (key) {
    'recoveryKitPdfTitle' => l10n.recoveryKitPdfTitle,
    // (String version)
    'recoveryKitPdfVersion' => l10n.recoveryKitPdfVersion(
      args['version']! as String,
    ),
    // (String device)
    'recoveryKitPdfDevice' => l10n.recoveryKitPdfDevice(
      args['device']! as String,
    ),
    // (String date)
    'recoveryKitPdfDate' => l10n.recoveryKitPdfDate(args['date']! as String),
    'recoveryKitPdfInstructionsTitle' => l10n.recoveryKitPdfInstructionsTitle,
    'recoveryKitPdfMnemonicInstruction' =>
      l10n.recoveryKitPdfMnemonicInstruction,
    // (int threshold, int total) — алфавит: threshold < total
    'recoveryKitPdfSssInstruction' => l10n.recoveryKitPdfSssInstruction(
      args['threshold']! as int,
      args['total']! as int,
    ),
    // (int count)
    'recoveryKitPdfMnemonicTitle' => l10n.recoveryKitPdfMnemonicTitle(
      args['count']! as int,
    ),
    // (int threshold, int total) — в строке порядок обратный: {total}...{threshold}
    'recoveryKitPdfSharesTitle' => l10n.recoveryKitPdfSharesTitle(
      args['threshold']! as int,
      args['total']! as int,
    ),
    // (int index, int total)
    'recoveryKitPdfShareLabel' => l10n.recoveryKitPdfShareLabel(
      args['index']! as int,
      args['total']! as int,
    ),
    'recoveryKitPdfScanHint' => l10n.recoveryKitPdfScanHint,
    'recoveryKitPdfWarning' => l10n.recoveryKitPdfWarning,
    _ => key,
  };
}
