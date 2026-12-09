import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/l10n/app_localizations.dart';

/// Прицел + подсказка поверх превью. Жесты не перехватывает.
class QrScanOverlay extends StatelessWidget {
  const QrScanOverlay({super.key});

  static const _frameSize = 240.0;
  static const _frameRadius = 16.0;
  static const _frameStroke = 2.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return IgnorePointer(
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: _frameSize,
              height: _frameSize,
              decoration: BoxDecoration(
                border: Border.all(color: scheme.primary, width: _frameStroke),
                borderRadius: BorderRadius.circular(_frameRadius),
              ),
            ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: scheme.inverseSurface.withAlpha(180),
                  borderRadius: BorderRadius.circular(_frameRadius),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Text(
                    l10n.syncQrScanHint,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: scheme.onInverseSurface,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
