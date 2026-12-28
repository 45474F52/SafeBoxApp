import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/app/providers/contracts.dart';
import 'package:safebox/app/providers/providers.dart';
import 'package:safebox/app/router/app_router.dart';
import 'package:safebox/domain/otp/otp_auth_uri.dart';
import 'package:safebox/domain/session/session_state.dart';
import 'package:safebox/features/otp/application/otp_code_generator.dart';
import 'package:safebox/features/otp/application/otp_scan_controller.dart';
import 'package:safebox/features/otp/presentation/scan/otp_scan_messages.dart';
import 'package:safebox/features/otp/presentation/scan/widgets/otp_qr_confirm_dialog.dart';

/// Обработка входящих otpauth:// ссылок (Android intent → ShortcutChannel).
/// Заблокирован → логин, после unlock — диалог/переход. URI не логируется.
final otpLinkDispatcherProvider = Provider<OtpLinkDispatcher>(
  (ref) => OtpLinkDispatcher(ref: ref, router: ref.watch(appRouterProvider)),
);

final class OtpLinkDispatcher {
  OtpLinkDispatcher({required Ref ref, required GoRouter router})
    : _ref = ref,
      _router = router;

  static const _otpRoute = '/vault/otp';
  static const _loginRoute = '/login';
  static const _splashRoute = '/';

  final Ref _ref;
  final GoRouter _router;

  String? _pending;
  bool _processing = false;

  void handle(String uri) {
    if (_ref.read(sessionControllerProvider) is! SessionUnlocked) {
      _pending = uri;
      if (_path != _splashRoute) _router.go(_loginRoute);
      return;
    }
    unawaited(_process(uri));
  }

  /// После успешного unlock — доигрываем отложенную ссылку.
  void onUnlocked() {
    final uri = _pending;
    _pending = null;
    if (uri == null) return;
    // Двойной post-frame: redirect применил /vault, дерево построено.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        unawaited(_process(uri));
      });
      WidgetsBinding.instance.scheduleFrame();
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  void onLocked() => _pending = null;

  Future<void> _process(String uri) async {
    if (_processing) return;
    if (_ref.read(sessionControllerProvider) is! SessionUnlocked) {
      _pending = uri;
      return;
    }
    _processing = true;
    try {
      final parsed = _ref.read(otpScanControllerProvider.notifier).parse(uri);
      final params = parsed.params;
      final context = _router.routerDelegate.navigatorKey.currentContext;
      if (context == null || !context.mounted) return;
      if (params == null) {
        _snack(
          context,
          otpScanErrorMessage(
            context.l10n,
            parsed.errorKey ?? 'otpQrInvalidUri',
          ),
        );
        return;
      }
      final duplicate = await _isDuplicate(params);
      if (!context.mounted) return;
      if (_ref.read(sessionControllerProvider) is! SessionUnlocked) return;
      if (duplicate) {
        _router.go(_otpRoute);
        _snack(context, context.l10n.otpLinkAlreadyExists);
        return;
      }
      final confirmed = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (_) => OtpQrConfirmDialog(
          title: context.l10n.otpLinkConfirmTitle,
          issuer: params.issuer,
          account: params.account,
          algorithmLabel: otpAlgorithmLabel(context.l10n, params.algorithm),
          digits: params.digits,
          periodSeconds: params.periodSeconds,
          type: params.type,
          counter: params.counter,
        ),
      );
      if (confirmed != true || !context.mounted) return;
      final errorKey = await _ref
          .read(otpScanControllerProvider.notifier)
          .save(params);
      if (!context.mounted) return;
      if (errorKey == null) {
        _router.go(_otpRoute);
        _snack(context, context.l10n.otpQrAdded);
      } else {
        _snack(context, otpScanErrorMessage(context.l10n, errorKey));
      }
    } finally {
      _processing = false;
    }
  }

  /// Дубль: тот же type + issuer + account + secret (нормализованный Base32).
  Future<bool> _isDuplicate(OtpAuthParams params) async {
    final items = await _ref.read(otpRepositoryProvider).getAll();
    final secret = OtpSecret.normalize(params.secret.value);
    final issuer = params.issuer.trim();
    final account = params.account.trim();
    for (final item in items) {
      if (item.type != params.type) continue;
      if (OtpSecret.normalize(item.secret.value) != secret) continue;
      if (item.issuer.trim() != issuer) continue;
      if (item.account.trim() != account) continue;
      return true;
    }
    return false;
  }

  void _snack(BuildContext context, String text) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  String get _path => _router.routeInformationProvider.value.uri.path;
}
