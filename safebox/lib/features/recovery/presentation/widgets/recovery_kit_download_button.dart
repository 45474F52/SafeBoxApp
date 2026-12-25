import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/core/utils/sensitive.dart';
import 'package:safebox/features/recovery/application/recovery_kit_pdf_controller.dart';
import 'package:safebox/shared/widgets/app_confirm_dialog.dart';
import 'package:safebox/shared/widgets/app_snackbar.dart';

/// Кнопка «Скачать Recovery Kit (PDF)» + предупреждение об открытых секретах.
/// Используется на backup_screen (мнемоника) и shares_screen (shares + QR).
class RecoveryKitDownloadButton extends ConsumerWidget {
  const RecoveryKitDownloadButton({
    super.key,
    this.mnemonic,
    this.shares = const [],
    this.threshold = 0,
  });

  final Sensitive<String>? mnemonic;
  final List<Sensitive<String>> shares;
  final int threshold;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final busy = ref.watch(recoveryKitPdfControllerProvider);
    return OutlinedButton.icon(
      onPressed: busy ? null : () => _download(context, ref),
      icon: busy
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.picture_as_pdf_outlined),
      label: Text(context.l10n.recoveryKitDownloadButton),
    );
  }

  Future<void> _download(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AppConfirmDialog(
        title: context.l10n.recoveryKitWarningTitle,
        message: context.l10n.recoveryKitWarningMessage,
        confirmLabel: context.l10n.recoveryKitDownloadButton,
        cancelLabel: context.l10n.cancel,
        icon: Icons.warning_amber_rounded,
        destructive: true,
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final error = await ref
        .read(recoveryKitPdfControllerProvider.notifier)
        .download(mnemonic: mnemonic, shares: shares, threshold: threshold);
    if (!context.mounted) return;
    if (error == null) {
      AppSnackBar.success(context, context.l10n.recoveryKitSaved);
    } else if (error != 'cancelled') {
      AppSnackBar.error(context, context.l10n.recoveryKitFailed);
    }
  }
}
