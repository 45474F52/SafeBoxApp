import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/core/utils/platform_extensions.dart';
import 'package:safebox/shared/widgets/qr_scaner_view.dart';

/// Только камера: возвращает сырую строку через pop. Разбор — в контроллере.
class OtpScanScreen extends ConsumerWidget {
  const OtpScanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!PlatformExtensions.isMobile) {
      return Scaffold(
        appBar: AppBar(title: Text(context.l10n.otpScanTitle)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Text(
              context.l10n.otpScanDesktopUnavailable,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }
    return QrScannerView(
      title: context.l10n.otpScanTitle,
      overlay: QrScanOverlay(hint: context.l10n.otpScanHint),
      onRaw: (raw) {
        Navigator.of(context).pop(raw);
        return true;
      },
    );
  }
}
