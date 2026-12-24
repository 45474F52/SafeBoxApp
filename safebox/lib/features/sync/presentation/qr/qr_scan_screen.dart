import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/core/utils/platform_extensions.dart';
import 'package:safebox/data/sync/pairing/qr_pairing_payload.dart';
import 'package:safebox/data/sync/qr_image_decoder.dart';
import 'package:safebox/features/sync/presentation/qr/qr_import_view.dart';
import 'package:safebox/shared/widgets/qr_scaner_view.dart';

class QrScanScreen extends ConsumerStatefulWidget {
  const QrScanScreen({super.key});

  @override
  ConsumerState<QrScanScreen> createState() => _QrScanScreenState();
}

class _QrScanScreenState extends ConsumerState<QrScanScreen> {
  bool _decoding = false;

  void _handleRaw(String raw) {
    final payload = QrPairingPayload.tryParse(raw);
    if (payload == null) {
      _showInvalid();
      return;
    }
    Navigator.of(context).pop(payload);
  }

  void _showInvalid() {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(context.l10n.syncQrInvalid)));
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

  @override
  Widget build(BuildContext context) {
    if (!PlatformExtensions.isMobile) {
      return Scaffold(
        appBar: AppBar(title: Text(context.l10n.syncQrImportTitle)),
        body: QrImportView(busy: _decoding, onPick: _pickImage),
      );
    }
    return QrScannerView(
      title: context.l10n.syncQrScanTitle,
      overlay: QrScanOverlay(hint: context.l10n.syncQrScanHint),
      onRaw: (raw) {
        _handleRaw(raw);
        return true;
      },
    );
  }
}
