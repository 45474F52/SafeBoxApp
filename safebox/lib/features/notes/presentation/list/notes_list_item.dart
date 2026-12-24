import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/domain/entities/secure_note.dart';
import 'package:safebox/shared/widgets/vault_list_item.dart';

const double kNoteRowExtent = kVaultRowExtent;

class NotesListItem extends ConsumerWidget {
  const NotesListItem({
    super.key,
    required this.item,
    required this.onTap,
    required this.onDelete,
    required this.onLongPress,
    this.isSelected = false,
    this.isSelectionMode = false,
  });

  final SecureNote item;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final VoidCallback onLongPress;
  final bool isSelected;
  final bool isSelectionMode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final title = item.title.isNotEmpty ? item.title : item.id;
    return VaultListItemFrame(
      onTap: onTap,
      onLongPress: onLongPress,
      onSecondaryTap: () => _showContextMenu(context),
      isSelected: isSelected,
      isSelectionMode: isSelectionMode,
      leading: const VaultAvatar(icon: Icons.description),
      title: VaultTitles(title: title, subtitle: _preview(), tags: item.tags),
      trailing: item.favorite
          ? Icon(
              Icons.star,
              size: 16,
              color: Theme.of(context).colorScheme.tertiary,
            )
          : null,
    );
  }

  String _preview() {
    final raw = item.content.value;
    if (raw.isEmpty) return '';
    return raw.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  void _showContextMenu(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(
                Icons.delete_outline,
                color: Theme.of(ctx).colorScheme.error,
              ),
              title: Text(ctx.l10n.notesDelete),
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
