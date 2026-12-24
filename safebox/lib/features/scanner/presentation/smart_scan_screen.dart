import 'dart:async';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/app/providers/contracts.dart';
import 'package:safebox/core/utils/platform_extensions.dart';
import 'package:safebox/features/scanner/application/smart_scan_controller.dart';
import 'package:safebox/features/scanner/application/smart_scan_state.dart';
import 'package:safebox/shared/widgets/qr_scaner_view.dart';

class SmartScanScreen extends ConsumerStatefulWidget {
  const SmartScanScreen({super.key});

  @override
  ConsumerState<SmartScanScreen> createState() => _SmartScanScreenState();
}

class _SmartScanScreenState extends ConsumerState<SmartScanScreen> {
  bool _decoding = false;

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

  @override
  Widget build(BuildContext context) {
    ref.listen<SmartScanState>(smartScanControllerProvider, (_, next) {
      switch (next) {
        case SmartScanDetected(:final payload):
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
    return QrScannerView(
      title: context.l10n.scanTitle,
      overlay: const QrScanOverlay(),
      onRaw: (raw) {
        ref.read(smartScanControllerProvider.notifier).onRaw(raw);
        // Останавливаем только при распознанном payload (детект в слушателе).
        final state = ref.read(smartScanControllerProvider);
        return state is SmartScanDetected;
      },
    );
  }
}
