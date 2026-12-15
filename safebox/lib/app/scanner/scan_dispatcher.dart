import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/app/router/app_router.dart';
import 'package:safebox/domain/scanner/qr_payload.dart';
import 'package:safebox/shared/widgets/app_confirm_dialog.dart';

final scanDispatcherProvider = Provider<ScanDispatcher>(
  (ref) => ScanDispatcher(router: ref.watch(appRouterProvider)),
);

final class ScanDispatcher {
  ScanDispatcher({required GoRouter router}) : _router = router;

  static const _scanRoute = '/vault/scan';
  static const _vaultRoute = '/vault/passwords';

  final GoRouter _router;

  Future<void> openScanner() async {
    if (_path == _scanRoute) return;
    await Future<void>.delayed(Duration.zero);
    if (_path == _scanRoute) return;
    if (!_path.startsWith('/vault')) _router.go(_vaultRoute);
    final payload = await _router.push<QrPayload>(_scanRoute);
    if (payload != null) await _dispatch(payload);
  }

  Future<void> _dispatch(QrPayload payload) async {
    final context = _router.routerDelegate.navigatorKey.currentContext;
    if (context == null || !context.mounted) return;

    switch (payload) {
      case QrOtpAuth():
        await _router.push<void>('/vault/otp/edit', extra: payload);

      case QrSyncPairing():
        final ok = await _confirm(
          context,
          context.l10n.scanConfirmSyncTitle,
          context.l10n.scanConfirmSyncBody,
        );
        if (ok) {
          await _router.push<void>('/vault/sync', extra: payload);
        }

      case QrShareImport():
        final ok = await _confirm(
          context,
          context.l10n.scanConfirmShareTitle,
          context.l10n.scanConfirmShareBody,
        );
        if (ok) {
          await _router.push<void>('/vault/share/receive', extra: payload);
        }

      case QrUnknown():
        if (!context.mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.l10n.scanUnrecognized)));
    }
  }

  Future<bool> _confirm(BuildContext context, String title, String body) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => AppConfirmDialog(
        title: title,
        message: body,
        confirmLabel: context.l10n.confirm,
        cancelLabel: context.l10n.cancel,
      ),
    );
    return result ?? false;
  }

  String get _path => _router.routeInformationProvider.value.uri.path;
}
