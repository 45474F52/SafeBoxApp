// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:safebox/app/l10n/app_localizations.dart';
// import 'package:safebox/app/theme/app_colors.dart';
// import 'package:safebox/core/utils/undo_manager.dart';
// import 'package:safebox/presentation/common/widgets/app_list_tile.dart';
// import 'package:safebox/presentation/theme/design_tokens.dart';
// import 'package:safebox/shared/custom_controls/empty_list_info.dart';
// import 'package:safebox/app/l10n/app_localizations.dart';
// import 'package:safebox/domain/entities/bank_card.dart';
// import 'package:safebox/features/screen/edit_data/edit_bank_card_screen.dart';
// import 'package:safebox/presentation/features/bank_cards/bloc/bank_cards_bloc.dart';

// class BankCardsTab extends StatefulWidget {
//   const BankCardsTab({super.key});

//   @override
//   State<BankCardsTab> createState() => _BankCardsTabState();
// }

// class _BankCardsTabState extends State<BankCardsTab> {
//   final _undoManager = UndoManager<BankCard>();
//   String _searchQuery = '';

//   @override
//   void initState() {
//     super.initState();
//     context.read<BankCardsBloc>().add(const LoadBankCardsRequested());
//   }

//   List<BankCard> _filterItems(List<BankCard> items) {
//     if (_searchQuery.isEmpty) return items;
//     final query = _searchQuery.toLowerCase();
//     return items
//         .where(
//           (item) =>
//               item.title.toLowerCase().contains(query) ||
//               item.owner.toLowerCase().contains(query) ||
//               item.number.contains(query),
//         )
//         .toList();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final strings = AppLocalizations.of(context);
//     final bloc = context.read<BankCardsBloc>();

//     return BlocBuilder<BankCardsBloc, BankCardsState>(
//       builder: (context, state) {
//         if (state is BankCardsLoading) {
//           return const Scaffold(
//             body: Center(child: CircularProgressIndicator()),
//           );
//         }

//         if (state is BankCardsError) {
//           return Scaffold(
//             body: Center(child: Text('Ошибка: ${state.message}')),
//           );
//         }

//         final items = state is BankCardsLoaded ? state.cards : <BankCard>[];
//         final displayItems = _filterItems(items);

//         return Scaffold(
//           appBar: AppBar(
//             title: Text(
//               items.isNotEmpty ? '${items.length} ${strings.piecesPrefix}' : '',
//             ),
//             actions: [
//               IconButton(
//                 icon: const Icon(Icons.search),
//                 onPressed: () => _showSearchDialog(strings),
//               ),
//             ],
//           ),
//           floatingActionButton: FloatingActionButton(
//             onPressed: () => _navigateAndSave(bloc, null),
//             child: const Icon(Icons.add),
//           ),
//           body: displayItems.isEmpty
//               ? EmptyListInfo(
//                   title: strings.emptyList,
//                   description: strings.emptyListBankCardsTip,
//                   icon: Icons.credit_card_off,
//                 )
//               : ListView.separated(
//                   key: const PageStorageKey<String>('bank_cards_list'),
//                   addAutomaticKeepAlives: false,
//                   addRepaintBoundaries: true,
//                   itemCount: displayItems.length,
//                   separatorBuilder: (context, index) =>
//                       const Divider(height: 1),
//                   itemBuilder: (context, index) {
//                     final item = displayItems[index];
//                     return AppListTile(
//                       key: ValueKey<String>('card_${item.id}'),
//                       leading: const CircleAvatar(
//                         child: Icon(Icons.credit_card, size: AppIconSize.lg),
//                       ),
//                       title: Text(item.title, style: AppTextStyles.body),
//                       subtitle: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(item.number, style: AppTextStyles.caption),
//                           Text(
//                             item.owner,
//                             style: AppTextStyles.caption.copyWith(
//                               color: context.colors.textSecondary,
//                             ),
//                           ),
//                         ],
//                       ),
//                       trailing: PopupMenuButton<String>(
//                         onSelected: (value) {
//                           if (value == 'edit') _navigateAndSave(bloc, item);
//                           if (value == 'delete') _doRemove(bloc, item, strings);
//                         },
//                         itemBuilder: (context) => [
//                           PopupMenuItem(
//                             value: 'edit',
//                             child: Row(
//                               spacing: AppSpacing.lg,
//                               children: [
//                                 const Icon(Icons.edit, size: AppIconSize.md),
//                                 Text(strings.edit, style: AppTextStyles.body),
//                               ],
//                             ),
//                           ),
//                           PopupMenuItem(
//                             value: 'delete',
//                             child: Row(
//                               spacing: AppSpacing.lg,
//                               children: [
//                                 Icon(
//                                   Icons.delete,
//                                   color: context.colors.iconError,
//                                   size: AppIconSize.md,
//                                 ),
//                                 Text(
//                                   strings.remove,
//                                   style: AppTextStyles.body.copyWith(
//                                     color: context.colors.textError,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ],
//                       ),
//                       onTap: () => _navigateAndSave(bloc, item),
//                       onLongPress: () => _doRemove(bloc, item, strings),
//                     );
//                   },
//                 ),
//         );
//       },
//     );
//   }

//   Future<void> _doRemove(
//     BankCardsBloc bloc,
//     BankCard item,
//     AppLocalizations strings,
//   ) async {
//     final confirmed = await showDialog<bool>(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: Text(strings.removeQuestion),
//         content: Text(strings.removeBankCardQuestion(item.title)),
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
//         getItemInfo: (i) => i.title,
//         onDelete: () async {
//           bloc.add(DeleteBankCardRequested(item));
//         },
//         onRestore: (i) async {
//           bloc.add(RestoreBankCardRequested(i));
//         },
//       );
//     }
//   }

//   Future<void> _navigateAndSave(BankCardsBloc bloc, BankCard? item) async {
//     final created = await Navigator.push<BankCard>(
//       context,
//       MaterialPageRoute(builder: (context) => EditBankCardScreen(item: item)),
//     );

//     if (created != null && mounted) {
//       bloc.add(SaveBankCardRequested(created));
//     }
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
//             onChanged: (value) => setState(() => _searchQuery = value),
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
// }
