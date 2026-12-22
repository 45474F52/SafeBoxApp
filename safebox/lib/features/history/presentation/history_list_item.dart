import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/domain/entities/history_entry.dart';
import 'package:safebox/domain/entities/vault_entity_type.dart';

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
    final timeLabel = _formatDate(entry.createdAt, context.l10n);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      color: isSelected ? scheme.secondaryContainer : null,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(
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
        ),
      ),
    );
  }

  IconData _getIcon(HistoryAction action) {
    switch (action) {
      case HistoryAction.updated:
        return Icons.edit_note_outlined;
      case HistoryAction.deleted:
        return Icons.delete_outline;
      case HistoryAction.conflict:
        return Icons.warning_amber_rounded;
      case HistoryAction.addedBySync:
        return Icons.cloud_download_outlined;
      case HistoryAction.updatedBySync:
        return Icons.sync_outlined;
      case HistoryAction.deletedBySync:
        return Icons.cloud_off_outlined;
    }
  }

  Color _getIconColor(HistoryAction action, ColorScheme scheme) {
    switch (action) {
      case HistoryAction.updated:
        return scheme.secondary;
      case HistoryAction.deleted:
        return scheme.tertiary;
      case HistoryAction.conflict:
        return scheme.error;
      case HistoryAction.addedBySync:
        return scheme.primary;
      case HistoryAction.updatedBySync:
        return scheme.secondary;
      case HistoryAction.deletedBySync:
        return scheme.tertiary;
    }
  }

  String _getDisplayTitle(HistoryEntry entry, AppLocalizations strings) {
    if (entry.title.isNotEmpty) {
      return entry.title;
    }

    final typeName = _getTypeName(entry.entityType, strings);

    if (entry.action == HistoryAction.deleted) {
      return strings.historySingleDeleted(typeName);
    }
    if (entry.action == HistoryAction.updated) {
      return strings.historySingleUpdated(typeName);
    }

    return typeName;
  }

  String _getTypeName(VaultEntityType type, AppLocalizations strings) {
    switch (type) {
      case VaultEntityType.password:
        return strings.historyTypePassword;
      case VaultEntityType.card:
        return strings.historyTypeCard;
      case VaultEntityType.otp:
        return strings.historyTypeOtp;
      case VaultEntityType.note:
        return strings.historyTypeNote;
      case VaultEntityType.identity:
        return strings.historyTypeIdentity;
    }
  }

  String _formatDate(DateTime dt, AppLocalizations strings) {
    final now = DateTime.now();
    final isToday =
        dt.year == now.year && dt.month == now.month && dt.day == now.day;

    final time =
        '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';

    if (isToday) {
      return strings.historyTodayAt(time);
    }

    return '${dt.day.toString().padLeft(2, '0')}.${dt.month.toString().padLeft(2, '0')}.${dt.year}, $time';
  }
}
