import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:safebox/app/theme/app_colors.dart';
import 'package:safebox/presentation/theme/design_tokens.dart';
import 'package:safebox/shared/custom_controls/empty_list_info.dart';
import 'package:safebox/shared/custom_controls/version_comparison_dialog.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/data/history/item_version.dart';
import 'package:safebox/core/utils/snackbar_provider.dart';
import 'package:safebox/domain/contracts/storable_item.dart';
import 'package:safebox/data/history/version_history_service.dart';

class SyncHistoryScreen<T extends StorableItem<T>> extends StatefulWidget {
  final List<T> currentItems;
  final VersionHistoryService<T> history;
  final T Function(Map<String, dynamic> json) factory;
  final void Function(T item) onRollbackItem;
  final void Function(List<T> items) onRollbackItems;

  const SyncHistoryScreen({
    super.key,
    required this.currentItems,
    required this.history,
    required this.factory,
    required this.onRollbackItem,
    required this.onRollbackItems,
  });

  @override
  State<StatefulWidget> createState() => _SyncHistoryScreenState<T>();
}

final class _SyncHistoryScreenState<T extends StorableItem<T>>
    extends State<SyncHistoryScreen<T>> {
  DateTime? _selectedDate;
  List<ItemVersion> _allVersions = [];
  List<ItemVersion> _filteredVersions = [];

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: widget.history.getAllVersions(),
      builder: (context, snapshot) {
        final strings = AppLocalizations.of(context);

        if (!snapshot.hasData) {
          return Scaffold(
            appBar: AppBar(),
            body: Center(child: CircularProgressIndicator()),
          );
        }

        _allVersions = snapshot.data!;
        if (_allVersions.isEmpty) {
          return Scaffold(
            appBar: AppBar(),
            body: EmptyListInfo(
              title: strings.emptyList,
              description: strings.noHistoryVersions,
              icon: Icons.history_toggle_off,
            ),
          );
        }

        _filteredVersions = _selectedDate == null
            ? widget.history.getLatestSessionChanges(_allVersions)
            : _allVersions
                  .where(
                    (v) =>
                        v.timestamp.year == _selectedDate!.year &&
                        v.timestamp.month == _selectedDate!.month &&
                        v.timestamp.day == _selectedDate!.day &&
                        v.timestamp.hour == _selectedDate!.hour &&
                        v.timestamp.minute == _selectedDate!.minute,
                  )
                  .toList();

        return Scaffold(
          appBar: AppBar(
            title: Text(strings.changingHistoryTitle),
            actions: [
              IconButton(
                icon: const Icon(Icons.calendar_today),
                tooltip: strings.filterByTime,
                onPressed: () => _selectDate(context),
              ),
              if (_selectedDate != null) ...[
                IconButton(
                  icon: const Icon(Icons.clear),
                  tooltip: strings.clearFilter,
                  onPressed: () => setState(() => _selectedDate = null),
                ),
              ],
              IconButton(
                icon: const Icon(Icons.history),
                tooltip: strings.rollbackAll,
                onPressed: () => _rollbackAll(context, _filteredVersions),
              ),
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                tooltip: strings.deleteCurrentHistory,
                onPressed: () async {
                  for (final version in _filteredVersions) {
                    await widget.history.removeVersion(version);
                  }
                  setState(() {});
                },
              ),
              IconButton(
                icon: const Icon(Icons.delete_forever, color: Colors.red),
                tooltip: strings.deleteHistory,
                onPressed: () async {
                  await widget.history.clear();
                  setState(() {});
                },
              ),
            ],
          ),
          body: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                margin: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  border: Border.all(color: context.colors.info.withAlpha(128)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.sync,
                          color: context.colors.info,
                          size: AppIconSize.lg,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          strings.totalRecords(_filteredVersions.length),
                          style: AppTextStyles.label.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    if (_selectedDate != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.xs,
                        ),
                        decoration: BoxDecoration(
                          color: context.colors.info,
                          borderRadius: BorderRadius.circular(AppRadius.full),
                        ),
                        child: Text(
                          _formatDateTime(_selectedDate!),
                          style: AppTextStyles.caption.copyWith(
                            color: context.colors.textOnPrimary,
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              Expanded(
                child: _filteredVersions.isEmpty
                    ? EmptyListInfo(
                        title: strings.noItemsFound,
                        description: strings.noChangeSessionsFound,
                        icon: Icons.mobiledata_off,
                      )
                    : ListView.builder(
                        itemCount: _filteredVersions.length,
                        itemBuilder: (context, index) {
                          final version = _filteredVersions[index];

                          return Card(
                            margin: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.lg,
                              vertical: AppSpacing.sm,
                            ),
                            child: ListTile(
                              leading: Icon(
                                Icons.sync,
                                color: context.colors.info,
                                size: AppIconSize.lg,
                              ),
                              title: Text(
                                _formatDateTime(version.timestamp),
                                style: AppTextStyles.body,
                              ),
                              subtitle: Text(
                                '${strings.versionDeviceInfo(version.deviceId)}\n'
                                '${strings.versionChangeType(version.changeType.name)}\n'
                                '${strings.versionsOfItemTypeInfo('$T', version.itemId)}',
                                style: AppTextStyles.caption,
                              ),
                              trailing: IconButton(
                                icon: Icon(
                                  Icons.restore,
                                  color: context.colors.warning,
                                  size: AppIconSize.lg,
                                ),
                                onPressed: () =>
                                    _confirmRollback(context, version),
                              ),
                              onTap: () =>
                                  _showVersionComparison(context, version),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _rollbackAll(BuildContext context, List<ItemVersion> versions) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        final strings = AppLocalizations.of(context);

        return AlertDialog(
          title: Text(strings.rollbackAll),
          content: Text(
            strings.rollbackAllQuestion(
              versions.length,
              _formatDateTime(versions.first.timestamp),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(strings.cancel),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: Text(strings.rollback),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      final items = <T>[];
      for (final version in versions) {
        final item = await widget.history.rollback(
          version.itemId,
          version.id,
          widget.factory,
        );
        if (item != null) {
          await widget.history.removeVersion(version);
          items.add(item);
        }
      }
      if (items.isNotEmpty && context.mounted) {
        SnackBarProvider.showSuccess(
          context,
          AppLocalizations.of(context).rollbackSuccessfully,
        );
        widget.onRollbackItems(items);
      }
    }
  }

  void _confirmRollback(BuildContext context, ItemVersion version) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        final strings = AppLocalizations.of(context);

        return AlertDialog(
          title: Text(strings.rollback),
          content: Text(
            strings.rollbackAllQuestion(1, _formatDateTime(version.timestamp)),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(strings.cancel),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: Text(strings.rollback),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      final item = await widget.history.rollback(
        version.itemId,
        version.id,
        widget.factory,
      );

      if (item != null) {
        await widget.history.removeVersion(version);
        if (context.mounted) {
          SnackBarProvider.showSuccess(
            context,
            AppLocalizations.of(context).rollbackSuccessfully,
          );
        }
        widget.onRollbackItem(item);
      }
    }
  }

  Future<void> _showVersionComparison(
    BuildContext context,
    ItemVersion version,
  ) async {
    final currentItem = widget.currentItems.firstWhere(
      (item) => item.id == version.itemId,
    );

    final oldItem = await widget.history.rollback(
      version.itemId,
      version.id,
      widget.factory,
    );
    if (!context.mounted) {
      return;
    }
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => Dialog(
        insetPadding: EdgeInsets.symmetric(
          horizontal: MediaQuery.of(context).size.width > 600 ? 50 : 16,
          vertical: 24,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width > 600
                ? 700
                : double.infinity,
            maxHeight: MediaQuery.of(context).size.height * 0.8,
          ),
          child: VersionComparisonDialog(
            version: version,
            currentItem: currentItem,
            oldItem: oldItem,
            onRollback: () async {
              Navigator.pop(context);
              final item = await widget.history.rollback(
                version.itemId,
                version.id,
                widget.factory,
              );
              if (item != null) {
                await widget.history.removeVersion(version);
                if (context.mounted) {
                  SnackBarProvider.showSuccess(
                    context,
                    AppLocalizations.of(context).rollbackSuccessfully,
                  );
                }
                widget.onRollbackItem(item);
              }
            },
            onDelete: () {
              Navigator.pop(context);
              _confirmDeleteVersion(context, version);
            },
          ),
        ),
      ),
    );
  }

  void _confirmDeleteVersion(BuildContext context, ItemVersion version) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        final strings = AppLocalizations.of(context);

        return AlertDialog(
          title: Text(strings.deleteHistory),
          content: Text(
            strings.deleteVersionQuestion(_formatDateTime(version.timestamp)),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(strings.cancel),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: Text(strings.delete),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await widget.history.removeVersion(version);
      if (context.mounted) {
        SnackBarProvider.showSuccess(
          context,
          AppLocalizations.of(context).versionDeleteSuccessfully,
        );
      }
      setState(() {});
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (!context.mounted) return;

    if (picked != null) {
      final TimeOfDay? time = await showTimePicker(
        context: context,
        initialTime: _selectedDate == null
            ? TimeOfDay.now()
            : TimeOfDay.fromDateTime(_selectedDate!),
      );

      if (mounted && time != null) {
        final newDateTime = DateTime(
          picked.year,
          picked.month,
          picked.day,
          time.hour,
          time.minute,
        );

        if (newDateTime != _selectedDate) {
          setState(() {
            _selectedDate = newDateTime;
          });
        }
      }
    }
  }

  String _formatTime(DateTime date) {
    return DateFormat('HH:mm').format(date);
  }

  String _formatDateTime(DateTime date) {
    return DateFormat('dd.MM.yyyy ${_formatTime(date)}').format(date);
  }
}
