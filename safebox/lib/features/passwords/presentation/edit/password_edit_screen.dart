import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/app/l10n/strings.dart';
import 'package:safebox/features/generator/presentation/generator_dialog.dart';
import 'package:safebox/features/passwords/presentation/edit/passwords_edit_controller.dart';
import 'package:safebox/features/passwords/presentation/edit/passwords_edit_view_state.dart';
import 'package:safebox/features/passwords/presentation/edit/widgets/password_form.dart';
import 'package:safebox/features/passwords/presentation/edit/widgets/unsaved_changes_dialog.dart';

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
      final s = Strings.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_resolveError(s, next.errorMessageKey!))),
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

  String _resolveError(AppLocalizations s, String key) {
    switch (key) {
      case 'passwordNotFound':
        return s.passwordNotFound;
      case 'passwordLoadFailed':
        return s.passwordLoadFailed;
      case 'passwordSaveFailed':
        return s.passwordSaveFailed;
      default:
        return key;
    }
  }

  Future<void> _tryPop() async {
    final ctl = ref.read(passwordsEditControllerProvider(widget.id).notifier);
    final currentState = ref.read(passwordsEditControllerProvider(widget.id));
    if (!currentState.isDirty) {
      Navigator.of(context).pop();
      return;
    }
    final s = Strings.of(context);
    final choice = await showUnsavedChangesDialog(
      context,
      title: s.passwordsUnsavedTitle,
      message: s.passwordsUnsavedMessage,
      saveLabel: s.passwordsUnsavedSave,
      discardLabel: s.passwordsUnsavedDiscard,
      cancelLabel: s.passwordsUnsavedCancel,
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

  Future<void> _openGenerator() async {
    final generated = await showGeneratorDialog(
      context,
      initialFromState: ref
          .read(passwordsEditControllerProvider(widget.id))
          .draft
          .password
          .value,
    );
    if (!mounted || generated == null) return;
    ref
        .read(passwordsEditControllerProvider(widget.id).notifier)
        .applyGeneratedPassword(generated);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<PasswordsEditViewState>(
      passwordsEditControllerProvider(widget.id),
      (prev, next) => _handleStateChange(prev, next),
    );
    final state = ref.watch(passwordsEditControllerProvider(widget.id));
    final ctl = ref.read(passwordsEditControllerProvider(widget.id).notifier);
    final s = Strings.of(context);

    final title = state.mode == PasswordsEditMode.create
        ? s.passwordsEditTitleNew
        : s.passwordsEditTitleEdit;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _tryPop();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(title),
          actions: [
            if (state.mode == PasswordsEditMode.edit)
              IconButton(
                icon: const Icon(Icons.delete_outline),
                tooltip: s.passwordsDelete,
                onPressed: state.isSaving ? null : () => _confirmDelete(ctl, s),
              ),
          ],
        ),
        body: state.isLoading
            ? const Center(child: CircularProgressIndicator())
            : PasswordForm(
                state: state,
                controller: ctl,
                onOpenGenerator: _openGenerator,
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
                        : Text(s.passwordsSave),
                  ),
                ),
              ),
      ),
    );
  }

  Future<void> _confirmDelete(
    PasswordsEditController ctl,
    AppLocalizations s,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.passwordsDeleteConfirmTitle),
        content: Text(s.passwordsDeleteConfirmMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(s.passwordsUnsavedCancel),
          ),
          FilledButton.tonal(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(s.passwordsDelete),
          ),
        ],
      ),
    );
    if (!mounted || ok != true) return;
    await ctl.delete();
  }
}
