import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/app/providers/contracts.dart';
import 'package:safebox/core/utils/sensitive.dart';
import 'package:safebox/domain/entities/otp_account.dart';
import 'package:safebox/features/otp/application/otp_code_generator.dart';
import 'package:safebox/features/otp/presentation/list/widgets/otp_list_display.dart';
import 'package:safebox/shared/widgets/vault_list_item.dart';

const double kOtpRowExtent = kVaultRowExtent;

class OtpListItem extends ConsumerWidget {
  const OtpListItem({
    super.key,
    required this.item,
    required this.onTap,
    required this.onDelete,
    required this.onLongPress,
    this.isSelected = false,
    this.isSelectionMode = false,
  });

  final OtpAccount item;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final VoidCallback onLongPress;
  final bool isSelected;
  final bool isSelectionMode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final title = _displayTitle();
    final subtitle = item.account.isNotEmpty && item.account != title
        ? item.account
        : '';
    return VaultListItemFrame(
      onTap: onTap,
      onLongPress: onLongPress,
      onSecondaryTap: () => _showContextMenu(context, ref),
      isSelected: isSelected,
      isSelectionMode: isSelectionMode,
      leading: VaultAvatar(
        initial: vaultInitial(
          item.issuer.isNotEmpty ? item.issuer : item.account,
        ),
      ),
      title: VaultTitles(
        title: title,
        subtitle: subtitle,
        tags: item.tags,
        titleTrailing: item.favorite
            ? Icon(
                Icons.star,
                size: 16,
                color: Theme.of(context).colorScheme.tertiary,
              )
            : null,
      ),
      trailing: OtpCodeDisplay(account: item),
    );
  }

  String _displayTitle() {
    if (item.issuer.isNotEmpty) return item.issuer;
    if (item.account.isNotEmpty) return item.account;
    return item.id;
  }

  void _showContextMenu(BuildContext context, WidgetRef ref) {
    final messenger = ScaffoldMessenger.of(context);
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.security),
              title: Text(ctx.l10n.otpCopyCode),
              onTap: () async {
                Navigator.of(ctx).pop();
                final code = OtpCodeGenerator.generate(item);
                if (code == null) return;
                messenger.showSnackBar(
                  SnackBar(content: Text(ctx.l10n.otpCopied)),
                );
                await ref
                    .read(clipboardServiceProvider)
                    .copySensitive(Sensitive(code));
              },
            ),
            ListTile(
              leading: const Icon(Icons.person_outline),
              title: Text(ctx.l10n.otpCopyAccount),
              onTap: () async {
                Navigator.of(ctx).pop();
                if (item.account.isEmpty) return;
                messenger.showSnackBar(
                  SnackBar(content: Text(ctx.l10n.copied)),
                );
                await Clipboard.setData(ClipboardData(text: item.account));
              },
            ),
            const Divider(height: 1),
            ListTile(
              leading: Icon(
                Icons.delete_outline,
                color: Theme.of(ctx).colorScheme.error,
              ),
              title: Text(ctx.l10n.otpDelete),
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
