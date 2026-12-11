import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/app/router/app_router.dart';
import 'package:safebox/domain/scanner/qr_payload.dart';
import 'package:safebox/shared/widgets/app_confirm_dialog.dart';

final scanDispatcherProvider = Provider<ScanDispatcher>(
  (ref) => ScanDispatcher(router: ref.watch(appRouterProvider)),
);

/// Единственное место, где тип QR превращается в маршрут.
/// Payload передаётся только через extra — в URI секретов нет.
final class ScanDispatcher {
  ScanDispatcher({required GoRouter router}) : _router = router;

  final GoRouter _router;
  bool _scanning = false;

  Future<void> openScanner() async {
    if (_scanning) return;
    _scanning = true;
    try {
      if (!_path.startsWith('/vault')) _router.go('/vault/passwords');
      final payload = await _router.push<QrPayload>('/vault/scan');
      if (payload != null) await _dispatch(payload);
    } finally {
      _scanning = false;
    }
  }

  Future<void> _dispatch(QrPayload payload) async {
    final context = _router.routerDelegate.navigatorKey.currentContext;
    if (context == null || !context.mounted) return;
    final l10n = AppLocalizations.of(context);

    switch (payload) {
      case QrOtpAuth():
        await _router.push<void>('/vault/otp/edit', extra: payload);

      case QrSyncPairing():
        final ok = await _confirm(
          context,
          l10n.scanConfirmSyncTitle,
          l10n.scanConfirmSyncBody,
        );
        if (ok) {
          await _router.push<void>('/vault/sync', extra: payload);
        }

      case QrShareImport():
        final ok = await _confirm(
          context,
          l10n.scanConfirmShareTitle,
          l10n.scanConfirmShareBody,
        );
        if (ok) {
          await _router.push<void>('/vault/share/receive', extra: payload);
        }

      case QrUnknown():
        if (!context.mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.scanUnrecognized)));
    }
  }

  Future<bool> _confirm(BuildContext context, String title, String body) async {
    final l10n = AppLocalizations.of(context);
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => AppConfirmDialog(
        title: title,
        message: body,
        confirmLabel: l10n.confirm,
        cancelLabel: l10n.cancel,
      ),
    );
    return result ?? false;
  }

  String get _path => _router.routeInformationProvider.value.uri.path;
}
