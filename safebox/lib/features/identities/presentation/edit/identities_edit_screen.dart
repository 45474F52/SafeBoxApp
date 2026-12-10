import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/features/identities/presentation/edit/identities_edit_controller.dart';
import 'package:safebox/features/identities/presentation/edit/identities_edit_view_state.dart';
import 'package:safebox/features/identities/presentation/edit/widget/identity_form.dart';
import 'package:safebox/shared/layout/responsive_builder.dart';
import 'package:safebox/shared/widgets/unsaved_changes_dialog.dart';

class IdentitiesEditScreen extends ConsumerStatefulWidget {
  const IdentitiesEditScreen({super.key, this.id});

  /// null = create, non-null = edit.
  final String? id;

  @override
  ConsumerState<IdentitiesEditScreen> createState() =>
      _IdentitiesEditScreenState();
}

class _IdentitiesEditScreenState extends ConsumerState<IdentitiesEditScreen> {
  void _handleStateChange(
    IdentitiesEditViewState? prev,
    IdentitiesEditViewState next,
  ) {
    if (!mounted) return;

    if (next.errorMessageKey != null &&
        (prev?.errorMessageKey != next.errorMessageKey)) {
      final s = AppLocalizations.of(context);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_resolveError(s, next.errorMessageKey!))),
      );

      ref
          .read(identitiesEditControllerProvider(widget.id).notifier)
          .dismissError();
    }

    if (next.isSaved && !(prev?.isSaved ?? false)) {
      Navigator.of(context).pop();
    }

    if (next.isDeleted && !(prev?.isDeleted ?? false)) {
      Navigator.of(context).pop();
    }
  }

  String _resolveError(AppLocalizations s, String key) {
    switch (key) {
      case 'identityNotFound':
        return s.identityNotFound;
      case 'identityLoadFailed':
        return s.identityLoadFailed;
      case 'identitySaveFailed':
        return s.identitySaveFailed;
      case 'identityDeleteFailed':
        return s.identityDeleteFailed;
      default:
        return key;
    }
  }

  Future<void> _tryPop() async {
    final ctl = ref.read(identitiesEditControllerProvider(widget.id).notifier);
    final currentState = ref.read(identitiesEditControllerProvider(widget.id));

    if (currentState.isSaving) return;
    if (!currentState.isDirty) {
      Navigator.of(context).pop();
      return;
    }

    final s = AppLocalizations.of(context);

    final choice = await showUnsavedChangesDialog(
      context,
      title: s.identitiesUnsavedTitle,
      message: s.identitiesUnsavedMessage,
      saveLabel: s.identitiesUnsavedSave,
      discardLabel: s.identitiesUnsavedDiscard,
      cancelLabel: s.identitiesUnsavedCancel,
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

  @override
  Widget build(BuildContext context) {
    ref.listen<IdentitiesEditViewState>(
      identitiesEditControllerProvider(widget.id),
      (prev, next) => _handleStateChange(prev, next),
    );

    final state = ref.watch(identitiesEditControllerProvider(widget.id));
    final ctl = ref.read(identitiesEditControllerProvider(widget.id).notifier);
    final s = AppLocalizations.of(context);

    final title = state.mode == IdentitiesEditMode.create
        ? s.identitiesEditTitleNew
        : s.identitiesEditTitleEdit;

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
            if (state.mode == IdentitiesEditMode.edit && !state.isLoading) ...[
              IconButton(
                icon: const Icon(Icons.qr_code),
                tooltip: s.shareAction,
                onPressed: state.isDirty
                    ? null
                    : () => context.push(
                        '/vault/share?type=identity'
                        '&id=${Uri.encodeQueryComponent(widget.id!)}',
                      ),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline),
                color: Theme.of(context).colorScheme.error,
                tooltip: s.identitiesDelete,
                onPressed: ctl.delete,
              ),
            ],
          ],
        ),

        body: state.isLoading
            ? const Center(child: CircularProgressIndicator())
            : CenteredFormLayout(
                child: IdentityForm(state: state, controller: ctl),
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
                        : Text(s.identitiesSave),
                  ),
                ),
              ),
      ),
    );
  }
}
