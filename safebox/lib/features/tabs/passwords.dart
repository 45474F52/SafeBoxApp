// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:safebox/app/theme/app_colors.dart';
// import 'package:safebox/core/utils/undo_manager.dart';
// import 'package:safebox/domain/usecases/process_passwords.dart';
// import 'package:safebox/presentation/common/widgets/app_list_tile.dart';
// import 'package:safebox/presentation/theme/design_tokens.dart';
// import 'package:safebox/services/clipboard_service.dart';
// import 'package:safebox/shared/custom_controls/disabled_widget.dart';
// import 'package:safebox/shared/custom_controls/empty_list_info.dart';
// import 'package:safebox/shared/custom_controls/layout_changer.dart';
// import 'package:safebox/shared/custom_controls/password_sort_bottomsheet.dart';
// import 'package:safebox/app/l10n/app_localizations.dart';
// import 'package:safebox/app/l10n/app_localizations.dart';
// import 'package:safebox/domain/entities/password_item.dart';
// import 'package:safebox/models/passwords_filtering.dart';
// import 'package:safebox/features/screen/edit_data/edit_password_screen.dart';
// import 'package:safebox/features/screen/passwords/password_security_screen.dart';
// import 'package:safebox/features/screen/history/sync_history_screen.dart';
// import 'package:safebox/features/screen/history/version_history_screen.dart';
// import 'package:safebox/services/app_values.dart';
// import 'package:safebox/services/drop_data_dialog.dart';
// import 'package:safebox/core/utils/uri_helper.dart';
// import 'package:safebox/presentation/features/passwords/bloc/passwords_bloc.dart';

// class PasswordsTab extends StatefulWidget {
//   const PasswordsTab({super.key});

//   @override
//   State<PasswordsTab> createState() => _PasswordsTabState();
// }

// class _PasswordsTabState extends State<PasswordsTab> {
//   final _undoManager = UndoManager<PasswordItem>();
//   String _searchQuery = '';
//   Map<String, bool> _filters = {};
//   bool _showAll = true;
//   PasswordsSortType _currentSort = PasswordsSortType.groupByDomain;
//   bool _sortAscending = true;
//   PasswordsFilterMode _filterMode = PasswordsFilterMode.showAll;

//   @override
//   void initState() {
//     super.initState();
//     context.read<PasswordsBloc>().add(const LoadPasswordsRequested());
//   }

//   void _updateFiltersMap(AppLocalizations strings, List<PasswordItem> items) {
//     final newFilters = <String, bool>{};
//     for (final item in items) {
//       final domain =
//           UriHelper.extractDomain(item.url) ?? strings.othersCategory;
//       newFilters[domain] = _filters[domain] ?? true;
//     }
//     _filters = newFilters;
//   }

//   void _dispatchProcessPasswords() {
//     final bloc = context.read<PasswordsBloc>();
//     final strings = AppLocalizations.of(context);
//     bloc.add(
//       ProcessPasswordsRequested(
//         PasswordsProcessParams(
//           searchQuery: _searchQuery,
//           filterMode: _filterMode,
//           sortType: _currentSort,
//           sortAscending: _sortAscending,
//           filters: _filters,
//           showAll: _showAll,
//           othersCategory: strings.othersCategory,
//         ),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final strings = AppLocalizations.of(context);
//     return BlocConsumer<PasswordsBloc, PasswordsState>(
//       listener: (context, state) {
//         if (state is PasswordsLoaded) {
//           _updateFiltersMap(strings, state.passwords);
//           _dispatchProcessPasswords();
//         }
//       },
//       builder: (context, state) {
//         if (state is PasswordsLoading) {
//           return const Scaffold(
//             body: Center(child: CircularProgressIndicator()),
//           );
//         }
//         if (state is PasswordsError) {
//           return Scaffold(
//             body: Center(child: Text('Ошибка: ${state.message}')),
//           );
//         }
//         final displayItems = state is PasswordsProcessed
//             ? state.passwords
//             : <PasswordItem>[];
//         final bloc = context.read<PasswordsBloc>();

//         return Scaffold(
//           resizeToAvoidBottomInset: false,
//           appBar: AppBar(
//             title: Text(
//               displayItems.isNotEmpty
//                   ? '${displayItems.length} ${strings.piecesPrefix}'
//                   : '',
//             ),
//             actions: displayItems.isEmpty
//                 ? null
//                 : [
//                     IconButton(
//                       icon: const Icon(Icons.search),
//                       onPressed: () => _showSearchDialog(strings),
//                     ),
//                     PopupMenuButton<String>(
//                       icon: const Icon(Icons.more_vert),
//                       onSelected: (value) {
//                         switch (value) {
//                           case 'history':
//                             Navigator.push(
//                               context,
//                               MaterialPageRoute(
//                                 builder: (context) =>
//                                     SyncHistoryScreen<PasswordItem>(
//                                       currentItems: displayItems,
//                                       history: bloc.repository.history,
//                                       factory: PasswordItem.fromJson,
//                                       onRollbackItem: (item) async {
//                                         bloc.add(
//                                           SavePasswordRequested(
//                                             item.copyWith(deletedAt: null),
//                                           ),
//                                         );
//                                       },
//                                       onRollbackItems: (rollbackItems) async {
//                                         for (final item in rollbackItems) {
//                                           bloc.add(
//                                             SavePasswordRequested(
//                                               item.copyWith(deletedAt: null),
//                                             ),
//                                           );
//                                         }
//                                       },
//                                     ),
//                               ),
//                             );
//                             break;
//                           case 'sort':
//                             showModalBottomSheet(
//                               context: context,
//                               builder: (context) => PasswordSortBottomsheet(
//                                 currentSort: _currentSort,
//                                 currentFilter: _filterMode,
//                                 ascending: _sortAscending,
//                                 onSortChanged: (type, ascending) {
//                                   setState(() {
//                                     _currentSort = type;
//                                     _sortAscending = ascending;
//                                   });
//                                   _dispatchProcessPasswords();
//                                 },
//                                 onFilterChanged: (filter) {
//                                   setState(() => _filterMode = filter);
//                                   _dispatchProcessPasswords();
//                                 },
//                               ),
//                             );
//                             break;
//                           case 'filter':
//                             _showFilterDialog(strings);
//                             break;
//                           case 'analytics':
//                             Navigator.push(
//                               context,
//                               MaterialPageRoute(
//                                 builder: (context) =>
//                                     const PasswordSecurityScreen(),
//                               ),
//                             );
//                             break;
//                           case 'clear':
//                             _confirmClearData(strings, bloc);
//                             break;
//                         }
//                       },
//                       itemBuilder: (context) => [
//                         PopupMenuItem(
//                           value: 'history',
//                           child: ListTile(
//                             leading: const Icon(Icons.history, size: 20.0),
//                             title: Text(strings.changingHistoryTitle),
//                             contentPadding: EdgeInsets.zero,
//                           ),
//                         ),
//                         PopupMenuItem(
//                           value: 'sort',
//                           child: ListTile(
//                             leading: const Icon(Icons.sort, size: 20.0),
//                             title: Text(strings.sort),
//                             contentPadding: EdgeInsets.zero,
//                           ),
//                         ),
//                         PopupMenuItem(
//                           value: 'filter',
//                           child: ListTile(
//                             leading: const Icon(Icons.filter_list, size: 20.0),
//                             title: Text(strings.filter),
//                             contentPadding: EdgeInsets.zero,
//                           ),
//                         ),
//                         const PopupMenuDivider(),
//                         PopupMenuItem(
//                           value: 'analytics',
//                           child: ListTile(
//                             leading: const Icon(Icons.analytics, size: 20.0),
//                             title: Text(strings.securityStatsTitle),
//                             contentPadding: EdgeInsets.zero,
//                           ),
//                         ),
//                         PopupMenuItem(
//                           value: 'clear',
//                           child: ListTile(
//                             leading: Icon(
//                               Icons.delete,
//                               color: context.colors.iconError,
//                               size: 20.0,
//                             ),
//                             title: Text(
//                               strings.clearData,
//                               style: TextStyle(color: context.colors.textError),
//                             ),
//                             contentPadding: EdgeInsets.zero,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ],
//           ),
//           floatingActionButton: FloatingActionButton(
//             onPressed: () => _navigateAndSave(bloc, null),
//             child: const Icon(Icons.add),
//           ),
//           body: displayItems.isEmpty
//               ? EmptyListInfo(
//                   title: strings.emptyList,
//                   description: strings.emptyListPasswordsTip,
//                   icon: Icons.key_off,
//                 )
//               : ListView.separated(
//                   key: const PageStorageKey<String>('passwords_list'),
//                   addAutomaticKeepAlives: false,
//                   addRepaintBoundaries: true,
//                   itemCount: displayItems.length,
//                   separatorBuilder: (context, index) {
//                     final currentItem = displayItems[index];
//                     final nextItem = index < displayItems.length - 1
//                         ? displayItems[index + 1]
//                         : null;
//                     final currentDomain =
//                         Uri.tryParse(currentItem.url)?.host ??
//                         strings.othersCategory;
//                     final nextDomain = nextItem != null
//                         ? Uri.tryParse(nextItem.url)?.host ??
//                               strings.othersCategory
//                         : null;
//                     if (nextDomain != currentDomain ||
//                         index == displayItems.length - 1) {
//                       return const Divider();
//                     }
//                     return const SizedBox.shrink();
//                   },
//                   itemBuilder: (context, index) {
//                     final item = displayItems[index];
//                     final currentDomain =
//                         UriHelper.extractDomain(item.url) ??
//                         strings.othersCategory;
//                     final previousDomain = index > 0
//                         ? UriHelper.extractDomain(displayItems[index - 1].url)
//                         : null;
//                     final showHeader =
//                         index == 0 || previousDomain != currentDomain;

//                     return Column(
//                       key: ValueKey<String>('password_${item.id}'),
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         if (showHeader)
//                           Padding(
//                             key: ValueKey<String>(
//                               'header_${currentDomain}_$index',
//                             ),
//                             padding: const EdgeInsets.symmetric(
//                               horizontal: AppSpacing.lg,
//                               vertical: AppSpacing.sm,
//                             ),
//                             child: Text(
//                               currentDomain,
//                               style: AppTextStyles.body.copyWith(
//                                 fontWeight: FontWeight.bold,
//                                 color: context.colors.textSecondary,
//                               ),
//                             ),
//                           ),
//                         AppListTile(
//                           key: ValueKey<String>('tile_${item.id}'),
//                           leading: CircleAvatar(
//                             backgroundColor: Colors.transparent,
//                             child: IconButton(
//                               icon: Icon(
//                                 item.pinState ? Icons.star : Icons.star_border,
//                                 size: AppIconSize.lg,
//                               ),
//                               onPressed: () =>
//                                   bloc.add(PinPasswordRequested(item)),
//                             ),
//                           ),
//                           title: LayoutChanger(
//                             defaultLayout: Text(
//                               item.login,
//                               style: AppTextStyles.body,
//                             ),
//                             layouts: {
//                               ScreenSize.desktop.minWidth: (context) {
//                                 return Row(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   mainAxisAlignment:
//                                       MainAxisAlignment.spaceBetween,
//                                   children: [
//                                     Column(
//                                       crossAxisAlignment:
//                                           CrossAxisAlignment.start,
//                                       children: [
//                                         Text(
//                                           item.login,
//                                           style: AppTextStyles.body,
//                                         ),
//                                       ],
//                                     ),
//                                     Wrap(
//                                       spacing: AppSpacing.sm,
//                                       children: item.tagList.map((tag) {
//                                         return Chip(
//                                           label: Text(
//                                             tag,
//                                             style: AppTextStyles.caption,
//                                           ),
//                                           shape: RoundedRectangleBorder(
//                                             borderRadius: BorderRadius.circular(
//                                               AppRadius.sm,
//                                             ),
//                                           ),
//                                         );
//                                       }).toList(),
//                                     ),
//                                   ],
//                                 );
//                               },
//                             },
//                           ),
//                           subtitle: LayoutChanger(
//                             layouts: {
//                               ScreenSize.desktop.minWidth: (context) =>
//                                   Text(item.url, style: AppTextStyles.caption),
//                             },
//                             defaultLayout: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Text(item.url, style: AppTextStyles.caption),
//                                 Wrap(
//                                   spacing: AppSpacing.sm,
//                                   children: item.tagList.map((tag) {
//                                     return Chip(
//                                       label: Text(
//                                         tag,
//                                         style: AppTextStyles.caption,
//                                       ),
//                                       shape: RoundedRectangleBorder(
//                                         borderRadius: BorderRadius.circular(
//                                           AppRadius.sm,
//                                         ),
//                                       ),
//                                     );
//                                   }).toList(),
//                                 ),
//                               ],
//                             ),
//                           ),
//                           trailing: PopupMenuButton(
//                             icon: const Icon(
//                               Icons.more_horiz,
//                               size: AppIconSize.lg,
//                             ),
//                             itemBuilder: (context) => <PopupMenuEntry>[
//                               PopupMenuItem(
//                                 onTap: () =>
//                                     ClipboardService.instance.copy(item.login),
//                                 child: Row(
//                                   spacing: AppSpacing.lg,
//                                   children: [
//                                     const Icon(
//                                       Icons.contact_mail,
//                                       size: AppIconSize.md,
//                                     ),
//                                     Text(
//                                       strings.copyLogin,
//                                       style: AppTextStyles.body,
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                               PopupMenuItem(
//                                 onTap: () => ClipboardService.instance.copy(
//                                   item.password,
//                                 ),
//                                 child: Row(
//                                   spacing: AppSpacing.lg,
//                                   children: [
//                                     const Icon(
//                                       Icons.password,
//                                       size: AppIconSize.md,
//                                     ),
//                                     Text(
//                                       strings.copyPassword,
//                                       style: AppTextStyles.body,
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                               const PopupMenuDivider(),
//                               PopupMenuItem(
//                                 onTap: () => Navigator.push(
//                                   context,
//                                   MaterialPageRoute(
//                                     builder: (context) =>
//                                         VersionHistoryScreen<PasswordItem>(
//                                           itemId: item.id,
//                                           history: bloc.repository.history,
//                                           rollbackFactory:
//                                               PasswordItem.fromJson,
//                                           onSaveRestoredItem:
//                                               (restoredItem) async {
//                                                 bloc.add(
//                                                   SavePasswordRequested(
//                                                     restoredItem.copyWith(
//                                                       deletedAt: null,
//                                                     ),
//                                                   ),
//                                                 );
//                                               },
//                                         ),
//                                   ),
//                                 ),
//                                 child: Row(
//                                   spacing: AppSpacing.lg,
//                                   children: [
//                                     const Icon(
//                                       Icons.history,
//                                       size: AppIconSize.md,
//                                     ),
//                                     Text(
//                                       strings.showHistory,
//                                       style: AppTextStyles.body,
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                               PopupMenuItem(
//                                 onTap: () =>
//                                     bloc.add(PinPasswordRequested(item)),
//                                 child: Row(
//                                   spacing: AppSpacing.lg,
//                                   children: item.pinState
//                                       ? [
//                                           const Icon(
//                                             Icons.push_pin_outlined,
//                                             size: AppIconSize.md,
//                                           ),
//                                           Text(
//                                             strings.unpin,
//                                             style: AppTextStyles.body,
//                                           ),
//                                         ]
//                                       : [
//                                           const Icon(
//                                             Icons.push_pin,
//                                             size: AppIconSize.md,
//                                           ),
//                                           Text(
//                                             strings.pin,
//                                             style: AppTextStyles.body,
//                                           ),
//                                         ],
//                                 ),
//                               ),
//                               PopupMenuItem(
//                                 onTap: () => _navigateAndSave(bloc, item),
//                                 child: Row(
//                                   spacing: AppSpacing.lg,
//                                   children: [
//                                     const Icon(
//                                       Icons.edit,
//                                       size: AppIconSize.md,
//                                     ),
//                                     Text(
//                                       strings.edit,
//                                       style: AppTextStyles.body,
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                               PopupMenuItem(
//                                 onTap: () => _doRemove(bloc, item, strings),
//                                 child: Row(
//                                   spacing: AppSpacing.lg,
//                                   children: [
//                                     Icon(
//                                       Icons.delete,
//                                       color: context.colors.iconError,
//                                       size: AppIconSize.md,
//                                     ),
//                                     Text(
//                                       strings.remove,
//                                       style: AppTextStyles.body.copyWith(
//                                         color: context.colors.textError,
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             ],
//                           ),
//                           onTap: () => _navigateAndSave(bloc, item),
//                           onLongPress: () => _doRemove(bloc, item, strings),
//                         ),
//                       ],
//                     );
//                   },
//                 ),
//         );
//       },
//     );
//   }

//   Future<void> _doRemove(
//     PasswordsBloc bloc,
//     PasswordItem item,
//     AppLocalizations strings,
//   ) async {
//     final confirmed = await showDialog<bool>(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: Text(strings.removeQuestion),
//         content: Text(strings.removePasswordQuestion(item.url)),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context, false),
//             child: Text(strings.cancel),
//           ),
//           TextButton(
//             onPressed: () => Navigator.pop(context, true),
//             child: Text(strings.delete),
//           ),
//         ],
//       ),
//     );
//     if (confirmed == true && mounted) {
//       _undoManager.deleteWithUndo(
//         context: context,
//         item: item,
//         duration: const Duration(seconds: 10),
//         getItemInfo: (i) => i.login.isNotEmpty ? i.login : i.url,
//         onDelete: () async {
//           bloc.add(DeletePasswordRequested(item));
//         },
//         onRestore: (i) async {
//           bloc.add(RestorePasswordRequested(i));
//         },
//       );
//     }
//   }

//   Future<void> _navigateAndSave(PasswordsBloc bloc, PasswordItem? item) async {
//     final created = await Navigator.push<PasswordItem>(
//       context,
//       MaterialPageRoute(builder: (context) => EditPasswordScreen(item: item)),
//     );
//     if (created != null && mounted) {
//       bloc.add(SavePasswordRequested(created));
//     }
//   }

//   Future<void> _showFilterDialog(AppLocalizations strings) async {
//     await showDialog(
//       context: context,
//       builder: (context) {
//         return StatefulBuilder(
//           builder: (context, setStateDialog) {
//             return AlertDialog(
//               title: Text(strings.filters),
//               content: SingleChildScrollView(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     SwitchListTile(
//                       title: Text(strings.showAll),
//                       value: _showAll,
//                       onChanged: (value) {
//                         setStateDialog(() => _showAll = value);
//                         setState(() => _showAll = value);
//                         _dispatchProcessPasswords();
//                       },
//                     ),
//                     const Divider(),
//                     ..._filters.entries.toList().reversed.map((entry) {
//                       return DisabledWidget(
//                         justDisable: true,
//                         isActive: !_showAll,
//                         useBottomPadding: false,
//                         child: SwitchListTile(
//                           title: Text(entry.key),
//                           value: entry.value,
//                           onChanged: (value) {
//                             setStateDialog(() => _filters[entry.key] = value);
//                             setState(() => _filters[entry.key] = value);
//                             _dispatchProcessPasswords();
//                           },
//                         ),
//                       );
//                     }),
//                   ],
//                 ),
//               ),
//               actions: [
//                 TextButton(
//                   child: Text(strings.close),
//                   onPressed: () => Navigator.pop(context),
//                 ),
//               ],
//             );
//           },
//         );
//       },
//     );
//   }

//   Future<void> _showSearchDialog(AppLocalizations strings) async {
//     await showDialog(
//       context: context,
//       builder: (context) {
//         return AlertDialog(
//           title: Text(strings.search),
//           content: TextField(
//             autofocus: true,
//             decoration: InputDecoration(hintText: strings.enterSearchQuery),
//             onChanged: (value) {
//               setState(() => _searchQuery = value);
//               _dispatchProcessPasswords();
//             },
//           ),
//           actions: [
//             TextButton(
//               child: Text(strings.close),
//               onPressed: () => Navigator.pop(context),
//             ),
//           ],
//         );
//       },
//     );
//   }

//   void _confirmClearData(AppLocalizations strings, PasswordsBloc bloc) {
//     dropDataDialogConfirmation(
//       context,
//       strings,
//       onOk: () async {
//         await bloc.repository.clear();
//         if (!mounted) return;
//         bloc.add(const LoadPasswordsRequested());
//       },
//     );
//   }
// }
