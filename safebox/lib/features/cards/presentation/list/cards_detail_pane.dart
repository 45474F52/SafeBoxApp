import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/features/cards/presentation/edit/cards_edit_controller.dart';
import 'package:safebox/features/cards/presentation/edit/cards_edit_view_state.dart';
import 'package:safebox/features/cards/presentation/edit/widgets/card_form.dart';
import 'package:safebox/features/share/presentation/share_screen.dart';
import 'package:safebox/shared/layout/responsive_builder.dart';

/// Правая панель master-detail: форма карты без Scaffold и роута.
class CardsDetailPane extends ConsumerStatefulWidget {
  const CardsDetailPane({
    super.key,
    required this.id,
    required this.onClose,
    required this.onDeleted,
  });

  final String? id;
  final VoidCallback onClose;
  final VoidCallback onDeleted;

  @override
  ConsumerState<CardsDetailPane> createState() => _CardsDetailPaneState();
}

class _CardsDetailPaneState extends ConsumerState<CardsDetailPane> {
  void _handleStateChange(CardsEditViewState? prev, CardsEditViewState next) {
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
      ref.read(cardsEditControllerProvider(widget.id).notifier).dismissError();
    }
  }

  String _resolveError(String key) => switch (key) {
    'cardNotFound' => context.l10n.cardNotFound,
    'cardLoadFailed' => context.l10n.cardLoadFailed,
    'cardSaveFailed' => context.l10n.cardSaveFailed,
    'cardDeleteFailed' => context.l10n.cardDeleteFailed,
    _ => key,
  };

  @override
  Widget build(BuildContext context) {
    ref.listen<CardsEditViewState>(
      cardsEditControllerProvider(widget.id),
      _handleStateChange,
    );
    final state = ref.watch(cardsEditControllerProvider(widget.id));
    final ctl = ref.read(cardsEditControllerProvider(widget.id).notifier);
    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    final d = state.draft;
    final title = state.mode == CardsEditMode.create
        ? context.l10n.cardsEditTitleNew
        : (d.bank.isNotEmpty
              ? d.bank
              : (d.holderName.isNotEmpty
                    ? d.holderName
                    : context.l10n.cardsEditTitleEdit));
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

              if (state.mode == CardsEditMode.edit) ...[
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
                                  entityType: 'card',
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
                  tooltip: context.l10n.cardsDelete,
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
            child: CardForm(state: state, controller: ctl),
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
                  : Text(context.l10n.cardsSave),
            ),
          ),
        ),
      ],
    );
  }
}
