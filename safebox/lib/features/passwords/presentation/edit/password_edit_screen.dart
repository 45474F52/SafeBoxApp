import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/domain/entities/generator_result.dart';
import 'package:safebox/features/passwords/presentation/edit/passwords_edit_controller.dart';
import 'package:safebox/features/passwords/presentation/edit/passwords_edit_view_state.dart';
import 'package:safebox/features/passwords/presentation/edit/widgets/password_form.dart';
import 'package:safebox/shared/layout/responsive_builder.dart';
import 'package:safebox/shared/widgets/unsaved_changes_dialog.dart';

class PasswordsEditScreen extends ConsumerStatefulWidget {
  const PasswordsEditScreen({super.key, this.id});

  /// null = create, non-null = edit.
  final String? id;

  @override
  ConsumerState<PasswordsEditScreen> createState() =>
      _PasswordsEditScreenState();
}

class _PasswordsEditScreenState extends ConsumerState<PasswordsEditScreen> {
  void _handleStateChange(
    PasswordsEditViewState? prev,
    PasswordsEditViewState next,
  ) {
    if (!mounted) return;

    if (next.errorMessageKey != null &&
        (prev?.errorMessageKey != next.errorMessageKey)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_resolveError(next.errorMessageKey!))),
      );
      ref
          .read(passwordsEditControllerProvider(widget.id).notifier)
          .dismissError();
    }
    if (next.isSaved && !(prev?.isSaved ?? false)) {
      if (!mounted) return;
      Navigator.of(context).pop();
    }
    if (next.isDeleted && !(prev?.isDeleted ?? false)) {
      if (!mounted) return;
      Navigator.of(context).pop();
    }
  }

  String _resolveError(String key) {
    switch (key) {
      case 'passwordNotFound':
        return context.l10n.passwordNotFound;
      case 'passwordLoadFailed':
        return context.l10n.passwordLoadFailed;
      case 'passwordSaveFailed':
        return context.l10n.passwordSaveFailed;
      case 'passwordDeleteFailed':
        return context.l10n.passwordDeleteFailed;
      default:
        return key;
    }
  }

  Future<void> _tryPop() async {
    final ctl = ref.read(passwordsEditControllerProvider(widget.id).notifier);
    final currentState = ref.read(passwordsEditControllerProvider(widget.id));

    if (currentState.isSaving) return;
    if (!currentState.isDirty) {
      Navigator.of(context).pop();
      return;
    }

    final choice = await showUnsavedChangesDialog(
      context,
      title: context.l10n.passwordsUnsavedTitle,
      message: context.l10n.passwordsUnsavedMessage,
      saveLabel: context.l10n.passwordsUnsavedSave,
      discardLabel: context.l10n.passwordsUnsavedDiscard,
      cancelLabel: context.l10n.passwordsUnsavedCancel,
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
    ref.listen<PasswordsEditViewState>(
      passwordsEditControllerProvider(widget.id),
      (prev, next) => _handleStateChange(prev, next),
    );
    final state = ref.watch(passwordsEditControllerProvider(widget.id));
    final ctl = ref.read(passwordsEditControllerProvider(widget.id).notifier);

    final title = state.mode == PasswordsEditMode.create
        ? context.l10n.passwordsEditTitleNew
        : context.l10n.passwordsEditTitleEdit;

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
            if (!state.isLoading) ...[
              IconButton(
                icon: const Icon(Icons.qr_code),
                tooltip: context.l10n.shareAction,
                onPressed: state.isDirty
                    ? null
                    : () => context.push(
                        '/vault/share?type=password'
                        '&id=${Uri.encodeQueryComponent(widget.id!)}',
                      ),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline),
                color: Theme.of(context).colorScheme.error,
                tooltip: context.l10n.passwordsDelete,
                onPressed: ctl.delete,
              ),
            ],
          ],
        ),
        body: state.isLoading
            ? const Center(child: CircularProgressIndicator())
            : CenteredFormLayout(
                child: PasswordForm(
                  state: state,
                  controller: ctl,
                  onOpenGenerator: () async {
                    final result = await context.push<GeneratorResult>(
                      '/generator',
                      extra: true,
                    );
                    if (!mounted || result == null) {
                      return;
                    }
                    ref
                        .read(
                          passwordsEditControllerProvider(widget.id).notifier,
                        )
                        .applyGeneratedPassword(
                          result.value.value,
                          passphraseEntropyBits: result.passphraseEntropyBits,
                        );
                  },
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
                        : Text(context.l10n.passwordsSave),
                  ),
                ),
              ),
      ),
    );
  }
}
