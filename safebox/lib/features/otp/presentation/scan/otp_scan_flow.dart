import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/domain/otp/otp_auth_uri.dart';
import 'package:safebox/features/otp/application/otp_scan_controller.dart';
import 'package:safebox/features/otp/presentation/scan/otp_scan_messages.dart';

/// Камера → разбор. null = отмена или ошибка (snackbar уже показан).
Future<OtpAuthParams?> scanOtpQr(BuildContext context, WidgetRef ref) async {
  final raw = await context.push<String>('/vault/otp/scan');
  if (!context.mounted || raw == null || raw.isEmpty) return null;

  final result = ref.read(otpScanControllerProvider.notifier).parse(raw);
  final params = result.params;
  if (params == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          otpScanErrorMessage(
            AppLocalizations.of(context),
            result.errorKey ?? 'otpQrInvalidUri',
          ),
        ),
      ),
    );
    return null;
  }
  return params;
}
