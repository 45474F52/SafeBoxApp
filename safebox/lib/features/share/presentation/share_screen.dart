import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/core/error/share_exception.dart';
import 'package:safebox/domain/entities/share_ticket.dart';
import 'package:safebox/features/share/application/share_controller.dart';
import 'package:safebox/features/share/presentation/widgets/share_error_view.dart';
import 'package:safebox/features/share/presentation/widgets/share_qr_content.dart';

class ShareScreen extends ConsumerStatefulWidget {
  const ShareScreen({
    super.key,
    required this.entityType,
    required this.entityId,
  });

  final String entityType;
  final String entityId;

  @override
  ConsumerState<ShareScreen> createState() => _ShareScreenState();
}

class _ShareScreenState extends ConsumerState<ShareScreen> {
  Timer? _ticker;

  ShareArgs get _args =>
      (entityType: widget.entityType, entityId: widget.entityId);

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
    // Ticket (qrData + ключ) уничтожается autoDispose-провайдером при pop.
  }

  void _startTicker(ShareTicket ticket) {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (!ticket.expiresAt.isAfter(DateTime.now().toUtc())) {
        _ticker?.cancel();
        Navigator.of(context).pop();
        return;
      }
      setState(() {});
    });
  }

  Future<void> _copyKey(String key) async {
    final s = AppLocalizations.of(context);
    await Clipboard.setData(ClipboardData(text: key));
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(s.shareKeyCopied)));
  }

  String _resolveError(AppLocalizations s, Object error) =>
      error is ShareTooLargeException ? s.shareTooLarge : s.shareGenerateFailed;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    ref.listen(shareControllerProvider(_args), (prev, next) {
      final ticket = next.value;
      if (ticket != null && prev?.value == null) _startTicker(ticket);
    });
    final state = ref.watch(shareControllerProvider(_args));

    return Scaffold(
      appBar: AppBar(title: Text(s.shareTitle)),
      body: state.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ShareErrorView(
          message: _resolveError(s, e),
          onRetry: () => ref.invalidate(shareControllerProvider(_args)),
          onClose: () => Navigator.of(context).pop(),
        ),
        data: (ticket) => ShareQrContent(
          ticket: ticket,
          remaining: ticket.expiresAt.difference(DateTime.now().toUtc()),
          onCopyKey: () => _copyKey(ticket.decryptionKey),
          onClose: () => Navigator.of(context).pop(),
        ),
      ),
    );
  }
}
