import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/app/providers/providers.dart';
import 'package:safebox/domain/session/vault_busy.dart';

/// Прицел + подсказка. Жесты не перехватывает.
class QrScanOverlay extends StatelessWidget {
  const QrScanOverlay({super.key, this.hint});
  final String? hint;
  static const _frameSize = 240.0;
  static const _frameRadius = 16.0;
  static const _frameStroke = 2.0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return IgnorePointer(
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: _frameSize,
              height: _frameSize,
              decoration: BoxDecoration(
                border: Border.all(color: scheme.primary, width: _frameStroke),
                borderRadius: BorderRadius.circular(_frameRadius),
              ),
            ),
            if (hint != null) ...[
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: scheme.inverseSurface.withAlpha(180),
                    borderRadius: BorderRadius.circular(_frameRadius),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Text(
                      hint!,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: scheme.onInverseSurface,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Единый экран ошибки камеры (М2 + С10).
class QrScanErrorView extends StatelessWidget {
  const QrScanErrorView({super.key, required this.error});
  final MobileScannerException error;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final message = switch (error.errorCode) {
      MobileScannerErrorCode.permissionDenied =>
        context.l10n.otpScanPermissionDenied,
      MobileScannerErrorCode.unsupported => context.l10n.otpScanUnsupported,
      _ => context.l10n.otpScanCameraError,
    };
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.no_photography_outlined, size: 64, color: scheme.error),
            const SizedBox(height: 16),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(context.l10n.close),
            ),
          ],
        ),
      ),
    );
  }
}

/// Единый мобильный сканер: камера + torch + switch + busy + overlay + error.
/// [onRaw] возвращает true → остановить сканирование.
class QrScannerView extends ConsumerStatefulWidget {
  const QrScannerView({
    super.key,
    required this.title,
    required this.onRaw,
    this.overlay,
    this.formats = const [BarcodeFormat.qrCode],
    this.acquireBusy = true,
  });

  final String title;
  final bool Function(String raw) onRaw;
  final Widget? overlay;
  final List<BarcodeFormat> formats;
  final bool acquireBusy;

  @override
  ConsumerState<QrScannerView> createState() => _QrScannerViewState();
}

class _QrScannerViewState extends ConsumerState<QrScannerView> {
  late final MobileScannerController _scanner = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    formats: widget.formats,
  );
  VaultBusyController? _busy;
  bool _busyAcquired = false;
  bool _stopped = false;
  bool _torchOn = false;

  @override
  void initState() {
    super.initState();
    if (!widget.acquireBusy) return;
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
    if (_stopped) return;
    for (final barcode in capture.barcodes) {
      final raw = barcode.rawValue;
      if (raw == null || raw.isEmpty) continue;
      if (widget.onRaw(raw)) {
        _stopped = true;
        unawaited(_scanner.stop());
      }
      return;
    }
  }

  Future<void> _toggleTorch() async {
    final messenger = ScaffoldMessenger.of(context);
    final message = context.l10n.otpScanTorchUnavailable;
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
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.otpScanCameraError)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          IconButton(
            tooltip: context.l10n.otpScanTorch,
            icon: Icon(_torchOn ? Icons.flash_on : Icons.flash_off),
            onPressed: _toggleTorch,
          ),
          IconButton(
            tooltip: context.l10n.otpScanSwitchCamera,
            icon: const Icon(Icons.cameraswitch_outlined),
            onPressed: _switchCamera,
          ),
        ],
      ),
      body: MobileScanner(
        controller: _scanner,
        onDetect: _onDetect,
        overlayBuilder: widget.overlay == null
            ? null
            : (context, constraints) => widget.overlay!,
        errorBuilder: (context, error) => QrScanErrorView(error: error),
      ),
    );
  }
}
