import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/core/utils/platform_extensions.dart';
import 'package:safebox/domain/session/vault_busy.dart';
import 'package:safebox/features/otp/presentation/scan/widgets/otp_scan_error_view.dart';
import 'package:safebox/features/otp/presentation/scan/widgets/otp_scan_overlay.dart';

/// Только камера: возвращает сырую строку через pop.
/// Разбор и сохранение — в OtpScanController.
class OtpScanScreen extends ConsumerStatefulWidget {
  const OtpScanScreen({super.key});

  @override
  ConsumerState<OtpScanScreen> createState() => _OtpScanScreenState();
}

class _OtpScanScreenState extends ConsumerState<OtpScanScreen> {
  final _scanner = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    formats: const [BarcodeFormat.qrCode],
  );

  VaultBusyController? _busy;
  bool _busyAcquired = false;
  bool _handled = false;
  bool _torchOn = false;

  @override
  void initState() {
    super.initState();
    if (!PlatformExtensions.isMobile) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final busy = ref.read(vaultBusyProvider.notifier);
      busy.begin();
      _busy = busy;
      _busyAcquired = true;
    });
  }

  @override
  void dispose() {
    final busy = _busy;
    if (_busyAcquired && busy != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => busy.end());
    }
    unawaited(_scanner.dispose());
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_handled) return;
    for (final barcode in capture.barcodes) {
      final value = barcode.rawValue;
      if (value == null || value.isEmpty) continue;
      _handled = true;
      unawaited(_scanner.stop());
      Navigator.of(context).pop(value);
      return;
    }
  }

  Future<void> _toggleTorch() async {
    final messenger = ScaffoldMessenger.of(context);
    final message = AppLocalizations.of(context).otpScanTorchUnavailable;
    try {
      await _scanner.toggleTorch();
      if (!mounted) return;
      setState(() => _torchOn = !_torchOn);
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<void> _switchCamera() async {
    try {
      await _scanner.switchCamera();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).otpScanCameraError),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final title = Text(s.otpScanTitle);

    if (!PlatformExtensions.isMobile) {
      return Scaffold(
        appBar: AppBar(title: title),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Text(
              s.otpScanDesktopUnavailable,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: title,
        actions: [
          IconButton(
            tooltip: s.otpScanTorch,
            icon: Icon(_torchOn ? Icons.flash_on : Icons.flash_off),
            onPressed: _toggleTorch,
          ),
          IconButton(
            tooltip: s.otpScanSwitchCamera,
            icon: const Icon(Icons.cameraswitch_outlined),
            onPressed: _switchCamera,
          ),
        ],
      ),
      body: MobileScanner(
        controller: _scanner,
        onDetect: _onDetect,
        overlayBuilder: (context, constraints) => const OtpScanOverlay(),
        errorBuilder: (context, error) => OtpScanErrorView(error: error),
      ),
    );
  }
}
