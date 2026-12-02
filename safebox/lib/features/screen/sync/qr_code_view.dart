import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:safebox/shared/custom_controls/disabled_widget.dart';
import 'package:safebox/shared/custom_controls/sync/qr_scanner_page.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/domain/entities/device.dart';
import 'package:safebox/core/utils/platform_extensions.dart';
import 'package:safebox/data/sync/pairing/device_info_service.dart';
import 'package:safebox/data/sync/transport/discoverer.dart';
import 'package:safebox/presentation/theme/design_tokens.dart';
import 'package:safebox/app/theme/app_colors.dart';

final class QrCodeView extends StatefulWidget {
  const QrCodeView({super.key});

  @override
  State<StatefulWidget> createState() => _QrCodeViewState();
}

final class _QrCodeViewState extends State<QrCodeView> {
  Device? _currentDevice;

  @override
  void initState() {
    super.initState();
    _loadDevice();
  }

  void _loadDevice() async {
    final device = await DeviceInfoService.getCurrentDeviceRecord();
    setState(() => _currentDevice = device);
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(strings.qrCode)),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_currentDevice != null &&
                _currentDevice!.lastIp.isNotEmpty) ...[
              QrImageView(
                data: Discoverer.generateMessage(
                  Discoverer.greetingMsg,
                  _currentDevice!,
                ),
                size: 250.0,
                backgroundColor: Colors.white,
                semanticsLabel: strings.qrSemantics,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                strings.myIP(_currentDevice!.lastIp),
                style: AppTextStyles.caption.copyWith(
                  color: context.colors.textSecondary,
                ),
              ),
            ] else
              const CircularProgressIndicator(),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: DisabledWidget(
                text: strings.notAllowedMsg,
                description: strings.qrScanningNotSupported,
                useBottomPadding: false,
                textOnTop: true,
                borderColor: Colors.transparent,
                isActive: PlatformExtensions.isMobile,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 60),
                  ),
                  icon: const Icon(Icons.qr_code_scanner, size: AppIconSize.xl),
                  label: Text(
                    strings.scanSomeoneElseQr,
                    style: AppTextStyles.body,
                  ),
                  onPressed: () => _openScanner(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openScanner(BuildContext context) async {
    final device = await Navigator.of(context).push<Device>(
      MaterialPageRoute(builder: (context) => const QrScannerPage()),
    );
    if ((device != null && device.lastIp.isNotEmpty) && context.mounted) {
      Navigator.pop(context, device);
    }
  }
}
