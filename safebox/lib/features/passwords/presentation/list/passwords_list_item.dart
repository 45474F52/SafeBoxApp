import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/app/providers/contracts.dart';
import 'package:safebox/app/providers/notification_providers.dart';
import 'package:safebox/domain/entities/password_item.dart';
import 'package:safebox/shared/widgets/app_strength_indicator.dart';
import 'package:safebox/shared/widgets/vault_list_item.dart';

const double kPasswordRowExtent = kVaultRowExtent;

class PasswordsListItem extends ConsumerWidget {
  const PasswordsListItem({
    super.key,
    required this.item,
    required this.onTap,
    required this.onDelete,
    required this.onLongPress,
    this.isSelected = false,
    this.isSelectionMode = false,
  });

  final PasswordItem item;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final VoidCallback onLongPress;
  final bool isSelected;
  final bool isSelectionMode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final title = _displayTitle();
    final subtitle = item.login.isNotEmpty && item.login != title
        ? item.login
        : '';
    // Точечная подписка: rebuild только при изменении метки этой записи.
    final isLeaked = ref.watch(
      leakedPasswordIdsProvider.select((ids) => ids.contains(item.id)),
    );

    return VaultListItemFrame(
      onTap: onTap,
      onLongPress: onLongPress,
      onSecondaryTap: () => _showContextMenu(context, ref),
      isSelected: isSelected,
      isSelectionMode: isSelectionMode,
      leading: VaultAvatar(
        initial: vaultInitial(item.title.isNotEmpty ? item.title : item.login),
      ),
      title: VaultTitles(title: title, subtitle: subtitle, tags: item.tags),
      trailing: _Badges(item: item, isLeaked: isLeaked),
    );
  }

  String _displayTitle() {
    if (item.title.isNotEmpty) return item.title;
    if (item.url.isNotEmpty) return _domainOf(item.url);
    return item.login;
  }

  String _domainOf(String url) {
    try {
      final host = Uri.parse(url).host;
      return host.isEmpty ? url : host;
    } catch (_) {
      return url;
    }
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
              leading: const Icon(Icons.person_outline),
              title: Text(ctx.l10n.passwordsCopyLogin),
              onTap: () async {
                Navigator.of(ctx).pop();
                if (item.login.isEmpty) return;
                final text = context.l10n.copied;
                await Clipboard.setData(ClipboardData(text: item.login));
                messenger.showSnackBar(SnackBar(content: Text(text)));
              },
            ),
            ListTile(
              leading: const Icon(Icons.key),
              title: Text(ctx.l10n.passwordsCopyPassword),
              onTap: () async {
                Navigator.of(ctx).pop();
                if (item.password.value.isEmpty) return;
                final text = context.l10n.passwordCopied;
                await ref
                    .read(clipboardServiceProvider)
                    .copySensitive(item.password);
                messenger.showSnackBar(SnackBar(content: Text(text)));
              },
            ),
            const Divider(height: 1),
            ListTile(
              leading: Icon(
                Icons.delete_outline,
                color: Theme.of(ctx).colorScheme.error,
              ),
              title: Text(ctx.l10n.passwordsDelete),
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

class _Badges extends StatelessWidget {
  const _Badges({required this.item, required this.isLeaked});

  final PasswordItem item;
  final bool isLeaked;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final hasTotp = item.totpSeed != null && item.totpSeed!.value.isNotEmpty;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isLeaked) ...[
          Tooltip(
            message: context.l10n.passwordLeakedBadge,
            child: Icon(
              Icons.warning_amber_rounded,
              size: 16,
              color: scheme.error,
            ),
          ),
          const SizedBox(width: 8),
        ],
        if (item.favorite) ...[
          Icon(Icons.star, size: 16, color: scheme.tertiary),
          const SizedBox(width: 8),
        ],
        if (hasTotp) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: scheme.tertiaryContainer,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              'TOTP',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: scheme.onTertiaryContainer,
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
        AppStrengthIndicator(score: item.strengthScore),
      ],
    );
  }
}
