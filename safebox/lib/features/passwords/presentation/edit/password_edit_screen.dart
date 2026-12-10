import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/domain/entities/generator_result.dart';
//import 'package:safebox/features/generator/presentation/generator_dialog.dart';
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
      final s = AppLocalizations.of(context);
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
      case 'passwordDeleteFailed':
        return s.passwordDeleteFailed;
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

    final s = AppLocalizations.of(context);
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

  @override
  Widget build(BuildContext context) {
    ref.listen<PasswordsEditViewState>(
      passwordsEditControllerProvider(widget.id),
      (prev, next) => _handleStateChange(prev, next),
    );
    final state = ref.watch(passwordsEditControllerProvider(widget.id));
    final ctl = ref.read(passwordsEditControllerProvider(widget.id).notifier);
    final s = AppLocalizations.of(context);

    final title = state.mode == PasswordsEditMode.create
        ? s.passwordsEditTitleNew
        : s.passwordsEditTitleEdit;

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
            if (state.mode == PasswordsEditMode.edit && !state.isLoading) ...[
              IconButton(
                icon: const Icon(Icons.qr_code),
                tooltip: s.shareAction,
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
                tooltip: s.passwordsDelete,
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
                        : Text(s.passwordsSave),
                  ),
                ),
              ),
      ),
    );
  }
}
