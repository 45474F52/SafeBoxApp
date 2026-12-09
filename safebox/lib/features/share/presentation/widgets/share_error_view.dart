import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/l10n/app_localizations.dart';

class ShareErrorView extends StatelessWidget {
  const ShareErrorView({
    super.key,
    required this.message,
    required this.onRetry,
    required this.onClose,
  });

  final String message;
  final VoidCallback onRetry;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            OutlinedButton(onPressed: onRetry, child: Text(s.shareRetry)),
            const SizedBox(height: 8),
            FilledButton(onPressed: onClose, child: Text(s.shareClose)),
          ],
        ),
      ),
    );
  }
}
