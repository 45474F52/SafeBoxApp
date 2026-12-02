import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:safebox/app/theme/app_colors.dart';
import 'package:safebox/presentation/common/widgets/app_list_tile.dart';
import 'package:safebox/presentation/theme/design_tokens.dart';
import 'package:safebox/shared/custom_controls/empty_list_info.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/data/history/change_type.dart';
import 'package:safebox/data/history/item_version.dart';
import 'package:safebox/domain/contracts/storable_item.dart';
import 'package:safebox/data/history/version_history_service.dart';

class VersionHistoryScreen<T extends StorableItem<T>> extends StatelessWidget {
  final String itemId;
  final VersionHistoryService<T> history;
  final Future<void> Function(T restored) onSaveRestoredItem;
  final T Function(Map<String, dynamic>) rollbackFactory;

  const VersionHistoryScreen({
    super.key,
    required this.itemId,
    required this.history,
    required this.onSaveRestoredItem,
    required this.rollbackFactory,
  });

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(strings.changingHistoryTitle)),
      body: FutureBuilder<List<ItemVersion>>(
        future: history.getVersions(itemId),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return Center(child: CircularProgressIndicator());
          }

          final versions = snapshot.data!;
          if (versions.isEmpty) {
            return EmptyListInfo(
              title: strings.emptyList,
              description: strings.noItemHistory,
              icon: Icons.history_toggle_off,
            );
          }

          return ListView.builder(
            itemCount: versions.length,
            itemBuilder: (context, index) {
              final version = versions[index];
              return AppListTile(
                leading: Icon(
                  version.changeType == ChangeType.sync
                      ? Icons.sync
                      : version.changeType == ChangeType.rollback
                      ? Icons.undo
                      : Icons.edit,
                  color: context.colors.success,
                  size: AppIconSize.lg,
                ),
                title: Text(
                  '${_formatDate(version.timestamp)} • ${strings.versionChangeType(version.changeType.name)}',
                  style: AppTextStyles.body,
                ),
                subtitle: Text(version.deviceId, style: AppTextStyles.caption),
                trailing: TextButton(
                  child: Text(strings.restore, style: AppTextStyles.label),
                  onPressed: () => _restore(context, version),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _restore(BuildContext context, ItemVersion version) async {
    final strings = AppLocalizations.of(context);

    final restored = await history.rollback(
      version.itemId,
      version.id,
      rollbackFactory,
    );

    if (restored != null) {
      await history.removeVersion(version);
      await onSaveRestoredItem(restored);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              strings.restoredToMessage(_formatDate(version.timestamp)),
            ),
          ),
        );
        Navigator.pop(context);
      }
    }
  }

  String _formatDate(DateTime date) {
    return DateFormat('dd.MM.yyyy HH:mm').format(date);
  }
}
