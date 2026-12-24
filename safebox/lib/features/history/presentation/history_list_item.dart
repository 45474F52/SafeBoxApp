import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/domain/entities/history_entry.dart';
import 'package:safebox/domain/entities/vault_entity_type.dart';
import 'package:safebox/shared/utils/date_format.dart';

class HistoryListItem extends StatelessWidget {
  const HistoryListItem({
    super.key,
    required this.entry,
    required this.onTap,
    required this.onLongPress,
    this.isSelected = false,
    this.isSelectionMode = false,
  });
  final HistoryEntry entry;
  final VoidCallback? onTap;
  final VoidCallback onLongPress;
  final bool isSelected;
  final bool isSelectionMode;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final iconData = _getIcon(entry.action);
    final iconColor = _getIconColor(entry.action, scheme);
    final displayTitle = _getDisplayTitle(entry, context.l10n);
    final timeLabel = _formatDate(context, entry.createdAt);
    final interactive = onTap != null || isSelectionMode;

    final content = Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          if (isSelectionMode)
            Checkbox(value: isSelected, onChanged: (_) => onTap?.call())
          else
            CircleAvatar(
              backgroundColor: iconColor.withValues(alpha: 0.15),
              child: Icon(iconData, color: iconColor, size: 20),
            ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  timeLabel,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      color: isSelected ? scheme.secondaryContainer : null,
      child: interactive
          ? InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: onTap,
              onLongPress: onLongPress,
              child: content,
            )
          : content,
    );
  }

  IconData _getIcon(HistoryAction action) => switch (action) {
    HistoryAction.updated => Icons.edit_note_outlined,
    HistoryAction.deleted => Icons.delete_outline,
    HistoryAction.conflict => Icons.warning_amber_rounded,
    HistoryAction.addedBySync => Icons.cloud_download_outlined,
    HistoryAction.updatedBySync => Icons.sync_outlined,
    HistoryAction.deletedBySync => Icons.cloud_off_outlined,
  };

  Color _getIconColor(HistoryAction action, ColorScheme scheme) =>
      switch (action) {
        HistoryAction.updated => scheme.secondary,
        HistoryAction.deleted => scheme.tertiary,
        HistoryAction.conflict => scheme.error,
        HistoryAction.addedBySync => scheme.primary,
        HistoryAction.updatedBySync => scheme.secondary,
        HistoryAction.deletedBySync => scheme.tertiary,
      };

  String _getDisplayTitle(HistoryEntry entry, AppLocalizations strings) {
    if (entry.title.isNotEmpty) return entry.title;
    final typeName = _getTypeName(entry.entityType, strings);
    if (entry.action == HistoryAction.deleted) {
      return strings.historySingleDeleted(typeName);
    }
    if (entry.action == HistoryAction.updated) {
      return strings.historySingleUpdated(typeName);
    }
    return typeName;
  }

  String _getTypeName(VaultEntityType type, AppLocalizations strings) =>
      switch (type) {
        VaultEntityType.password => strings.historyTypePassword,
        VaultEntityType.card => strings.historyTypeCard,
        VaultEntityType.otp => strings.historyTypeOtp,
        VaultEntityType.note => strings.historyTypeNote,
        VaultEntityType.identity => strings.historyTypeIdentity,
      };

  String _formatDate(BuildContext context, DateTime dt) {
    final l10n = context.l10n;
    final now = DateTime.now();
    final isToday =
        dt.year == now.year && dt.month == now.month && dt.day == now.day;
    if (isToday) return l10n.historyTodayAt(timeOnly(context, dt));
    return '${shortDate(context, dt)}, ${timeOnly(context, dt)}';
  }
}
