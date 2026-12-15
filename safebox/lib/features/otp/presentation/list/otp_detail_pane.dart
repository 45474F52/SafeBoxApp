import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/features/otp/presentation/edit/otp_edit_controller.dart';
import 'package:safebox/features/otp/presentation/edit/otp_edit_view_state.dart';
import 'package:safebox/features/otp/presentation/edit/widgets/otp_form.dart';
import 'package:safebox/features/otp/presentation/scan/otp_scan_flow.dart';
import 'package:safebox/features/share/presentation/share_screen.dart';
import 'package:safebox/shared/layout/responsive_builder.dart';

/// Правая панель master-detail: форма OTP без Scaffold и роута.
class OtpDetailPane extends ConsumerStatefulWidget {
  const OtpDetailPane({
    super.key,
    required this.id,
    required this.onClose,
    required this.onDeleted,
  });

  final String? id;
  final VoidCallback onClose;
  final VoidCallback onDeleted;

  @override
  ConsumerState<OtpDetailPane> createState() => _OtpDetailPaneState();
}

class _OtpDetailPaneState extends ConsumerState<OtpDetailPane> {
  void _handleStateChange(OtpEditViewState? prev, OtpEditViewState next) {
    if (!mounted) return;

    if (widget.id == null && next.isSaved && !(prev?.isSaved ?? false)) {
      widget.onClose();
      return;
    }

    if (next.isDeleted && !(prev?.isDeleted ?? false)) {
      widget.onDeleted();
      return;
    }

    if (next.errorMessageKey != null &&
        prev?.errorMessageKey != next.errorMessageKey) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_resolveError(next.errorMessageKey!))),
      );
      ref.read(otpEditControllerProvider(widget.id).notifier).dismissError();
    }
  }

  String _resolveError(String key) => switch (key) {
    'otpNotFound' => context.l10n.otpNotFound,
    'otpLoadFailed' => context.l10n.otpLoadFailed,
    'otpSaveFailed' => context.l10n.otpSaveFailed,
    'otpDeleteFailed' => context.l10n.otpDeleteFailed,
    _ => key,
  };

  Future<void> _scanQr() async {
    final params = await scanOtpQr(context, ref);
    if (!mounted || params == null) return;
    ref
        .read(otpEditControllerProvider(widget.id).notifier)
        .applyScanned(params);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<OtpEditViewState>(
      otpEditControllerProvider(widget.id),
      _handleStateChange,
    );
    final state = ref.watch(otpEditControllerProvider(widget.id));
    final ctl = ref.read(otpEditControllerProvider(widget.id).notifier);
    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    final d = state.draft;
    final title = state.mode == OtpEditMode.create
        ? context.l10n.otpEditTitleNew
        : (d.issuer.isNotEmpty
              ? d.issuer
              : (d.account.isNotEmpty
                    ? d.account
                    : context.l10n.otpEditTitleEdit));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),

              if (state.mode == OtpEditMode.edit) ...[
                IconButton(
                  icon: const Icon(Icons.qr_code),
                  tooltip: context.l10n.shareAction,
                  onPressed: state.isDirty
                      ? null
                      : () {
                          showDialog(
                            context: context,
                            builder: (ctx) => Dialog(
                              child: SizedBox(
                                width: 800,
                                height: 680,
                                child: ShareScreen(
                                  entityType: 'otp',
                                  entityId: widget.id!,
                                ),
                              ),
                            ),
                          );
                        },
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  color: Theme.of(context).colorScheme.error,
                  tooltip: context.l10n.otpDelete,
                  onPressed: ctl.delete,
                ),
              ],
              IconButton(
                icon: const Icon(Icons.close),
                tooltip: context.l10n.close,
                onPressed: widget.onClose,
              ),
            ],
          ),
        ),
        const Divider(height: 1, thickness: 1),
        Expanded(
          child: CenteredFormLayout(
            child: OtpForm(state: state, controller: ctl, onScanQr: _scanQr),
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: FilledButton(
              onPressed: state.canSave ? ctl.save : null,
              child: state.isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(context.l10n.otpSave),
            ),
          ),
        ),
      ],
    );
  }
}
