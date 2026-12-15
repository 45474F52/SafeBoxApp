import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/features/otp/application/otp_scan_controller.dart';
import 'package:safebox/features/otp/presentation/edit/otp_edit_controller.dart';
import 'package:safebox/features/otp/presentation/edit/otp_edit_view_state.dart';
import 'package:safebox/features/otp/presentation/edit/widgets/otp_form.dart';
import 'package:safebox/features/otp/presentation/scan/otp_scan_flow.dart';
import 'package:safebox/features/otp/presentation/scan/otp_scan_messages.dart';
import 'package:safebox/shared/layout/responsive_builder.dart';
import 'package:safebox/shared/widgets/unsaved_changes_dialog.dart';

class OtpEditScreen extends ConsumerStatefulWidget {
  const OtpEditScreen({super.key, this.id, this.otpUri});

  /// null = create, non-null = edit.
  final String? id;

  /// Сырой otpauth://... из сканера.
  final String? otpUri;

  @override
  ConsumerState<OtpEditScreen> createState() => _OtpEditScreenState();
}

class _OtpEditScreenState extends ConsumerState<OtpEditScreen> {
  @override
  void initState() {
    super.initState();
    final uri = widget.otpUri;
    if (uri == null || uri.isEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _consumeOtpUri(uri);
    });
  }

  void _consumeOtpUri(String uri) {
    final ctl = ref.read(otpEditControllerProvider(widget.id).notifier);
    final result = ref.read(otpScanControllerProvider.notifier).parse(uri);
    final params = result.params;
    if (params == null) {
      // Ошибка разбора — показываем snackbar, но остаёмся на экране создания
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            otpScanErrorMessage(
              context.l10n,
              result.errorKey ?? 'otpQrInvalidUri',
            ),
          ),
        ),
      );
      return;
    }
    ctl.applyScanned(params);
  }

  void _handleStateChange(OtpEditViewState? prev, OtpEditViewState next) {
    if (!mounted) return;
    if (next.errorMessageKey != null &&
        prev?.errorMessageKey != next.errorMessageKey) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_resolveError(next.errorMessageKey!))),
      );
      ref.read(otpEditControllerProvider(widget.id).notifier).dismissError();
    }
    if (next.isSaved && !(prev?.isSaved ?? false)) {
      Navigator.of(context).pop();
    }
    if (next.isDeleted && !(prev?.isDeleted ?? false)) {
      Navigator.of(context).pop();
    }
  }

  String _resolveError(String key) {
    switch (key) {
      case 'otpNotFound':
        return context.l10n.otpNotFound;
      case 'otpLoadFailed':
        return context.l10n.otpLoadFailed;
      case 'otpSaveFailed':
        return context.l10n.otpSaveFailed;
      case 'otpDeleteFailed':
        return context.l10n.otpDeleteFailed;
      default:
        return key;
    }
  }

  Future<void> _tryPop() async {
    final ctl = ref.read(otpEditControllerProvider(widget.id).notifier);
    final currentState = ref.read(otpEditControllerProvider(widget.id));

    if (currentState.isSaving) return;
    if (!currentState.isDirty) {
      Navigator.of(context).pop();
      return;
    }
    final choice = await showUnsavedChangesDialog(
      context,
      title: context.l10n.otpUnsavedTitle,
      message: context.l10n.otpUnsavedMessage,
      saveLabel: context.l10n.otpUnsavedSave,
      discardLabel: context.l10n.otpUnsavedDiscard,
      cancelLabel: context.l10n.otpUnsavedCancel,
    );
    if (!mounted) return;
    switch (choice) {
      case UnsavedChoice.save:
        await ctl.save();
      case UnsavedChoice.discard:
        if (mounted) Navigator.of(context).pop();
      case UnsavedChoice.cancel:
      case null:
        break;
    }
  }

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
      (prev, next) => _handleStateChange(prev, next),
    );
    final state = ref.watch(otpEditControllerProvider(widget.id));
    final ctl = ref.read(otpEditControllerProvider(widget.id).notifier);
    final title = state.mode == OtpEditMode.create
        ? context.l10n.otpEditTitleNew
        : context.l10n.otpEditTitleEdit;

    return PopScope(
      canPop: !state.isDirty || state.isSaved || state.isDeleted,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _tryPop();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(title),
          actions: [
            if (state.mode == OtpEditMode.edit && !state.isLoading) ...[
              IconButton(
                icon: const Icon(Icons.qr_code),
                tooltip: context.l10n.shareAction,
                onPressed: state.isDirty
                    ? null
                    : () => context.push(
                        '/vault/share?type=otp'
                        '&id=${Uri.encodeQueryComponent(widget.id!)}',
                      ),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline),
                color: Theme.of(context).colorScheme.error,
                tooltip: context.l10n.otpDelete,
                onPressed: ctl.delete,
              ),
            ],
          ],
        ),
        body: state.isLoading
            ? const Center(child: CircularProgressIndicator())
            : CenteredFormLayout(
                child: OtpForm(
                  state: state,
                  controller: ctl,
                  onScanQr: _scanQr,
                ),
              ),
        bottomNavigationBar: state.isLoading
            ? null
            : SafeArea(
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
      ),
    );
  }
}
