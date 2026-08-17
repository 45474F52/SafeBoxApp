import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:safebox/shared/custom_controls/empty_list_info.dart';
import 'package:safebox/shared/custom_controls/layout_changer.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/app/l10n/strings.dart';
import 'package:safebox/domain/vault/entities/bank_card.dart';
import 'package:safebox/services/app_values.dart';
import 'package:safebox/services/drop_data_dialog.dart';
import 'package:safebox/core/utils/strings_masker.dart';
import 'package:safebox/core/utils/undo_notification.dart';
import 'package:safebox/features/screen/edit_data/edit_bank_card_screen.dart';
import 'package:safebox/services/session_manager.dart';
import 'package:safebox/data/vault/repositories/bank_card_repository.dart';

class BankCardsTab extends StatefulWidget {
  const BankCardsTab({super.key});

  @override
  State<StatefulWidget> createState() => _BankCardsTabState();
}

class _BankCardsTabState extends State<BankCardsTab> {
  final _undoManager = UndoNotification();

  @override
  void dispose() {
    _undoManager.dispose();
    super.dispose();
  }

  void _addItem(BankCardsRepository repository) async {
    final item = await Navigator.push<BankCard>(
      context,
      MaterialPageRoute(builder: (context) => const EditBankCardScreen()),
    );

    if (item != null) {
      await repository.add(item);
    }
  }

  void _editItem(BankCardsRepository repository, BankCard card) async {
    final updated = await Navigator.push<BankCard>(
      context,
      MaterialPageRoute(builder: (context) => EditBankCardScreen(item: card)),
    );

    if (updated != null) {
      await repository.update(updated);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);

    final session = context.watch<SessionManager>();
    final repository = session.bankCardsRepository;

    return ListenableBuilder(
      listenable: repository,
      builder: (context, _) {
        final items = repository.active;

        return Scaffold(
          resizeToAvoidBottomInset: false,
          appBar: AppBar(
            title: Text(
              items.isNotEmpty ? '${items.length} ${strings.piecesPrefix}' : '',
            ),
            actions: [
              items.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _confirmClearData(strings, repository),
                    )
                  : const SizedBox(),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () => _addItem(repository),
            child: const Icon(Icons.add),
          ),
          body: items.isEmpty
              ? EmptyListInfo(
                  title: strings.emptyList,
                  description: strings.emptyListBankCardsTip,
                  icon: Icons.credit_card_off,
                )
              : ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ListTile(
                          leading: SizedBox(
                            width: MediaQuery.widthOf(context) * 0.3,
                            child: Stack(
                              children: [
                                Positioned(
                                  left: 0.0,
                                  top: 0.0,
                                  bottom: 0.0,
                                  right: 32.0,
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      Flexible(
                                        fit: FlexFit.loose,
                                        child: Text(
                                          item.title,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(fontSize: 16),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                const Positioned(
                                  top: 5.0,
                                  right: 0.0,
                                  child: CircleAvatar(
                                    backgroundColor: Colors.transparent,
                                    child: Icon(Icons.credit_card),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          title: LayoutChanger(
                            defaultLayout: Text(
                              StringsMasker.hideWithMask(item.number),
                              overflow: TextOverflow.ellipsis,
                            ),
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
                                      children: [
                                        Text(
                                          StringsMasker.hideWithMask(
                                            item.number,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Wrap(
                                      spacing: 8.0,
                                      children: item.tagList
                                          .map(
                                            (tag) => Chip(
                                              label: Text(tag),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadiusGeometry.circular(
                                                      10.0,
                                                    ),
                                              ),
                                            ),
                                          )
                                          .toList(),
                                    ),
                                  ],
                                );
                              },
                            },
                          ),
                          subtitle: LayoutChanger(
                            defaultLayout: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${item.validityPeriod.month}/${item.validityPeriod.year}',
                                  overflow: TextOverflow.ellipsis,
                                ),
                                if (item.tagList.isNotEmpty)
                                  SizedBox(height: 8.0),
                                Wrap(
                                  spacing: 8.0,
                                  direction: Axis.vertical,
                                  crossAxisAlignment: WrapCrossAlignment.end,
                                  children: item.tagList
                                      .map(
                                        (tag) => Chip(
                                          label: Text(tag),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadiusGeometry.circular(
                                                  10.0,
                                                ),
                                          ),
                                        ),
                                      )
                                      .toList(),
                                ),
                              ],
                            ),
                            layouts: {
                              ScreenSize.desktop.minWidth: (context) {
                                return Text(
                                  '${item.validityPeriod.month}/${item.validityPeriod.year}',
                                );
                              },
                            },
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => _editItem(repository, item),
                          onLongPress: () async {
                            final confirmed = await showDialog<bool>(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: Text(strings.removeQuestion),
                                content: Text(
                                  Strings.of(
                                    context,
                                  ).removeBankCardQuestion(item.number),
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
                                    child: Text(
                                      strings.delete,
                                      style: TextStyle(color: Colors.red),
                                    ),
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
                                    item: '${item.title}: ${item.number}',
                                    beforeTimer: () async {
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

  void _confirmClearData(
    AppLocalizations strings,
    BankCardsRepository repository,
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
