import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/features/notes/presentation/edit/notes_edit_controller.dart';
import 'package:safebox/features/notes/presentation/edit/notes_edit_view_state.dart';
import 'package:safebox/features/notes/presentation/edit/widgets/note_form.dart';
import 'package:safebox/shared/layout/responsive_builder.dart';
import 'package:safebox/shared/widgets/unsaved_changes_dialog.dart';

class NotesEditScreen extends ConsumerStatefulWidget {
  const NotesEditScreen({super.key, this.id});

  final String? id;

  @override
  ConsumerState<NotesEditScreen> createState() => _NotesEditScreenState();
}

class _NotesEditScreenState extends ConsumerState<NotesEditScreen> {
  void _handleStateChange(NotesEditViewState? prev, NotesEditViewState next) {
    if (!mounted) return;

    if (next.errorMessageKey != null &&
        prev?.errorMessageKey != next.errorMessageKey) {
      final s = AppLocalizations.of(context);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_resolveError(s, next.errorMessageKey!))),
      );

      ref.read(notesEditControllerProvider(widget.id).notifier).dismissError();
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
      case 'noteNotFound':
        return s.noteNotFound;
      case 'noteLoadFailed':
        return s.noteLoadFailed;
      case 'noteSaveFailed':
        return s.noteSaveFailed;
      case 'noteDeleteFailed':
        return s.noteDeleteFailed;
      default:
        return key;
    }
  }

  Future<void> _tryPop() async {
    final ctl = ref.read(notesEditControllerProvider(widget.id).notifier);
    final currentState = ref.read(notesEditControllerProvider(widget.id));

    if (currentState.isSaving) return;
    if (!currentState.isDirty) {
      Navigator.of(context).pop();
      return;
    }

    final s = AppLocalizations.of(context);

    final choice = await showUnsavedChangesDialog(
      context,
      title: s.notesUnsavedTitle,
      message: s.notesUnsavedMessage,
      saveLabel: s.notesUnsavedSave,
      discardLabel: s.notesUnsavedDiscard,
      cancelLabel: s.notesUnsavedCancel,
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
    ref.listen<NotesEditViewState>(
      notesEditControllerProvider(widget.id),
      (prev, next) => _handleStateChange(prev, next),
    );

    final state = ref.watch(notesEditControllerProvider(widget.id));
    final ctl = ref.read(notesEditControllerProvider(widget.id).notifier);
    final s = AppLocalizations.of(context);

    final title = state.mode == NotesEditMode.create
        ? s.notesEditTitleNew
        : s.notesEditTitleEdit;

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
            if (state.mode == NotesEditMode.edit && !state.isLoading) ...[
              IconButton(
                icon: const Icon(Icons.qr_code),
                tooltip: s.shareAction,
                onPressed: state.isDirty
                    ? null
                    : () => context.push(
                        '/vault/share?type=note'
                        '&id=${Uri.encodeQueryComponent(widget.id!)}',
                      ),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline),
                color: Theme.of(context).colorScheme.error,
                tooltip: s.notesDelete,
                onPressed: ctl.delete,
              ),
            ],
          ],
        ),

        body: state.isLoading
            ? const Center(child: CircularProgressIndicator())
            : CenteredFormLayout(
                child: NoteForm(state: state, controller: ctl),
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
                        : Text(s.notesSave),
                  ),
                ),
              ),
      ),
    );
  }
}
