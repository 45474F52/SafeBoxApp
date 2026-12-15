import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/core/utils/platform_extensions.dart';
import 'package:safebox/domain/entities/vault_entity_type.dart';
import 'package:safebox/features/share/application/share_receive_controller.dart';
import 'package:safebox/features/share/application/share_receive_view_state.dart';
import 'package:safebox/shared/layout/responsive_builder.dart';
import 'package:safebox/shared/widgets/app_secure_field.dart';

class ShareReceiveScreen extends ConsumerStatefulWidget {
  final String? initialPayload;

  const ShareReceiveScreen({super.key, this.initialPayload});

  @override
  ConsumerState<ShareReceiveScreen> createState() => _ShareReceiveScreenState();
}

class _ShareReceiveScreenState extends ConsumerState<ShareReceiveScreen> {
  final _keyCtl = TextEditingController();
  bool _keyPresent = false;

  @override
  void initState() {
    super.initState();
    _keyCtl.addListener(() {
      final has = _keyCtl.text.trim().isNotEmpty;
      if (has != _keyPresent) setState(() => _keyPresent = has);
    });

    final raw = widget.initialPayload;
    if (raw == null || raw.isEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(shareReceiveControllerProvider.notifier).setQrData(raw);
    });
  }

  @override
  void dispose() {
    _keyCtl.dispose();
    super.dispose();
  }

  void _handleStateChange(
    ShareReceiveViewState? prev,
    ShareReceiveViewState next,
  ) {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);

    if (next.errorMessageKey != null &&
        prev?.errorMessageKey != next.errorMessageKey) {
      messenger.showSnackBar(
        SnackBar(content: Text(_resolveError(next.errorMessageKey!))),
      );
      ref.read(shareReceiveControllerProvider.notifier).dismissError();
    }
    if (next.received != null && prev?.received == null) {
      _keyCtl.clear();
    }
    if (next.isSaved && !(prev?.isSaved ?? false)) {
      messenger.showSnackBar(SnackBar(content: Text(context.l10n.shareSaved)));
      Navigator.of(context).pop();
    }
  }

  String _resolveError(String key) => switch (key) {
    'shareExpired' => context.l10n.shareExpired,
    'shareWrongKey' => context.l10n.shareWrongKey,
    'shareSaveFailed' => context.l10n.shareSaveFailed,
    'shareQrDecodeFailed' => context.l10n.shareQrDecodeFailed,
    _ => context.l10n.shareInvalidQr,
  };

  Future<void> _scan() async {
    final raw = await context.push<String>('/vault/share/scan');
    if (!mounted || raw == null || raw.isEmpty) return;
    ref.read(shareReceiveControllerProvider.notifier).setQrData(raw);
  }

  Future<void> _pickAndDecodeImage() async {
    if (!mounted) return;
    try {
      final files = await FilePickerPlatform.instance.pickFiles(
        type: FileType.image,
      );
      if (!mounted || files.isEmpty) return;

      final path = files.first.path;
      if (path == null || path.isEmpty) return;

      await ref
          .read(shareReceiveControllerProvider.notifier)
          .decodeQrFromImage(path);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.shareImagePickFailed)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<ShareReceiveViewState>(
      shareReceiveControllerProvider,
      (prev, next) => _handleStateChange(prev, next),
    );
    final state = ref.watch(shareReceiveControllerProvider);
    final ctl = ref.read(shareReceiveControllerProvider.notifier);
    final received = state.received;
    final isMobile = PlatformExtensions.isMobile;

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.shareReceiveTitle)),
      body: CenteredScrollLayout(
        maxWidth: 600,
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            AppSecureField(
              controller: _keyCtl,
              label: context.l10n.shareKeyField,
              onChanged: (_) {},
            ),
            const SizedBox(height: 16),
            if (isMobile)
              OutlinedButton.icon(
                onPressed: state.isBusy ? null : _scan,
                icon: const Icon(Icons.qr_code_scanner),
                label: Text(context.l10n.shareScanQr),
              )
            else ...[
              OutlinedButton.icon(
                onPressed: state.isBusy ? null : _pickAndDecodeImage,
                icon: const Icon(Icons.image_outlined),
                label: Text(context.l10n.sharePickQrImage),
              ),
              const SizedBox(height: 8),
              Text(
                context.l10n.sharePickQrImageHint,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            if (state.qrData != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.check_circle, size: 18),
                  const SizedBox(width: 8),
                  Text(context.l10n.shareQrCaptured),
                ],
              ),
            ],
            const SizedBox(height: 16),
            FilledButton(
              onPressed: state.canDecrypt && _keyPresent
                  ? () => ctl.decrypt(_keyCtl.text)
                  : null,
              child: state.isBusy && received == null
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(context.l10n.shareDecrypt),
            ),
            if (received != null) ...[
              const SizedBox(height: 24),
              Text(
                context.l10n.sharePreviewTitle,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              Card(
                child: ListTile(
                  leading: Icon(_iconFor(received.entityType)),
                  title: Text(received.title),
                  subtitle: Text(
                    received.subtitle ??
                        _typeLabel(context.l10n, received.entityType),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: state.isBusy ? null : ctl.save,
                child: state.isBusy
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(context.l10n.shareSave),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

IconData _iconFor(VaultEntityType type) => switch (type) {
  VaultEntityType.password => Icons.password,
  VaultEntityType.card => Icons.credit_card,
  VaultEntityType.note => Icons.sticky_note_2_outlined,
  VaultEntityType.identity => Icons.badge_outlined,
  VaultEntityType.otp => Icons.timer_outlined,
};

String _typeLabel(AppLocalizations s, VaultEntityType type) => switch (type) {
  VaultEntityType.password => s.shareTypePassword,
  VaultEntityType.card => s.shareTypeCard,
  VaultEntityType.note => s.shareTypeNote,
  VaultEntityType.identity => s.shareTypeIdentity,
  VaultEntityType.otp => s.shareTypeOtp,
};
