import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/core/utils/platform_extensions.dart';
import 'package:safebox/features/otp/application/otp_list_controller.dart';
import 'package:safebox/features/otp/application/otp_list_state.dart';
import 'package:safebox/features/otp/application/otp_scan_controller.dart';
import 'package:safebox/features/otp/presentation/scan/otp_scan_flow.dart';
import 'package:safebox/features/otp/presentation/scan/otp_scan_messages.dart';
import 'package:safebox/features/otp/presentation/scan/widgets/otp_qr_confirm_dialog.dart';

/// Локальные кнопки вкладки «OTP» для заголовочного ряда оболочки.
/// QR-сканирование доступно ВСЕГДА на мобильных (это основной способ
/// добавления первой записи); selection и «удалить всё» — только при
/// непустом списке.
class OtpAppBarActions extends ConsumerWidget {
  const OtpAppBarActions({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(otpListControllerProvider.notifier);
    final count = ref.watch(
      otpListControllerProvider.select(
        (s) => s.value is OtpListLoaded
            ? (s.value as OtpListLoaded).items.length
            : 0,
      ),
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (PlatformExtensions.isMobile)
          IconButton(
            icon: const Icon(Icons.qr_code_scanner),
            tooltip: context.l10n.otpScanQr,
            onPressed: () => _scanQr(context, ref),
          ),
        if (count > 0) ...[
          IconButton(
            icon: const Icon(Icons.checklist_outlined),
            tooltip: context.l10n.selection,
            onPressed: controller.toggleSelectionMode,
          ),
          IconButton(
            icon: const Icon(Icons.delete_forever),
            color: Theme.of(context).colorScheme.error,
            tooltip: context.l10n.otpDelete,
            onPressed: () => _confirmDeleteAll(context, controller, count),
          ),
        ],
      ],
    );
  }

  Future<void> _scanQr(BuildContext context, WidgetRef ref) async {
    final params = await scanOtpQr(context, ref);
    if (!context.mounted || params == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => OtpQrConfirmDialog(
        issuer: params.issuer,
        account: params.account,
        algorithmLabel: otpAlgorithmLabel(context.l10n, params.algorithm),
        digits: params.digits,
        periodSeconds: params.periodSeconds,
      ),
    );
    if (!context.mounted || confirmed != true) return;
    final errorKey = await ref
        .read(otpScanControllerProvider.notifier)
        .save(params);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          errorKey == null
              ? context.l10n.otpQrAdded
              : otpScanErrorMessage(context.l10n, errorKey),
        ),
      ),
    );
  }

  Future<void> _confirmDeleteAll(
    BuildContext context,
    OtpListController controller,
    int count,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.otpDeleteAllConfirmTitle),
        content: Text(context.l10n.otpDeleteAllConfirmMessage(count)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton.tonal(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(context.l10n.otpDelete),
          ),
        ],
      ),
    );
    if (!context.mounted || ok != true) return;
    controller.deleteAll();
  }
}
