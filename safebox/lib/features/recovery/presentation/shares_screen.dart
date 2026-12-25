import 'dart:convert';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/app/providers/contracts.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/core/utils/platform_extensions.dart';
import 'package:safebox/core/utils/sensitive.dart';
import 'package:safebox/features/recovery/application/emergency_setup_controller.dart';
import 'package:safebox/features/recovery/presentation/widgets/recovery_kit_download_button.dart';
import 'package:safebox/shared/layout/responsive_builder.dart';
import 'package:safebox/shared/theme/app_typography.dart';
import 'package:safebox/shared/widgets/app_card.dart';
import 'package:share_plus/share_plus.dart';

class SharesScreen extends ConsumerStatefulWidget {
  const SharesScreen({super.key});

  @override
  ConsumerState<SharesScreen> createState() => _SharesScreenState();
}

class _SharesScreenState extends ConsumerState<SharesScreen> {
  final Map<int, GlobalKey> _qrKeys = {
    for (var i = 0; i < 9; i++) i: GlobalKey(),
  };

  bool _isBusy = false;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(emergencySetupControllerProvider);
    if (!state.hasGenerated) {
      return Scaffold(
        appBar: AppBar(title: Text(context.l10n.sharesTitle)),
        body: Center(child: Text(context.l10n.emergencyNotConfigured)),
      );
    }
    final shares = state.shares;
    final threshold = state.generatedThreshold;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.sharesTitle),
        actions: [
          if (PlatformExtensions.isMobile)
            IconButton(
              icon: _isBusy
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.share),
              tooltip: context.l10n.shareQrs,
              onPressed: _isBusy
                  ? null
                  : () => _guard(() => _shareAll(shares, threshold)),
            ),
        ],
      ),
      body: CenteredFormLayout(
        maxWidth: 720,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Icon(
                    Icons.check_circle,
                    color: Theme.of(context).colorScheme.primary,
                    size: 48,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    context.l10n.qrGenerated(shares.length),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    context.l10n.neededSharesCount(threshold),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: AppCard(
                  child: Row(
                    children: [
                      Icon(
                        Icons.warning_amber_rounded,
                        color: Theme.of(context).colorScheme.error,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          context.l10n.sharesWarning(threshold, shares.length),
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: shares.length,
                itemBuilder: (context, index) {
                  return _ShareCard(
                    index: index,
                    share: shares[index].value,
                    qrKey: _qrKeys[index]!,
                    isBusy: _isBusy,
                    onCopyText: () =>
                        _guard(() => _copyText(shares[index].value)),
                    onShareText: () =>
                        _guard(() => _shareText(index, shares[index].value)),
                    onSavePng: () =>
                        _guard(() => _savePng(index, shares[index].value)),
                    onSharePng: PlatformExtensions.isMobile
                        ? () => _guard(
                            () => _sharePng(index, shares[index].value),
                          )
                        : null,
                    onSaveTxt: () =>
                        _guard(() => _saveTxt(index, shares[index].value)),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  RecoveryKitDownloadButton(
                    shares: shares,
                    threshold: threshold,
                  ),
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed: _isBusy ? null : () => context.pop(),
                    child: Text(context.l10n.commonDone),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _guard(Future<void> Function() action) async {
    if (_isBusy) return;
    setState(() => _isBusy = true);
    try {
      await action();
    } catch (e) {
      if (mounted) {
        _toast(context.l10n.shareFailed, isError: true);
      }
    } finally {
      if (mounted) {
        setState(() => _isBusy = false);
      }
    }
  }

  Future<void> _copyText(String value) async {
    await Clipboard.setData(ClipboardData(text: value));
  }

  Future<void> _shareText(int index, String value) async {
    await SharePlus.instance.share(
      ShareParams(
        title: context.l10n.emergencyShareTitle(index + 1),
        text: value,
      ),
    );
  }

  Future<Uint8List> _renderPng(int index) async {
    final ctx = _qrKeys[index]?.currentContext;
    if (ctx == null) throw StateError('QR not rendered');
    final boundary = ctx.findRenderObject() as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 3.0);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    final bytes = byteData?.buffer.asUint8List();
    if (bytes == null || bytes.isEmpty) throw StateError('QR PNG empty');
    return bytes;
  }

  Future<void> _savePng(int index, String data) async {
    try {
      final png = await _renderPng(index);
      final saved = await ref
          .read(fileSaveServiceProvider)
          .saveFile(
            suggestedName: 'safebox-share-${index + 1}',
            extension: 'png',
            bytes: png,
          );
      if (saved) return;
    } catch (e) {
      AppLogger.error('QR PNG save failed (${e.runtimeType})');
    }
    await _saveTxt(index, data);
  }

  Future<void> _saveTxt(int index, String data) async {
    final saved = await ref
        .read(fileSaveServiceProvider)
        .saveFile(
          suggestedName: 'safebox-share-${index + 1}',
          extension: 'txt',
          bytes: Uint8List.fromList(utf8.encode(data)),
        );
    if (!saved) throw StateError('txt save cancelled/failed');
  }

  Future<void> _sharePng(int index, String data) async {
    final title = context.l10n.emergencyShareTitle(index + 1);
    final png = await _renderPng(index);
    await SharePlus.instance.share(
      ShareParams(
        title: title,
        text: data,
        files: [
          XFile.fromData(
            png,
            mimeType: 'image/png',
            name: 'safebox-share-${index + 1}.png',
          ),
        ],
      ),
    );
  }

  Future<void> _shareAll(List<Sensitive<String>> shares, int threshold) async {
    final text = shares.map((s) => s.value).join('\n');
    await SharePlus.instance.share(
      ShareParams(
        title: context.l10n.emergencySharesTitle,
        text:
            '${context.l10n.sharesShareAllText(shares.length, threshold)}\n$text',
      ),
    );
  }

  void _toast(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError
            ? Theme.of(context).colorScheme.errorContainer
            : Theme.of(context).colorScheme.primaryContainer,
      ),
    );
  }
}

class _ShareCard extends StatelessWidget {
  const _ShareCard({
    required this.index,
    required this.share,
    required this.qrKey,
    required this.isBusy,
    required this.onCopyText,
    required this.onShareText,
    required this.onSavePng,
    required this.onSaveTxt,
    this.onSharePng,
  });

  final int index;
  final String share;
  final GlobalKey qrKey;
  final bool isBusy;
  final VoidCallback onCopyText, onShareText, onSavePng, onSaveTxt;
  final VoidCallback? onSharePng;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: AppCard(
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(child: Text('${index + 1}')),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.l10n.emergencyShareItem(index + 1),
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          context.l10n.storeInSecureLocation(index + 1),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            RepaintBoundary(
              key: qrKey,
              child: Container(
                color: Colors.white,
                padding: const EdgeInsets.all(16),
                child: QrImageView(
                  data: share,
                  version: QrVersions.auto,
                  size: 200,
                  backgroundColor: Colors.white,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SelectableText(
                share,
                maxLines: 3,
                style: AppTypography.mono(context),
                textAlign: TextAlign.center,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  OutlinedButton.icon(
                    onPressed: isBusy ? null : onCopyText,
                    icon: const Icon(Icons.copy_outlined),
                    label: Text(context.l10n.copy),
                  ),
                  OutlinedButton.icon(
                    onPressed: isBusy ? null : onShareText,
                    icon: const Icon(Icons.share_outlined),
                    label: Text(context.l10n.shareText),
                  ),
                  OutlinedButton.icon(
                    onPressed: isBusy ? null : onSavePng,
                    icon: const Icon(Icons.download_outlined),
                    label: Text(context.l10n.savePng),
                  ),
                  OutlinedButton.icon(
                    onPressed: isBusy ? null : onSaveTxt,
                    icon: const Icon(Icons.description_outlined),
                    label: Text(context.l10n.saveTxt),
                  ),
                  if (onSharePng != null)
                    OutlinedButton.icon(
                      onPressed: isBusy ? null : onSharePng,
                      icon: const Icon(Icons.qr_code),
                      label: Text(context.l10n.sharePng),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
