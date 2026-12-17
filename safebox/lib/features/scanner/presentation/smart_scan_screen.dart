import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/app/providers/contracts.dart';
import 'package:safebox/app/providers/providers.dart';
import 'package:safebox/core/utils/platform_extensions.dart';
import 'package:safebox/domain/session/vault_busy.dart';
import 'package:safebox/features/scanner/application/smart_scan_controller.dart';
import 'package:safebox/features/scanner/application/smart_scan_state.dart';
import 'package:safebox/features/sync/presentation/qr/qr_scan_overlay.dart';

/// Универсальный сканер: камера (mobile) / импорт изображения (desktop).
/// Возвращает QrPayload через pop; куда идти — решает app/ScanDispatcher.
class SmartScanScreen extends ConsumerStatefulWidget {
  const SmartScanScreen({super.key});

  @override
  ConsumerState<SmartScanScreen> createState() => _SmartScanScreenState();
}

class _SmartScanScreenState extends ConsumerState<SmartScanScreen> {
  MobileScannerController? _scanner;
  VaultBusyController? _busy;
  bool _busyAcquired = false;
  bool _torchOn = false;
  bool _decoding = false;

  @override
  void initState() {
    super.initState();
    if (!PlatformExtensions.isMobile) return;
    _scanner = MobileScannerController(
      detectionSpeed: DetectionSpeed.noDuplicates,
      formats: const [BarcodeFormat.qrCode],
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final busy = ref.read(vaultBusyProvider.notifier)..begin();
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
    unawaited(_scanner?.dispose());
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    for (final barcode in capture.barcodes) {
      final raw = barcode.rawValue;
      if (raw == null || raw.isEmpty) continue;
      ref.read(smartScanControllerProvider.notifier).onRaw(raw);
      return;
    }
  }

  Future<void> _pickImage() async {
    if (_decoding) return;
    final result = await FilePickerPlatform.instance.pickFiles(
      type: FileType.image,
    );
    if (!mounted || result.isEmpty) return;
    final bytes = await result.single.readAsBytes();
    if (bytes.isEmpty) {
      ref.read(smartScanControllerProvider.notifier).onRaw(null);
      return;
    }
    setState(() => _decoding = true);
    final raw = await ref.read(qrDecoderProvider).decode(bytes);
    if (!mounted) return;
    setState(() => _decoding = false);
    ref.read(smartScanControllerProvider.notifier).onRaw(raw);
  }

  Future<void> _toggleTorch() async {
    final messenger = ScaffoldMessenger.of(context);
    final message = context.l10n.scanTorchUnavailable;
    try {
      await _scanner?.toggleTorch();
      if (!mounted) return;
      setState(() => _torchOn = !_torchOn);
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<void> _switchCamera() async {
    try {
      await _scanner?.switchCamera();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.scanCameraError)));
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<SmartScanState>(smartScanControllerProvider, (_, next) {
      switch (next) {
        case SmartScanDetected(:final payload):
          unawaited(_scanner?.stop());
          Navigator.of(context).pop(payload);
        case SmartScanUnrecognized():
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.l10n.scanUnrecognized)),
          );
          ref.read(smartScanControllerProvider.notifier).resume();
        case SmartScanScanning():
          break;
      }
    });

    if (!PlatformExtensions.isMobile) {
      return Scaffold(
        appBar: AppBar(title: Text(context.l10n.scanTitle)),
        body: Center(
          child: _decoding
              ? const CircularProgressIndicator()
              : FilledButton.icon(
                  icon: const Icon(Icons.image_outlined),
                  label: Text(context.l10n.scanImportImage),
                  onPressed: _pickImage,
                ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.scanTitle),
        actions: [
          IconButton(
            tooltip: context.l10n.scanTorch,
            icon: Icon(_torchOn ? Icons.flash_on : Icons.flash_off),
            onPressed: _toggleTorch,
          ),
          IconButton(
            tooltip: context.l10n.scanSwitchCamera,
            icon: const Icon(Icons.cameraswitch_outlined),
            onPressed: _switchCamera,
          ),
        ],
      ),
      body: MobileScanner(
        controller: _scanner!,
        onDetect: _onDetect,
        overlayBuilder: (context, constraints) => const QrScanOverlay(),
        errorBuilder: (context, error) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              context.l10n.scanCameraError,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}
