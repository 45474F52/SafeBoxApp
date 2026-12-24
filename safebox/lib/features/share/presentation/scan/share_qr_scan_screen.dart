import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/core/utils/platform_extensions.dart';
import 'package:safebox/shared/widgets/qr_scaner_view.dart';

class ShareQrScanScreen extends ConsumerWidget {
  const ShareQrScanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!PlatformExtensions.isMobile) {
      return Scaffold(
        appBar: AppBar(title: Text(context.l10n.shareScanTitle)),
        body: Center(child: Text(context.l10n.shareQrCameraError)),
      );
    }
    return QrScannerView(
      title: context.l10n.shareScanTitle,
      onRaw: (raw) {
        Navigator.of(context).pop(raw);
        return true;
      },
    );
  }
}
