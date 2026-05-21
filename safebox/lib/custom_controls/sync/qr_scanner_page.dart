import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:safebox/l10n/strings.dart';
import 'package:safebox/services/helpers/platform_extensions.dart';
import 'package:safebox/services/helpers/snackbar_provider.dart';
import 'package:safebox/services/log/app_logger.dart';
import 'package:safebox/services/sync/discoverer.dart';

class QrScannerPage extends StatelessWidget {
  const QrScannerPage({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(strings.qrScanning)),
      body: PlatformExtensions.isMobile
          ? MobileScanner(
              onDetect: (capture) {
                final barcode = capture.barcodes.first;
                final rawValue = barcode.rawValue;

                if (rawValue != null &&
                    rawValue.startsWith(Discoverer.greetingMsg)) {
                  final device = Discoverer.parseMsg(rawValue);
                  Navigator.pop(context, device);
                } else {
                  Navigator.pop(context, null);
                }
              },
              onDetectError: (error, stackTrace) {
                AppLogger.error('QR-code scanning error: $error\n\nSTACKTRACE:\n$stackTrace');
                SnackBarProvider.showError(context, 'QR-code scanning error: $error');
              },
            )
          : Center(child: Text(strings.qrScanningNotSupported)),
    );
  }
}
