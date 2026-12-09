import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/l10n/app_localizations.dart';

/// Desktop: импорт QR из изображения вместо камеры.
class QrImportView extends StatelessWidget {
  const QrImportView({super.key, required this.busy, required this.onPick});

  final bool busy;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.image_outlined, size: 64, color: scheme.primary),
            const SizedBox(height: 16),
            Text(l10n.syncQrImportHint, textAlign: TextAlign.center),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: busy ? null : onPick,
              icon: busy
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.folder_open),
              label: Text(l10n.syncQrImportPick),
            ),
          ],
        ),
      ),
    );
  }
}
