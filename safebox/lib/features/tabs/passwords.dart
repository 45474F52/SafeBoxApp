import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:safebox/shared/custom_controls/disabled_widget.dart';
import 'package:safebox/shared/custom_controls/empty_list_info.dart';
import 'package:safebox/shared/custom_controls/layout_changer.dart';
import 'package:safebox/shared/custom_controls/password_sort_bottomsheet.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/app/l10n/strings.dart';
import 'package:safebox/domain/vault/entities/password_item.dart';
import 'package:safebox/models/passwords_filtering.dart';
import 'package:safebox/features/screen/edit_data/edit_password_screen.dart';
import 'package:safebox/features/screen/passwords/password_security_screen.dart';
import 'package:safebox/features/screen/history/sync_history_screen.dart';
import 'package:safebox/features/screen/history/version_history_screen.dart';
import 'package:safebox/services/app_values.dart';
import 'package:safebox/services/drop_data_dialog.dart';
import 'package:safebox/core/utils/undo_notification.dart';
import 'package:safebox/core/utils/uri_helper.dart';
import 'package:safebox/services/passwords/passwords_sorting.dart';
import 'package:safebox/services/session_manager.dart';
import 'package:safebox/data/vault/repositories/password_repository.dart';

class PasswordsTab extends StatefulWidget {
  const PasswordsTab({super.key});

  @override
  State<PasswordsTab> createState() => _PasswordsTabState();
}

class _PasswordsTabState extends State<PasswordsTab> {
  final _undoManager = UndoNotification();
  String _searchQuery = '';
  Map<String, bool> _filters = {};
  bool _showAll = true;

  @override
  void initState() {
    super.initState();
    context.read<SessionManager>().passwordsRepository.init();
  }

  @override
  void dispose() {
    _undoManager.dispose();
    super.dispose();
  }

  PasswordsSortType _currentSort = PasswordsSortType.groupByDomain;
  bool _sortAscending = true;
  PasswordsFilterMode _filterMode = PasswordsFilterMode.showAll;

  List<PasswordItem> _processedItems(Iterable<PasswordItem> allItems) {
    // Сначала фильтруем
    var items = PasswordsFilterService.filter(
      allItems,
      _searchQuery,
      _filterMode,
    );
    
    // Потом сортируем
    items = PasswordsSortService.sort(items, _currentSort, ascending: _sortAscending);
    
    // Применяем доменную группировку только если нужно для UI
    if (_currentSort == PasswordsSortType.groupByDomain) {
      items = PasswordsSortService.sort(items, PasswordsSortType.groupByDomain);
    }
    
    return items;
  }

  void _updateFiltersMap(AppLocalizations strings, List<PasswordItem> items) {
    final newFilters = <String, bool>{};

    for (final item in items) {
      final domain =
          UriHelper.extractDomain(item.url) ?? strings.othersCategory;
      newFilters[domain] = _filters[domain] ?? true;
    }

    _filters = newFilters;
  }

  List<PasswordItem> _applyFilters(
    AppLocalizations strings,
    List<PasswordItem> items,
  ) {
    // Filter by searching query
    if (_searchQuery.isNotEmpty) {
      items = items
          .where(
            (item) =>
                item.url.contains(_searchQuery) ||
                item.login.contains(_searchQuery) ||
                item.url.contains(_searchQuery),
          )
          .toList();
    }

    // Filter by ShowAll state
    if (!_showAll) {
      items = items.where((item) {
        final domain =
            UriHelper.extractDomain(item.url) ?? strings.othersCategory;
        return _filters[domain] ?? false;
      }).toList();
    }

    // Group passwords by domain
    // Then sort pinned
    items = _sortByDomainAndPin(items);

    return items;
  }

  List<PasswordItem> _sortByDomainAndPin(List<PasswordItem> items) {
    return items..sort((a, b) {
      final domainA = UriHelper.extractDomain(a.url) ?? '';
      final domainB = UriHelper.extractDomain(b.url) ?? '';
      final domainComparison = domainA.compareTo(domainB);

      if (domainComparison != 0) {
        return domainComparison;
      }

      if (a.pinState != b.pinState) {
        return a.pinState ? -1 : 1;
      }

      return 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);

    final session = context.watch<SessionManager>();
    final repository = session.passwordsRepository;

    return ListenableBuilder(
      listenable: repository,
      builder: (context, child) {
        final items = repository.active;
        _updateFiltersMap(strings, items);
        final displayItems = _processedItems(_applyFilters(strings, items));

        return Scaffold(
          resizeToAvoidBottomInset: false,
          appBar: AppBar(
            title: Text(
              items.isNotEmpty ? '${items.length} ${strings.piecesPrefix}' : '',
            ),
            actions: items.isEmpty
                ? null
                : [
                    IconButton(
                      icon: const Icon(Icons.history),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => SyncHistoryScreen<PasswordItem>(
                              currentItems: items,
                              history: repository.history,
                              factory: PasswordItem.fromJson,
                              onRollbackItem: (item) async {
                                await repository.addOrUpdate(item, trackHistory: false);
                              },
                              onRollbackItems: (items) async {
                                for (final item in items) {
                                  await repository.addOrUpdate(item, trackHistory: false);
                                }
                              },
                            ),
                          ),
                        );
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.sort),
                      onPressed: () => showModalBottomSheet(
                        context: context,
                        builder: (context) => PasswordSortBottomsheet(
                          currentSort: _currentSort,
                          currentFilter: _filterMode,
                          ascending: _sortAscending,
                          onSortChanged: (type, ascending) {
                            setState(() {
                              _currentSort = type;
                              _sortAscending = ascending;
                            });
                          },
                          onFilterChanged: (filter) {
                            setState(() {
                              _filterMode = filter;
                            });
                          },
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.filter_list),
                      onPressed: () => _showFilterDialog(strings),
                    ),
                    IconButton(
                      icon: const Icon(Icons.search),
                      onPressed: () => _showSearchDialog(strings),
                    ),
                    IconButton(
                      icon: const Icon(Icons.analytics),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                const PasswordSecurityScreen(),
                          ),
                        );
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _confirmClearData(strings, repository),
                    ),
                  ],
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () async {
              await _navigateAndSave(repository, null);
            },
            child: const Icon(Icons.add),
          ),
          body: displayItems.isEmpty
              ? EmptyListInfo(
                  title: strings.emptyList,
                  description: strings.emptyListPasswordsTip,
                  icon: Icons.key_off,
                )
              : ListView.separated(
                  itemCount: displayItems.length,
                  separatorBuilder: (context, index) {
                    final currentItem = displayItems[index];
                    final nextItem = index < displayItems.length - 1
                        ? displayItems[index + 1]
                        : null;

                    final currentDomain =
                        Uri.tryParse(currentItem.url)?.host ??
                        strings.othersCategory;
                    final nextDomain = nextItem != null
                        ? Uri.tryParse(nextItem.url)?.host ??
                              strings.othersCategory
                        : null;

                    if (nextDomain != currentDomain ||
                        index == displayItems.length - 1) {
                      return const Divider();
                    }

                    return const SizedBox.shrink();
                  },
                  itemBuilder: (context, index) {
                    final item = displayItems[index];
                    final currentDomain =
                        UriHelper.extractDomain(item.url) ??
                        strings.othersCategory;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (index == 0 ||
                            (index > 0 &&
                                UriHelper.extractDomain(
                                      displayItems[index - 1].url,
                                    ) !=
                                    currentDomain))
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16.0,
                              vertical: 8.0,
                            ),
                            child: Text(
                              currentDomain,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16.0,
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurface.withAlpha(135),
                              ),
                            ),
                          ),

                        ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.transparent,
                            child: IconButton(
                              icon: Icon(
                                item.pinState ? Icons.star : Icons.star_border,
                              ),
                              onPressed: () =>
                                  _togglePinState(repository, item),
                            ),
                          ),
                          title: LayoutChanger(
                            defaultLayout: Text(item.login),
                            layouts: {
                              ScreenSize.desktop.minWidth: (context) {
                                return Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [Text(item.login)],
                                    ),
                                    Wrap(
                                      spacing: 8.0,
                                      children: item.tagList.map((tag) {
                                        return Chip(
                                          label: Text(tag),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              10.0,
                                            ),
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                  ],
                                );
                              },
                            },
                          ),
                          subtitle: LayoutChanger(
                            layouts: {
                              ScreenSize.desktop.minWidth: (context) {
                                return Text(item.url);
                              },
                            },
                            defaultLayout: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(item.url),
                                Wrap(
                                  spacing: 8.0,
                                  children: item.tagList.map((tag) {
                                    return Chip(
                                      label: Text(tag),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(
                                          10.0,
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ],
                            ),
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.history),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) {
                                    return VersionHistoryScreen<PasswordItem>(
                                      itemId: item.id,
                                      history: repository.history,
                                      rollbackFactory: PasswordItem.fromJson,
                                      onSaveRestoredItem: repository.addOrUpdate,
                                    );
                                  },
                                ),
                              );
                            },
                          ),
                          onTap: () async {
                            await _navigateAndSave(repository, item);
                          },
                          onLongPress: () async {
                            final confirmed = await showDialog<bool>(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: Text(strings.removeQuestion),
                                content: Text(
                                  Strings.of(
                                    context,
                                  ).removePasswordQuestion(item.url),
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(context, false),
                                    child: Text(strings.cancel),
                                  ),
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(context, true),
                                    child: Text(strings.delete),
                                  ),
                                ],
                              ),
                            );

                            if (confirmed == true) {
                              if (context.mounted) {
                                try {
                                  _undoManager.startAction(
                                    context: context,
                                    undoDuration: const Duration(seconds: 10),
                                    item: item.login,
                                    beforeTimer: () {
                                      repository.tempHide(item.id);
                                    },
                                    afterTimer: () async {
                                      await repository.confirmDelete(item);
                                    },
                                    undo: () {
                                      repository.restoreItem(item);
                                    },
                                  );
                                } catch (_) {
                                  _undoManager.dispose();
                                }
                              }
                            }
                          },
                        ),
                      ],
                    );
                  },
                ),
        );
      },
    );
  }

  Future<void> _navigateAndSave(
    PasswordsRepository repository,
    PasswordItem? item,
  ) async {
    final created = await Navigator.push<PasswordItem>(
      context,
      MaterialPageRoute(
        builder: (context) {
          return EditPasswordScreen(item: item);
        },
      ),
    );

    if (created != null) {
      await repository.addOrUpdate(created);
    }
  }

  Future<void> _showFilterDialog(AppLocalizations strings) async {
    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: Text(strings.filters),
              content: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SwitchListTile(
                      title: Text(strings.showAll),
                      value: _showAll,
                      onChanged: (value) {
                        setStateDialog(() => _showAll = value);
                        setState(() => _showAll = value);
                      },
                    ),
                    Divider(),
                    ..._filters.entries.toList().reversed.map((entry) {
                      return DisabledWidget(
                        justDisable: true,
                        isActive: !_showAll,
                        useBottomPadding: false,
                        child: SwitchListTile(
                          title: Text(entry.key),
                          value: entry.value,
                          onChanged: (value) {
                            setStateDialog(() => _filters[entry.key] = value);
                            setState(() => _filters[entry.key] = value);
                          },
                        ),
                      );
                    }),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  child: Text(strings.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _showSearchDialog(AppLocalizations strings) async {
    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(strings.search),
          content: TextField(
            autofocus: true,
            decoration: InputDecoration(hintText: strings.enterSearchQuery),
            onChanged: (value) {
              setState(() => _searchQuery = value);
            },
          ),
          actions: [
            TextButton(
              child: Text(strings.close),
              onPressed: () => Navigator.pop(context),
            ),
          ],
        );
      },
    );
  }

  void _togglePinState(
    PasswordsRepository repository,
    PasswordItem item,
  ) async {
    final updatedItem = item.copyWith(pinned: !item.pinState);
    await repository.update(updatedItem);
  }

  void _confirmClearData(
    AppLocalizations strings,
    PasswordsRepository repository,
  ) {
    dropDataDialogConfirmation(
      context,
      strings,
      onOk: () async {
        await repository.clear();
      },
    );
  }
}
