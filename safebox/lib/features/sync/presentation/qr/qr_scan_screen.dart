import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/core/utils/platform_extensions.dart';
import 'package:safebox/data/sync/pairing/qr_pairing_payload.dart';
import 'package:safebox/data/sync/qr_image_decoder.dart';
import 'package:safebox/domain/session/vault_busy.dart';
import 'package:safebox/features/sync/presentation/qr/qr_import_view.dart';
import 'package:safebox/features/sync/presentation/qr/qr_scan_error_view.dart';
import 'package:safebox/features/sync/presentation/qr/qr_scan_overlay.dart';

/// Камера (mobile) / импорт изображения (desktop).
/// Возвращает QrPairingPayload через pop; сопряжение запускает SyncScreen.
class QrScanScreen extends ConsumerStatefulWidget {
  const QrScanScreen({super.key});

  @override
  ConsumerState<QrScanScreen> createState() => _QrScanScreenState();
}

class _QrScanScreenState extends ConsumerState<QrScanScreen> {
  final _scanner = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    formats: const [BarcodeFormat.qrCode],
  );

  VaultBusyController? _busy;
  bool _busyAcquired = false;
  bool _handled = false;
  bool _torchOn = false;
  bool _decoding = false;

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
      final payload = QrPairingPayload.tryParse(raw);
      if (payload == null) {
        _showInvalid();
        return;
      }
      _handled = true;
      unawaited(_scanner.stop());
      Navigator.of(context).pop(payload);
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
      _showInvalid();
      return;
    }
    setState(() => _decoding = true);
    final raw = await QrImageDecoder.decode(bytes);
    if (!mounted) return;
    setState(() => _decoding = false);
    final payload = raw == null ? null : QrPairingPayload.tryParse(raw);
    if (payload == null) {
      _showInvalid();
      return;
    }
    Navigator.of(context).pop(payload);
  }

  void _showInvalid() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context).syncQrInvalid)),
    );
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
        SnackBar(content: Text(AppLocalizations.of(context).syncQrCameraError)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (!PlatformExtensions.isMobile) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.syncQrImportTitle)),
        body: QrImportView(busy: _decoding, onPick: _pickImage),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.syncQrScanTitle),
        actions: [
          IconButton(
            tooltip: l10n.syncQrTorch,
            icon: Icon(_torchOn ? Icons.flash_on : Icons.flash_off),
            onPressed: _toggleTorch,
          ),
          IconButton(
            tooltip: l10n.syncQrSwitchCamera,
            icon: const Icon(Icons.cameraswitch_outlined),
            onPressed: _switchCamera,
          ),
        ],
      ),
      body: MobileScanner(
        controller: _scanner,
        onDetect: _onDetect,
        overlayBuilder: (context, constraints) => const QrScanOverlay(),
        errorBuilder: (context, error) => QrScanErrorView(error: error),
      ),
    );
  }
}
