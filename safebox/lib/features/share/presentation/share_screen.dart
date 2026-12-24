import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/core/error/share_exception.dart';
import 'package:safebox/domain/entities/share_ticket.dart';
import 'package:safebox/features/share/application/share_controller.dart';
import 'package:safebox/features/share/presentation/widgets/share_error_view.dart';
import 'package:safebox/features/share/presentation/widgets/share_qr_content.dart';
import 'package:safebox/shared/widgets/app_form_skeleton.dart';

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
  ShareArgs get _args =>
      (entityType: widget.entityType, entityId: widget.entityId);

  @override
  void dispose() {
    // Ticket (qrData с ключом) уничтожается autoDispose-провайдером.
    super.dispose();
  }

  String _resolveError(Object error) => error is ShareTooLargeException
      ? context.l10n.shareTooLarge
      : context.l10n.shareGenerateFailed;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(shareControllerProvider(_args));
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.shareTitle)),
      body: state.when(
        loading: () => const AppFormSkeleton(fieldCount: 2),
        error: (e, _) => ShareErrorView(
          message: _resolveError(e),
          onRetry: () => ref.invalidate(shareControllerProvider(_args)),
          onClose: () => Navigator.of(context).pop(),
        ),
        data: (ticket) => _ShareQrCountdown(
          ticket: ticket,
          onRefresh: () =>
              ref.read(shareControllerProvider(_args).notifier).refresh(),
          onClose: () => Navigator.of(context).pop(),
        ),
      ),
    );
  }
}

/// Локальный countdown: тикает только этот виджет, экран с QR не ребилдится.
class _ShareQrCountdown extends StatefulWidget {
  const _ShareQrCountdown({
    required this.ticket,
    required this.onRefresh,
    required this.onClose,
  });
  final ShareTicket ticket;
  final VoidCallback onRefresh;
  final VoidCallback onClose;

  @override
  State<_ShareQrCountdown> createState() => _ShareQrCountdownState();
}

class _ShareQrCountdownState extends State<_ShareQrCountdown> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ShareQrContent(
    ticket: widget.ticket,
    remaining: widget.ticket.expiresAt.difference(DateTime.now().toUtc()),
    onRefresh: widget.onRefresh,
    onClose: widget.onClose,
  );
}
