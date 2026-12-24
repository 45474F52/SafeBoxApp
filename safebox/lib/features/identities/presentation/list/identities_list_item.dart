import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/domain/entities/identity.dart';
import 'package:safebox/shared/widgets/vault_list_item.dart';

const double kIdentityRowExtent = kVaultRowExtent;

class IdentitiesListItem extends ConsumerWidget {
  const IdentitiesListItem({
    super.key,
    required this.item,
    required this.onTap,
    required this.onDelete,
    required this.onLongPress,
    this.isSelected = false,
    this.isSelectionMode = false,
  });

  final Identity item;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final VoidCallback onLongPress;
  final bool isSelected;
  final bool isSelectionMode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final title = _displayTitle();
    return VaultListItemFrame(
      onTap: onTap,
      onLongPress: onLongPress,
      onSecondaryTap: () => _showContextMenu(context, ref),
      isSelected: isSelected,
      isSelectionMode: isSelectionMode,
      leading: VaultAvatar(initial: vaultInitial(title)),
      title: VaultTitles(title: title, subtitle: _subtitle(), tags: item.tags),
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
    final name = _fullName();
    if (name.isNotEmpty) return name;
    if (item.email.isNotEmpty) return item.email;
    return item.id;
  }

  String _subtitle() {
    if (item.email.isNotEmpty) return item.email;
    if (item.phone.isNotEmpty) return item.phone;
    return '';
  }

  String _fullName() {
    final parts = <String>[
      if (item.lastName.isNotEmpty) item.lastName,
      if (item.firstName.isNotEmpty) item.firstName,
      if (item.middleName.isNotEmpty) item.middleName,
    ];
    return parts.join(' ').trim();
  }

  void _showContextMenu(BuildContext context, WidgetRef ref) {
    final messenger = ScaffoldMessenger.of(context);
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (item.email.isNotEmpty)
              ListTile(
                leading: const Icon(Icons.alternate_email),
                title: Text(ctx.l10n.identitiesCopyEmail),
                onTap: () async {
                  Navigator.of(ctx).pop();
                  final text = context.l10n.copied;
                  await Clipboard.setData(ClipboardData(text: item.email));
                  messenger.showSnackBar(SnackBar(content: Text(text)));
                },
              ),
            if (item.phone.isNotEmpty)
              ListTile(
                leading: const Icon(Icons.phone_outlined),
                title: Text(ctx.l10n.identitiesCopyPhone),
                onTap: () async {
                  Navigator.of(ctx).pop();
                  final text = context.l10n.copied;
                  await Clipboard.setData(ClipboardData(text: item.phone));
                  messenger.showSnackBar(SnackBar(content: Text(text)));
                },
              ),
            const Divider(height: 1),
            ListTile(
              leading: Icon(
                Icons.delete_outline,
                color: Theme.of(ctx).colorScheme.error,
              ),
              title: Text(ctx.l10n.identitiesDelete),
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
