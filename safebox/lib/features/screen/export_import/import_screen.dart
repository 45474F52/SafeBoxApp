// import 'package:safebox/core/di/injection.dart';
// import 'package:safebox/domain/repositories/passwords_repository.dart';
// import 'dart:io';

// import 'package:file_picker/file_picker.dart';
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:safebox/shared/custom_controls/disabled_widget.dart';
// import 'package:safebox/shared/custom_controls/drag_drop_zone.dart';
// import 'package:safebox/shared/custom_controls/import_item_card.dart';
// import 'package:safebox/shared/custom_controls/layout_changer.dart';
// import 'package:safebox/shared/custom_controls/settings/iterable_setting.dart';
// import 'package:safebox/app/l10n/app_localizations.dart';
// import 'package:safebox/app/l10n/app_localizations.dart';
// import 'package:safebox/models/exceptions/similar_conflicts_exception.dart';
// import 'package:safebox/domain/entities/password_item.dart';
// import 'package:safebox/services/app_values.dart';
// import 'package:safebox/services/export_import/csv_importer.dart';
// import 'package:safebox/services/export_import/export_provider.dart';
// import 'package:safebox/services/export_import/import_choice.dart';
// import 'package:safebox/services/export_import/import_conflict_resolution.dart';
// import 'package:safebox/services/export_import/import_item.dart';
// import 'package:safebox/services/export_import/import_result.dart';
// import 'package:safebox/services/export_import/import_status.dart';
// import 'package:safebox/core/utils/platform_extensions.dart';
// import 'package:safebox/core/utils/snackbar_provider.dart';
// import 'package:safebox/services/session_manager.dart';

// final class ImportScreen extends StatefulWidget {
//   const ImportScreen({super.key});

//   @override
//   State<StatefulWidget> createState() => _ImportScreenState();
// }

// final class _ImportScreenState extends State<ImportScreen> {
//   bool _isLoading = false;
//   String? _selectedFile;
//   List<ImportItem> _importedItems = [];
//   ImportResult? _importResult;

//   @override
//   Widget build(BuildContext context) {
//     final strings = AppLocalizations.of(context);

//     context.watch<SessionManager>();
//     final pRepo = getIt<PasswordsRepository>();

//     return Scaffold(
//       appBar: AppBar(title: Text(strings.importData)),
//       body: Padding(
//         padding: const EdgeInsetsGeometry.symmetric(
//           vertical: 8.0,
//           horizontal: 16.0,
//         ),
//         child: Column(
//           children: [
//             if (!PlatformExtensions.isMobile) ...[
//               DragDropZone(
//                 onFileValidated: (path) {
//                   setState(() {
//                     _selectedFile = path;
//                   });
//                   _setImportedItems();
//                 },
//               ),
//             ] else ...[
//               TextButton.icon(
//                 label: Text(strings.selectFileForImport),
//                 icon: Icon(Icons.file_upload),
//                 onPressed: _pickFile,
//               ),
//             ],
//             const SizedBox(height: 16.0),
//             if (_selectedFile?.isNotEmpty ?? false)
//               Text(strings.selectedFileMessage(_selectedFile!)),
//             const SizedBox(height: 16.0),
//             Expanded(
//               child: ListView.builder(
//                 itemCount: _importedItems.length,
//                 itemBuilder: (context, index) {
//                   return ImportItemCard(
//                     importItem: _importedItems[index],
//                     onDelete: () =>
//                         setState(() => _importedItems.removeAt(index)),
//                   );
//                 },
//               ),
//             ),
//             const SizedBox(height: 16.0),
//             ElevatedButton(
//               onPressed: _selectedFile?.isEmpty ?? true
//                   ? null
//                   : () async => await _importData(strings, pRepo),
//               child: Row(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Text(strings.importPasswords),
//                   const SizedBox(width: 8.0),
//                   if (!_isLoading) ...[
//                     const Icon(Icons.download),
//                   ] else ...[
//                     Transform.scale(
//                       scale: 0.5,
//                       child: const CircularProgressIndicator(strokeWidth: 3.0),
//                     ),
//                   ],
//                 ],
//               ),
//             ),
//             const SizedBox(height: 16.0),
//           ],
//         ),
//       ),
//     );
//   }

//   Future<void> _pickFile() async {
//     final file = await FilePickerPlatform.instance.pickFile(
//       type: FileType.custom,
//       allowedExtensions: ['csv'],
//       windowsOptions: WindowsOptions(lockParentWindow: true),
//       androidOptions: AndroidOptions(),
//       linuxOptions: LinuxOptions(lockParentWindow: true),
//     );

//     if (file != null && file.path != null) {
//       setState(() {
//         _selectedFile = file.path;
//       });

//       await _setImportedItems();
//     }
//   }

//   Future<void> _setImportedItems() async {
//     if (_selectedFile == null || _selectedFile!.isEmpty) {
//       return;
//     }

//     final imported = await CsvImporter.parseFile(File(_selectedFile!));
//     if (imported.items.isEmpty) {
//       return;
//     }

//     if (mounted) {
//       setState(() {
//         _importResult = imported;
//         _importedItems = imported.items
//             .map((x) => ImportItem(item: x, status: ImportStatus.success))
//             .toList();
//       });
//     }
//   }

//   Future<void> _importData(
//     AppLocalizations strings,
//     PasswordsRepository pRepo,
//   ) async {
//     setState(() {
//       _isLoading = true;
//     });

//     try {
//       final file = File(_selectedFile!);
//       final imported = _importResult == null
//           ? await CsvImporter.parseFile(file, strings)
//           : ImportResult(
//               _importedItems.map((x) => x.item).toList(),
//               _importResult!.message,
//             );
//       if (!mounted) {
//         return;
//       }

//       if (imported.items.isEmpty) {
//         SnackBarProvider.showWarning(context, imported.message);
//         setState(() {
//           _selectedFile = null;
//         });
//         return;
//       }

//       final choice = await _showSelectImporterDialog(strings, imported.items);
//       if (choice == null) {
//         return;
//       }

//       if (choice.removeFile) {
//         await file.delete();
//       }

//       if (choice.importedItems.isEmpty) {
//         return;
//       }

//       final current = pRepo.active;
//       if (current.isEmpty) {
//         await pRepo.replaceAll(choice.importedItems);

//         if (mounted) {
//           SnackBarProvider.showSuccess(context, imported.message);
//         }

//         return;
//       }

//       final conflicts = _getImportConflicts(current, choice.importedItems);
//       if (conflicts.isEmpty) {
//         await pRepo.replaceAll(_merge(current, choice.importedItems));

//         if (mounted) {
//           SnackBarProvider.showSuccess(context, imported.message);
//         }

//         return;
//       }

//       final resolutions = await _getConflictsResolution(strings, conflicts);
//       if (resolutions == null) {
//         return;
//       }

//       // 1. Получаем список элементов, которые НЕ вызвали конфликтов
//       // (то есть те, которых нет в списке конфликтов)
//       final conflictedIds = conflicts.map((c) => _createKey(c.$1)).toSet();
//       final safeCurrent = current
//           .where((element) => !conflictedIds.contains(_createKey(element)))
//           .toList();

//       // 2. Получаем список новых элементов, которые НЕ конфликтуют со старыми
//       final conflictedImportedIds = conflicts
//           .map((c) => _createKey(c.$2))
//           .toSet();
//       final safeImported = choice.importedItems
//           .where(
//             (element) => !conflictedImportedIds.contains(_createKey(element)),
//           )
//           .toList();

//       // 3. Получаем результаты разрешения конфликтов
//       final resolvedItems = resolutions.entries
//           .map((entry) {
//             final (current, imported) = conflicts[entry.key];
//             return switch (entry.value) {
//               ImportConflictResolution.keepOld => current,
//               ImportConflictResolution.acceptNew => imported,
//               ImportConflictResolution.refuseBoth => null,
//             };
//           })
//           .whereType<PasswordItem>()
//           .toList();

//       final mergedItems = [...safeCurrent, ...safeImported, ...resolvedItems];

//       // 4. Удалить возможные дупликаты
//       final Map<String, PasswordItem> uniqueMap = {};
//       for (final item in mergedItems) {
//         uniqueMap[_createKey(item)] = item;
//       }
//       final finalResult = uniqueMap.values.toList();
//       await pRepo.replaceAll(finalResult);

//       if (mounted) {
//         SnackBarProvider.showSuccess(context, imported.message);
//       }
//     } on SimilarConflictsException {
//       if (mounted) {
//         SnackBarProvider.showError(context, strings.conflictsSimilarError);
//       }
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

//   Future<ImportChoice?> _showSelectImporterDialog(
//     AppLocalizations strings,
//     List<PasswordItem> imported,
//   ) {
//     var provider = ExportProvider.values.first;
//     var removeFile = false;
//     final Set<PasswordItem> selected = imported.toSet();

//     return showDialog<ImportChoice>(
//       context: context,
//       builder: (context) {
//         return StatefulBuilder(
//           builder: (context, setDialogState) => AlertDialog(
//             title: Text(strings.importData),
//             content: SingleChildScrollView(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   LayoutChanger(
//                     useScreenWidth: true,
//                     defaultLayout: IterableSetting<ExportProvider>(
//                       title: 'Export provider',
//                       padding: const EdgeInsets.only(top: 8.0),
//                       onInteract: (value) {
//                         setDialogState(() => provider = value!);
//                       },
//                       items: ExportProvider.values,
//                       initialValue: provider,
//                       identifier: ExportProvider.values.first.name,
//                       getItemAlias: (item) => item.name,
//                     ),
//                     layouts: {
//                       ScreenSize.desktop.minWidth: (context) {
//                         return SegmentedButton<ExportProvider>(
//                           segments: ExportProvider.values.map((entry) {
//                             return ButtonSegment<ExportProvider>(
//                               value: entry,
//                               label: Text(entry.name),
//                               icon: const Icon(Icons.import_export),
//                             );
//                           }).toList(),
//                           selected: {provider},
//                           onSelectionChanged: (newSelection) {
//                             setDialogState(() => provider = newSelection.first);
//                           },
//                         );
//                       },
//                     },
//                   ),
//                   const SizedBox(height: 8.0),
//                   SwitchListTile(
//                     title: Text(strings.removeAfterImport),
//                     value: removeFile,
//                     onChanged: (value) =>
//                         setDialogState(() => removeFile = value),
//                   ),
//                   const SizedBox(height: 8.0),
//                   Wrap(
//                     alignment: WrapAlignment.spaceBetween,
//                     crossAxisAlignment: WrapCrossAlignment.center,
//                     spacing: 8.0,
//                     children: [
//                       TextButton.icon(
//                         onPressed: () {
//                           setDialogState(() {
//                             selected.addAll(imported);
//                           });
//                         },
//                         icon: const Icon(Icons.check_box),
//                         label: Text(strings.checkAll),
//                       ),
//                       TextButton.icon(
//                         onPressed: () {
//                           setDialogState(() {
//                             selected.clear();
//                           });
//                         },
//                         icon: const Icon(Icons.check_box_outline_blank),
//                         label: Text(strings.uncheckAll),
//                       ),
//                       const Spacer(),
//                       Text(
//                         strings.selectedCount(selected.length),
//                         style: Theme.of(context).textTheme.bodySmall,
//                       ),
//                     ],
//                   ),
//                   const Divider(),
//                   const SizedBox(height: 8.0),
//                   Container(
//                     color: Colors.transparent,
//                     width: MediaQuery.of(context).size.width,
//                     height: MediaQuery.of(context).size.height * 0.3,
//                     child: ListView.builder(
//                       itemCount: imported.length,
//                       itemBuilder: (context, index) {
//                         final item = imported[index];
//                         return ListTile(
//                           title: Text(
//                             item.url,
//                             overflow: TextOverflow.ellipsis,
//                           ),
//                           subtitle: Text(
//                             item.login,
//                             overflow: TextOverflow.ellipsis,
//                           ),
//                           onTap: () {
//                             if (selected.contains(item)) {
//                               selected.remove(item);
//                             } else {
//                               selected.add(item);
//                             }
//                             setDialogState(() {});
//                           },
//                           trailing: Checkbox(
//                             value: selected.contains(item),
//                             onChanged: (isSelected) {
//                               setDialogState(() {
//                                 if (isSelected == true) {
//                                   selected.add(item);
//                                 } else {
//                                   selected.remove(item);
//                                 }
//                               });
//                             },
//                           ),
//                         );
//                       },
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             actions: [
//               TextButton(
//                 onPressed: selected.isEmpty
//                     ? null
//                     : () => Navigator.pop(
//                         context,
//                         ImportChoice(
//                           provider: provider,
//                           removeFile: removeFile,
//                           importedItems: selected.toList(),
//                         ),
//                       ),
//                 child: Text(strings.apply),
//               ),
//               TextButton(
//                 onPressed: () => Navigator.pop(context, null),
//                 child: Text(strings.close),
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }

//   List<(PasswordItem current, PasswordItem imported)> _getImportConflicts(
//     List<PasswordItem> current,
//     List<PasswordItem> importedItems,
//   ) {
//     final List<(PasswordItem current, PasswordItem imported)> conflicted = [];

//     for (final item in current) {
//       final similar = _findSimilar(item, importedItems);

//       if (similar.isEmpty) continue;
//       if (similar.length > 1) throw SimilarConflictsException.custom('');

//       conflicted.add((item, similar.single));
//     }

//     return conflicted;
//   }

//   Future<Map<int, ImportConflictResolution>?> _getConflictsResolution(
//     AppLocalizations strings,
//     List<(PasswordItem, PasswordItem)> conflicts,
//   ) {
//     final Map<int, ImportConflictResolution> resolutions = {};
//     return showDialog<Map<int, ImportConflictResolution>>(
//       context: context,
//       barrierDismissible: false,
//       builder: (context) {
//         return StatefulBuilder(
//           builder: (context, setDialogState) => AlertDialog(
//             title: Text(strings.conflictsResolutionTitle),
//             content: SingleChildScrollView(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: conflicts.asMap().entries.map((conflicted) {
//                   final index = conflicted.key;
//                   final current = conflicted.value.$1;
//                   final imported = conflicted.value.$2;

//                   final currentResolution =
//                       resolutions[index] ?? ImportConflictResolution.acceptNew;

//                   return Container(
//                     decoration: BoxDecoration(
//                       border: Border.all(color: Colors.orange[800]!),
//                       borderRadius: BorderRadius.circular(4.0),
//                     ),
//                     padding: EdgeInsets.all(2.0),
//                     margin: EdgeInsets.symmetric(
//                       vertical: 5.0,
//                       horizontal: 8.0,
//                     ),
//                     child: LayoutChanger(
//                       useScreenWidth: true,
//                       layouts: {
//                         ScreenSize.desktop.minWidth: (context) {
//                           return IntrinsicHeight(
//                             child: Row(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Expanded(
//                                   child: DisabledWidget(
//                                     useBottomPadding: false,
//                                     justDisable: true,
//                                     isActive:
//                                         currentResolution ==
//                                         ImportConflictResolution.keepOld,
//                                     child: Column(
//                                       children: [
//                                         Text(
//                                           strings.conflictsResolutionCurrent,
//                                         ),
//                                         ListTile(
//                                           leading: const Icon(
//                                             Icons.storage,
//                                             color: Colors.green,
//                                           ),
//                                           title: Text(
//                                             current.url,
//                                             overflow: TextOverflow.ellipsis,
//                                           ),
//                                           subtitle: Text(
//                                             current.login,
//                                             overflow: TextOverflow.ellipsis,
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                                 ),
//                                 const VerticalDivider(),
//                                 Expanded(
//                                   child: DisabledWidget(
//                                     useBottomPadding: false,
//                                     justDisable: true,
//                                     isActive:
//                                         currentResolution ==
//                                         ImportConflictResolution.acceptNew,
//                                     child: Column(
//                                       children: [
//                                         Text(
//                                           strings.conflictsResolutionImported,
//                                         ),
//                                         ListTile(
//                                           leading: const Icon(
//                                             Icons.import_export,
//                                             color: Colors.red,
//                                           ),
//                                           title: Text(
//                                             imported.url,
//                                             overflow: TextOverflow.ellipsis,
//                                           ),
//                                           subtitle: Text(
//                                             imported.login,
//                                             overflow: TextOverflow.ellipsis,
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                                 ),
//                                 const VerticalDivider(),
//                                 Center(
//                                   child: Column(
//                                     crossAxisAlignment:
//                                         CrossAxisAlignment.center,
//                                     children: ImportConflictResolution.values
//                                         .map((element) {
//                                           return TextButton(
//                                             style: TextButton.styleFrom(
//                                               backgroundColor:
//                                                   currentResolution == element
//                                                   ? Colors.orange.withAlpha(180)
//                                                   : null,
//                                             ),
//                                             child: Text(
//                                               ImportConflictResolution.translate(
//                                                 element,
//                                                 strings,
//                                               ),
//                                             ),
//                                             onPressed: () {
//                                               setDialogState(() {
//                                                 resolutions[index] = element;
//                                               });
//                                             },
//                                           );
//                                         })
//                                         .toList(),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           );
//                         },
//                       },
//                       defaultLayout: Column(
//                         children: [
//                           DisabledWidget(
//                             justDisable: true,
//                             useBottomPadding: false,
//                             isActive:
//                                 currentResolution ==
//                                 ImportConflictResolution.keepOld,
//                             child: ListTile(
//                               leading: const Icon(
//                                 Icons.storage,
//                                 color: Colors.green,
//                               ),
//                               title: Text(
//                                 current.url,
//                                 overflow: TextOverflow.ellipsis,
//                               ),
//                               subtitle: Text(
//                                 current.login,
//                                 overflow: TextOverflow.ellipsis,
//                               ),
//                             ),
//                           ),
//                           DisabledWidget(
//                             justDisable: true,
//                             useBottomPadding: false,
//                             isActive:
//                                 currentResolution ==
//                                 ImportConflictResolution.acceptNew,
//                             child: ListTile(
//                               leading: const Icon(
//                                 Icons.import_export,
//                                 color: Colors.red,
//                               ),
//                               title: Text(
//                                 imported.url,
//                                 overflow: TextOverflow.ellipsis,
//                               ),
//                               subtitle: Text(
//                                 imported.login,
//                                 overflow: TextOverflow.ellipsis,
//                               ),
//                             ),
//                           ),
//                           IterableSetting<ImportConflictResolution>(
//                             title: '',
//                             padding: const EdgeInsets.all(0.0),
//                             onInteract: (value) {
//                               setDialogState(() {
//                                 resolutions[index] = value!;
//                               });
//                             },
//                             items: ImportConflictResolution.values,
//                             identifier: ImportConflictResolution.values.first.name,
//                             initialValue: currentResolution,
//                             getItemAlias: (item) => item.name,
//                           ),
//                         ],
//                       ),
//                     ),
//                   );
//                 }).toList(),
//               ),
//             ),
//             actions: [
//               TextButton(
//                 onPressed: () => Navigator.pop(context, resolutions),
//                 child: Text(strings.apply),
//               ),
//               TextButton(
//                 onPressed: () => Navigator.pop(context, null),
//                 child: Text(strings.close),
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }

//   List<PasswordItem> _findSimilar(PasswordItem item, List<PasswordItem> list) {
//     return list.where((imported) {
//       return imported.login == item.login &&
//           imported.password == item.password &&
//           imported.url == item.url;
//     }).toList();
//   }

//   List<PasswordItem> _merge(
//     List<PasswordItem> original,
//     List<PasswordItem> imported,
//   ) {
//     final map = {for (var item in original) _createKey(item): item};

//     for (var item in imported) {
//       final key = _createKey(item);
//       if (!map.containsKey(key)) {
//         map[key] = item;
//       }
//     }

//     return map.values.toList();
//   }

//   String _createKey(PasswordItem item) =>
//       '${item.login.trim().toLowerCase()}|${item.url.trim().toLowerCase()}|${item.password}';
// }
