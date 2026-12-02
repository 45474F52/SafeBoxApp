// import 'package:safebox/core/di/injection.dart';
// import 'package:safebox/domain/repositories/passwords_repository.dart';
// import 'dart:io';

// import 'package:file_picker/file_picker.dart';
// import 'package:flutter/material.dart';
// import 'package:safebox/shared/custom_controls/empty_list_info.dart';
// import 'package:safebox/shared/custom_controls/export_item_card.dart';
// import 'package:safebox/shared/custom_controls/layout_changer.dart';
// import 'package:safebox/shared/custom_controls/settings/iterable_setting.dart';
// import 'package:safebox/app/l10n/app_localizations.dart';
// import 'package:safebox/app/l10n/app_localizations.dart';
// import 'package:safebox/domain/entities/password_item.dart';
// import 'package:safebox/services/app_values.dart';
// import 'package:safebox/services/export_import/csv_exporter.dart';
// import 'package:safebox/services/export_import/csv_separator.dart';
// import 'package:safebox/services/export_import/export_choice.dart';
// import 'package:safebox/services/export_import/export_provider.dart';
// import 'package:safebox/services/export_import/import_item.dart';
// import 'package:safebox/services/export_import/import_status.dart';
// import 'package:safebox/core/utils/platform_extensions.dart';
// import 'package:safebox/core/utils/snackbar_provider.dart';

// final class ExportScreen extends StatefulWidget {
//   const ExportScreen({super.key});

//   @override
//   State<StatefulWidget> createState() => _ExportScreenState();
// }

// final class _ExportScreenState extends State<ExportScreen> {
//   bool _isLoading = false;
//   final List<ImportItem> _exportedItems = [];
//   Set<String> _selectedIds = {};
//   bool get _hasDeletedItems =>
//       _exportedItems.isNotEmpty && _exportedItems.any((x) => x.item.isDeleted);

//   void _loadItems(PasswordsRepository pRepo) async {
//     setState(() => _isLoading = true);
//     _exportedItems.clear();
//     _exportedItems.addAll(
//       pRepo.all.map(
//         (x) => ImportItem(
//           item: x,
//           status: x.isDeleted ? ImportStatus.waiting : ImportStatus.success,
//         ),
//       ),
//     );
//     await Future.delayed(const Duration(seconds: 1));
//     setState(() {
//       _isLoading = false;
//     });
//   }

//   @override
//   void initState() {
//     super.initState();
//     _loadItems(getIt<PasswordsRepository>());
//   }

//   @override
//   Widget build(BuildContext context) {
//     final strings = AppLocalizations.of(context);

//     final pRepo = getIt<PasswordsRepository>();

//     return Scaffold(
//       appBar: AppBar(title: Text(strings.exportData)),
//       body: Padding(
//         padding: const EdgeInsetsGeometry.symmetric(
//           vertical: 8.0,
//           horizontal: 16.0,
//         ),
//         child: _isLoading
//             ? const Center(child: CircularProgressIndicator())
//             : pRepo.all.isEmpty
//               ? EmptyListInfo(
//                 title: strings.emptyList,
//                 description: strings.emptyListForExportTip,
//                 icon: Icons.file_upload_off,
//               )
//               : Column(
//                 children: [
//                   _buildImportToolbar(strings, pRepo),
//                   const SizedBox(height: 16.0),
//                   Expanded(
//                     child: ListView.builder(
//                       itemCount: _exportedItems.length,
//                       itemBuilder: (context, index) {
//                         final current = _exportedItems[index];
//                         final id = current.item.id;
//                         return ExportItemCard(
//                           importItem: current,
//                           isSelected: _selectedIds.contains(id),
//                           onSelectionChanged: (value) {
//                             setState(() {
//                               if (value == true) {
//                                 _selectedIds.add(id);
//                               } else {
//                                 _selectedIds.remove(id);
//                               }
//                             });
//                           },
//                           onDelete: () => setState(() {
//                             _exportedItems.removeAt(index);
//                             _selectedIds.remove(id);
//                           }),
//                           onRetry: () async {
//                             if (current.item.isDeleted) {
//                               final result = await showDialog<bool>(
//                                 context: context,
//                                 builder: (context) {
//                                   return AlertDialog(
//                                     icon: Icon(Icons.question_mark),
//                                     title: Text(strings.undoDeletionQuestion),
//                                     content: SizedBox(
//                                       width: double.maxFinite,
//                                       child: Column(
//                                         mainAxisSize: MainAxisSize.min,
//                                         crossAxisAlignment:
//                                             CrossAxisAlignment.start,
//                                         children: [
//                                           LayoutChanger(
//                                             defaultLayout: Text(
//                                               current.item.login,
//                                             ),
//                                             layouts: {
//                                               ScreenSize
//                                                   .desktop
//                                                   .minWidth: (context) {
//                                                 return Row(
//                                                   crossAxisAlignment:
//                                                       CrossAxisAlignment.start,
//                                                   mainAxisAlignment:
//                                                       MainAxisAlignment
//                                                           .spaceBetween,
//                                                   children: [
//                                                     Column(
//                                                       crossAxisAlignment:
//                                                           CrossAxisAlignment
//                                                               .start,
//                                                       children: [
//                                                         Text(
//                                                           current.item.login,
//                                                         ),
//                                                       ],
//                                                     ),
//                                                     Wrap(
//                                                       spacing: 8.0,
//                                                       children: current
//                                                           .item
//                                                           .tagList
//                                                           .map((tag) {
//                                                             return Chip(
//                                                               label: Text(tag),
//                                                               shape: RoundedRectangleBorder(
//                                                                 borderRadius:
//                                                                     BorderRadius.circular(
//                                                                       10.0,
//                                                                     ),
//                                                               ),
//                                                             );
//                                                           })
//                                                           .toList(),
//                                                     ),
//                                                   ],
//                                                 );
//                                               },
//                                             },
//                                           ),
//                                           const SizedBox(height: 8.0),
//                                           LayoutChanger(
//                                             layouts: {
//                                               ScreenSize
//                                                   .desktop
//                                                   .minWidth: (context) {
//                                                 return Text(current.item.url);
//                                               },
//                                             },
//                                             defaultLayout: Column(
//                                               crossAxisAlignment:
//                                                   CrossAxisAlignment.start,
//                                               children: [
//                                                 Text(current.item.url),
//                                                 Wrap(
//                                                   spacing: 8.0,
//                                                   children: current.item.tagList.map((
//                                                     tag,
//                                                   ) {
//                                                     return Chip(
//                                                       label: Text(tag),
//                                                       shape: RoundedRectangleBorder(
//                                                         borderRadius:
//                                                             BorderRadius.circular(
//                                                               10.0,
//                                                             ),
//                                                       ),
//                                                     );
//                                                   }).toList(),
//                                                 ),
//                                               ],
//                                             ),
//                                           ),
//                                         ],
//                                       ),
//                                     ),
//                                     actions: [
//                                       TextButton.icon(
//                                         icon: Icon(Icons.check_circle_outline),
//                                         label: Text(strings.yes),
//                                         onPressed: () =>
//                                             Navigator.pop(context, true),
//                                       ),
//                                       TextButton.icon(
//                                         icon: Icon(Icons.remove_circle_outline),
//                                         label: Text(strings.no),
//                                         onPressed: () =>
//                                             Navigator.pop(context, false),
//                                       ),
//                                     ],
//                                   );
//                                 },
//                               );

//                               if (result == true) {
//                                 pRepo.undoDeletion(current.item);
//                                 _loadItems(pRepo);
//                               }
//                             }
//                           },
//                         );
//                       },
//                     ),
//                   ),
//                   const SizedBox(height: 16.0),
//                   if (_isLoading) Center(child: CircularProgressIndicator()),
//                   const SizedBox(height: 16.0),
//                   ElevatedButton(
//                     onPressed: _selectedIds.isEmpty
//                         ? null
//                         : () async => await _exportData(
//                             strings,
//                             pRepo.all
//                                 .where((x) => _selectedIds.contains(x.id))
//                                 .toList(),
//                           ),
//                     child: Text(strings.exportPasswords),
//                   ),
//                   const SizedBox(height: 16.0),
//                 ],
//               ),
//       ),
//     );
//   }

//   Widget _buildImportToolbar(
//     AppLocalizations strings,
//     PasswordsRepository pRepo,
//   ) {
//     final totalCount = _exportedItems.length;
//     final selectedCount = _exportedItems
//         .where((x) => !x.item.isDeleted && _selectedIds.contains(x.item.id))
//         .length;
//     final selectedDeleted = _exportedItems
//         .where((x) => x.item.isDeleted && _selectedIds.contains(x.item.id))
//         .length;
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
//       child: LayoutChanger(
//         defaultLayout: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               children: [
//                 const SizedBox(width: 16.0),
//                 if (totalCount == 0) ...[
//                   Text(strings.noDataError),
//                 ] else if (selectedDeleted == 0) ...[
//                   Text('$totalCount/$selectedCount'),
//                 ] else ...[
//                   Text('$totalCount/$selectedCount+$selectedDeleted'),
//                 ],
//                 const SizedBox(width: 16.0),
//                 IconButton(
//                   icon: Icon(Icons.refresh),
//                   onPressed: () => _loadItems(pRepo),
//                   tooltip: strings.refresh,
//                 ),
//               ],
//             ),
//             Wrap(
//               spacing: 8.0,
//               runSpacing: 4.0,
//               children: [
//                 TextButton.icon(
//                   onPressed: _exportedItems.isEmpty
//                       ? null
//                       : () {
//                           setState(() {
//                             _selectedIds = _exportedItems
//                                 .where((x) => !x.item.isDeleted)
//                                 .map((e) => e.item.id)
//                                 .toSet();
//                           });
//                         },
//                   icon: const Icon(Icons.check_box),
//                   label: Text(strings.checkAll),
//                 ),
//                 TextButton.icon(
//                   onPressed: _exportedItems.isEmpty
//                       ? null
//                       : () {
//                           setState(() {
//                             _selectedIds.clear();
//                           });
//                         },
//                   icon: const Icon(Icons.check_box_outline_blank),
//                   label: Text(strings.uncheckAll),
//                 ),
//               ],
//             ),

//             const SizedBox(height: 8.0),

//             if (_hasDeletedItems)
//               _buildSelectDeletedButton(selectedDeleted, strings),
//           ],
//         ),
//         layouts: {
//           ScreenSize.tablet.minWidth +
//               (ScreenSize.tablet.minWidth / 2): (context) {
//             return Row(
//               children: [
//                 if (totalCount == 0) ...[
//                   Text(strings.noDataError),
//                 ] else if (selectedDeleted == 0) ...[
//                   Text('$totalCount/$selectedCount'),
//                 ] else ...[
//                   Text('$totalCount/$selectedCount+$selectedDeleted'),
//                 ],
//                 const SizedBox(width: 16.0),
//                 TextButton.icon(
//                   onPressed: _exportedItems.isEmpty
//                       ? null
//                       : () {
//                           setState(() {
//                             _selectedIds = _exportedItems
//                                 .where((x) => !x.item.isDeleted)
//                                 .map((e) => e.item.id)
//                                 .toSet();
//                           });
//                         },
//                   icon: const Icon(Icons.check_box),
//                   label: Text(strings.checkAll),
//                 ),
//                 TextButton.icon(
//                   onPressed: _exportedItems.isEmpty
//                       ? null
//                       : () {
//                           setState(() {
//                             _selectedIds.clear();
//                           });
//                         },
//                   icon: const Icon(Icons.check_box_outline_blank),
//                   label: Text(strings.uncheckAll),
//                 ),
//                 const Spacer(),
//                 if (_hasDeletedItems)
//                   _buildSelectDeletedButton(selectedDeleted, strings),
//                 IconButton(
//                   icon: Icon(Icons.refresh),
//                   onPressed: () => _loadItems(pRepo),
//                   tooltip: strings.refresh,
//                 ),
//               ],
//             );
//           },
//         },
//       ),
//     );
//   }

//   Widget _buildSelectDeletedButton(
//     int selectedDeleted,
//     AppLocalizations strings,
//   ) {
//     return TextButton.icon(
//       onPressed: !_hasDeletedItems
//           ? null
//           : () {
//               setState(() {
//                 final deletedIds = _exportedItems
//                     .where((e) => e.item.isDeleted)
//                     .map((e) => e.item.id);
//                 if (selectedDeleted == deletedIds.length) {
//                   for (final deletedId in deletedIds) {
//                     _selectedIds.remove(deletedId);
//                   }
//                 } else {
//                   _selectedIds.addAll(deletedIds);
//                 }
//               });
//             },
//       icon: const Icon(Icons.restore_from_trash, size: 18.0),
//       label: Text(strings.selectDeleted),
//     );
//   }

//   Future<void> _exportData(
//     AppLocalizations strings,
//     List<PasswordItem> passwords,
//   ) async {
//     setState(() {
//       _isLoading = true;
//     });

//     try {
//       final choice = await _showSelectExporterDialog(strings);
//       if (choice == null) {
//         return;
//       }

//       await CsvExporter.export(
//         passwords,
//         choice.provider,
//         choice.shareFile,
//         choice.removeTempFile,
//         choice.exportDirPath,
//         callback: () {
//           if (mounted) {
//             SnackBarProvider.showSuccess(context, strings.exportSuccess);
//           }
//         },
//         separator: choice.separator,
//       );
//     } catch (e) {
//       if (mounted) {
//         SnackBarProvider.showError(context, e);
//       }
//     } finally {
//       setState(() {
//         _isLoading = false;
//       });
//     }
//   }

//   Future<Directory?> _pickDir(AppLocalizations strings) async {
//     final result = await FilePickerPlatform.instance.getDirectoryPath(
//       dialogTitle: strings.selectDir,
//       windowsOptions: WindowsOptions(lockParentWindow: true),
//       androidOptions: AndroidOptions(),
//       linuxOptions: LinuxOptions(lockParentWindow: true),
//     );

//     if (result == null) {
//       return null;
//     }

//     final dir = Directory(result);
//     return dir.create(recursive: true);
//   }

//   Future<ExportChoice?> _showSelectExporterDialog(AppLocalizations strings) {
//     return showDialog<ExportChoice>(
//       context: context,
//       builder: (context) {
//         var provider = ExportProvider.values.first;
//         var removeTempFile = false;
//         var shareFile = false;
//         var exportPath = '';
//         var separator = CsvSeparator.values.first;
//         return StatefulBuilder(
//           builder: (context, setDialogState) {
//             return AlertDialog(
//               title: Text(strings.exportData),
//               content: SingleChildScrollView(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     LayoutChanger(
//                       useScreenWidth: true,
//                       defaultLayout: IterableSetting<ExportProvider>(
//                       title: 'Export provider',
//                       padding: const EdgeInsets.all(0.0),
//                       onInteract: (value) {
//                         setDialogState(() => provider = value!);
//                       },
//                       items: ExportProvider.values,
//                       initialValue: provider,
//                       identifier: ExportProvider.values.first.name,
//                       getItemAlias: (item) => item.name,
//                     ),
//                       layouts: {
//                         ScreenSize.desktop.minWidth: (context) {
//                           return SegmentedButton<ExportProvider>(
//                             segments: ExportProvider.values.map((entry) {
//                               return ButtonSegment<ExportProvider>(
//                                 value: entry,
//                                 label: Text(entry.name),
//                                 icon: const Icon(Icons.import_export),
//                               );
//                             }).toList(),
//                             selected: {provider},
//                             onSelectionChanged: (newSelection) {
//                               setDialogState(
//                                 () => provider = newSelection.first,
//                               );
//                             },
//                           );
//                         },
//                       },
//                     ),
//                     const SizedBox(height: 8.0),
//                     if (PlatformExtensions.isMobile) ...[
//                       SwitchListTile(
//                         title: Text(strings.shareFile),
//                         value: shareFile,
//                         onChanged: (value) =>
//                             setDialogState(() => shareFile = value),
//                       ),
//                       SwitchListTile(
//                         title: Text(strings.removeTempFile),
//                         value: removeTempFile,
//                         onChanged: (value) =>
//                             setDialogState(() => removeTempFile = value),
//                       ),
//                     ] else ...[
//                       Row(
//                         children: [
//                           TextButton(
//                             onPressed: () async {
//                               final dir = await _pickDir(strings);
//                               setDialogState(
//                                 () => exportPath = dir?.path ?? '',
//                               );
//                             },
//                             child: Text(strings.selectDir),
//                           ),
//                           const SizedBox(width: 8.0),
//                           Flexible(
//                             flex: 1,
//                             fit: FlexFit.loose,
//                             child: Padding(
//                               padding: const EdgeInsetsGeometry.symmetric(
//                                 horizontal: 16.0,
//                               ),
//                               child: Text(
//                                 exportPath,
//                                 overflow: TextOverflow.ellipsis,
//                                 maxLines: 1,
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ],
//                     const SizedBox(height: 8.0),
//                     LayoutChanger(
//                       useScreenWidth: true,
//                       defaultLayout: IterableSetting<CsvSeparator>(
//                       title: 'Separator',
//                       padding: const EdgeInsets.all(0.0),
//                       onInteract: (value) {
//                         setDialogState(() => separator = value!);
//                       },
//                       items: CsvSeparator.values,
//                       initialValue: separator,
//                       identifier: CsvSeparator.values.first.name,
//                       getItemAlias: (item) => item.name,
//                     ),
//                       layouts: {
//                         ScreenSize.desktop.minWidth: (context) {
//                           return SegmentedButton<CsvSeparator>(
//                             segments: CsvSeparator.values.map((entry) {
//                               return ButtonSegment<CsvSeparator>(
//                                 value: entry,
//                                 label: Text(entry.name),
//                                 icon: Text('"${entry.value}"'),
//                               );
//                             }).toList(),
//                             selected: {separator},
//                             onSelectionChanged: (newSelection) {
//                               setDialogState(
//                                 () => separator = newSelection.first,
//                               );
//                             },
//                           );
//                         },
//                       },
//                     ),
//                   ],
//                 ),
//               ),
//               actions: [
//                 TextButton(
//                   onPressed: () => Navigator.pop(
//                     context,
//                     ExportChoice(
//                       provider: provider,
//                       removeTempFile: removeTempFile,
//                       shareFile: shareFile,
//                       exportDirPath: exportPath,
//                       separator: separator.value,
//                     ),
//                   ),
//                   child: Text(strings.apply),
//                 ),
//                 TextButton(
//                   onPressed: () => Navigator.pop(context, null),
//                   child: Text(strings.close),
//                 ),
//               ],
//             );
//           },
//         );
//       },
//     );
//   }
// }
