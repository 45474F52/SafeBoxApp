import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/app/providers/contracts.dart';
import 'package:safebox/core/utils/sensitive.dart';
import 'package:safebox/domain/entities/bank_card.dart';
import 'package:safebox/shared/widgets/vault_list_item.dart';

const double kCardRowExtent = kVaultRowExtent;

class CardsListItem extends ConsumerWidget {
  const CardsListItem({
    super.key,
    required this.item,
    required this.onTap,
    required this.onDelete,
    required this.onLongPress,
    this.isSelected = false,
    this.isSelectionMode = false,
  });

  final BankCard item;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final VoidCallback onLongPress;
  final bool isSelected;
  final bool isSelectionMode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final title = _displayTitle();
    final subtitle = _subtitle(title);
    return VaultListItemFrame(
      onTap: onTap,
      onLongPress: onLongPress,
      onSecondaryTap: () => _showContextMenu(context, ref),
      isSelected: isSelected,
      isSelectionMode: isSelectionMode,
      leading: VaultAvatar(initial: vaultInitial(title)),
      title: VaultTitles(title: title, subtitle: subtitle, tags: item.tags),
      trailing: item.favorite
          ? Icon(
              Icons.star,
              size: 16,
              color: Theme.of(context).colorScheme.tertiary,
            )
          : null,
    );
  }

  String _displayTitle() {
    if (item.bank.isNotEmpty) return item.bank;
    if (item.holderName.isNotEmpty) return item.holderName;
    final masked = _maskedNumber();
    if (masked.isNotEmpty) return masked;
    return item.id;
  }

  String _subtitle(String title) {
    final masked = _maskedNumber();
    if (masked.isEmpty || title == masked) return '';
    return masked;
  }

  String _maskedNumber() {
    final digits = _digits(item.number.value);
    if (digits.isEmpty) return '';
    if (digits.length < 4) return '****';
    return '**** ${digits.substring(digits.length - 4)}';
  }

  String _digits(String value) => value.replaceAll(RegExp(r'\D'), '');

  void _showContextMenu(BuildContext context, WidgetRef ref) {
    final messenger = ScaffoldMessenger.of(context);
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.credit_card),
              title: Text(ctx.l10n.cardsCopyNumber),
              onTap: () async {
                Navigator.of(ctx).pop();
                final number = item.number.value;
                if (number.isEmpty) return;
                final text = context.l10n.cardsNumberCopied;
                await ref
                    .read(clipboardServiceProvider)
                    .copySensitive(Sensitive(number));
                messenger.showSnackBar(SnackBar(content: Text(text)));
              },
            ),
            const Divider(height: 1),
            ListTile(
              leading: Icon(
                Icons.delete_outline,
                color: Theme.of(ctx).colorScheme.error,
              ),
              title: Text(ctx.l10n.cardsDelete),
              onTap: () {
                Navigator.of(ctx).pop();
                onDelete();
              },
            ),
          ],
        ),
      ),
    );
  }
}
