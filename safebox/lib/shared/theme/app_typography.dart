import 'package:material_ui/material_ui.dart';

/// Т1/Т2: токен моноширинного стиля. Замени на bundled-шрифт при наличии.
abstract final class AppTypography {
  static const String monoFamily = 'RobotoMono';
  static const List<String> monoFallback = [
    'Roboto Mono',
    'monospace',
    'Courier New',
  ];

  static TextStyle mono(BuildContext context, {double? fontSize}) =>
      Theme.of(context).textTheme.bodySmall!.copyWith(
        fontFamily: monoFamily,
        fontFamilyFallback: monoFallback,
        fontSize: fontSize ?? 12,
      );
}
