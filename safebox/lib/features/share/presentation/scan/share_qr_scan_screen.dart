import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/core/utils/platform_extensions.dart';
import 'package:safebox/domain/session/vault_busy.dart';

class ShareQrScanScreen extends ConsumerStatefulWidget {
  const ShareQrScanScreen({super.key});

  @override
  ConsumerState<ShareQrScanScreen> createState() => _ShareQrScanScreenState();
}

class _ShareQrScanScreenState extends ConsumerState<ShareQrScanScreen> {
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
      final raw = barcode.rawValue;
      if (raw == null || raw.isEmpty) continue;
      _handled = true;
      unawaited(_scanner.stop());
      Navigator.of(context).pop(raw);
      return;
    }
  }

  Future<void> _toggleTorch() async {
    final messenger = ScaffoldMessenger.of(context);
    final message = AppLocalizations.of(context).syncQrTorchUnavailable;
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
          content: Text(AppLocalizations.of(context).shareQrCameraError),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    if (!PlatformExtensions.isMobile) {
      return Scaffold(
        appBar: AppBar(title: Text(s.shareScanTitle)),
        body: Center(child: Text(s.shareQrCameraError)),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(s.shareScanTitle),
        actions: [
          IconButton(
            tooltip: s.syncQrTorch,
            icon: Icon(_torchOn ? Icons.flash_on : Icons.flash_off),
            onPressed: _toggleTorch,
          ),
          IconButton(
            tooltip: s.syncQrSwitchCamera,
            icon: const Icon(Icons.cameraswitch_outlined),
            onPressed: _switchCamera,
          ),
        ],
      ),
      body: MobileScanner(
        controller: _scanner,
        onDetect: _onDetect,
        errorBuilder: (context, error) =>
            Center(child: Text(s.shareQrCameraError)),
      ),
    );
  }
}
