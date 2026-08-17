import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/app/l10n/strings.dart';
import 'package:safebox/domain/vault/history/item_version.dart';
import 'package:safebox/domain/vault/contracts/storable_item.dart';

class VersionComparisonDialog<T extends StorableItem<T>>
    extends StatefulWidget {
  final ItemVersion version;
  final T? currentItem;
  final T? oldItem;
  final VoidCallback onRollback;
  final VoidCallback onDelete;

  const VersionComparisonDialog({
    super.key,
    required this.version,
    required this.currentItem,
    required this.oldItem,
    required this.onRollback,
    required this.onDelete,
  });

  @override
  State<StatefulWidget> createState() => _VersionComparisonDialogState<T>();
}

final class _VersionComparisonDialogState<T extends StorableItem<T>>
    extends State<VersionComparisonDialog<T>> {
  static const _sensitiveKeys = {
    'password',
    'secret',
    'pin',
    'cvv',
    'cardNumber',
    'cvc',
    'secretKey',
    'twoFactorSecret',
  };

  late ScrollController _leftScrollController;
  late ScrollController _rightScrollController;

  static String _maskValue(String key, String value) {
    if (value.isEmpty) return value;

    if (_sensitiveKeys.contains(key)) {
      return '•' * value.length.clamp(4, 12);
    }

    return value;
  }

  @override
  void initState() {
    super.initState();
    _leftScrollController = ScrollController();
    _rightScrollController = ScrollController();

    // Синхронизация прокрутки
    _leftScrollController.addListener(_syncScrollLeftToRight);
    _rightScrollController.addListener(_syncScrollRightToLeft);
  }

  void _syncScrollLeftToRight() {
    if (_rightScrollController.hasClients &&
        _rightScrollController.offset != _leftScrollController.offset) {
      _rightScrollController.jumpTo(_leftScrollController.offset);
    }
  }

  void _syncScrollRightToLeft() {
    if (_leftScrollController.hasClients &&
        _leftScrollController.offset != _rightScrollController.offset) {
      _leftScrollController.jumpTo(_rightScrollController.offset);
    }
  }

  @override
  void dispose() {
    _leftScrollController.removeListener(_syncScrollLeftToRight);
    _rightScrollController.removeListener(_syncScrollRightToLeft);
    _leftScrollController.dispose();
    _rightScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    final isDesktop = MediaQuery.of(context).size.width > 600;
    final isRollbackDisabled =
        widget.currentItem == null || widget.oldItem == null;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).primaryColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
          ),
          child: Row(
            children: [
              const Icon(Icons.compare, color: Colors.white),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.versionComparison,
                      style: Theme.of(
                        context,
                      ).textTheme.titleLarge?.copyWith(color: Colors.white),
                    ),
                    Text(
                      _formatDateTime(widget.version.timestamp),
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall?.copyWith(color: Colors.white70),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),

        Expanded(
          child: isDesktop
              ? _buildDesktopComparison(strings, context, isRollbackDisabled)
              : _buildMobileComparison(strings, context, isRollbackDisabled),
        ),

        _buildActionButtons(strings, context, isRollbackDisabled),
      ],
    );
  }

  Widget _buildDesktopComparison(
    AppLocalizations strings,
    BuildContext context,
    bool isRollbackDisabled,
  ) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              controller: _leftScrollController,
              child: _buildVersionColumn(
                strings,
                context,
                strings.beforeModifying,
                widget.oldItem,
                isOld: true,
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Icon(Icons.arrow_forward, color: Colors.grey[400]),
          ),

          Expanded(
            child: SingleChildScrollView(
              controller: _rightScrollController,
              child: _buildVersionColumn(
                strings,
                context,
                strings.currentVersion,
                widget.currentItem,
                isOld: false,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileComparison(
    AppLocalizations strings,
    BuildContext context,
    bool isRollbackDisabled,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildVersionCard(
            strings,
            context,
            strings.beforeModifying,
            widget.oldItem,
            isOld: true,
          ),
          const SizedBox(height: 24),
          const Icon(Icons.arrow_downward, size: 30),
          const SizedBox(height: 24),
          _buildVersionCard(
            strings,
            context,
            strings.currentVersion,
            widget.currentItem,
            isOld: false,
          ),
        ],
      ),
    );
  }

  Widget _buildVersionColumn(
    AppLocalizations strings,
    BuildContext context,
    String title,
    T? item, {
    required bool isOld,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isOld ? Colors.orange[50] : Colors.green[50],
            borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
            border: Border(bottom: BorderSide(color: Colors.grey[300]!)),
          ),
          child: Row(
            children: [
              Icon(
                isOld ? Icons.history : Icons.pin_drop,
                color: isOld ? Colors.orange : Colors.green,
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isOld ? Colors.orange : Colors.green,
                ),
              ),
            ],
          ),
        ),
        Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 200),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(8),
            ),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: item != null
              ? _buildItemDetails(
                  strings,
                  item,
                  oldItem: isOld ? null : widget.oldItem,
                )
              : Center(
                  child: Text(
                    isOld ? strings.didNotExistsBefore : strings.itemNotFound,
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildVersionCard(
    AppLocalizations strings,
    BuildContext context,
    String title,
    T? item, {
    required bool isOld,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isOld ? Colors.orange[50] : Colors.green[50],
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  isOld ? Icons.history : Icons.pin_drop,
                  color: isOld ? Colors.orange : Colors.green,
                ),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: isOld ? Colors.orange : Colors.green,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: item != null
                ? _buildItemDetails(
                    strings,
                    item,
                    oldItem: isOld ? null : widget.oldItem,
                  )
                : Center(
                    child: Text(
                      isOld ? strings.didNotExistsBefore : strings.itemNotFound,
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemDetails(AppLocalizations strings, T item, {T? oldItem}) {
    final fields = item.toJson();
    final oldFields = oldItem?.toJson();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: fields.entries.map((entry) {
        final key = entry.key;
        final value = entry.value.toString();
        final oldValue = oldFields?[key]?.toString();
        final isChanged = oldValue != null && oldValue != value;

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _formatFieldName(key),
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: isChanged ? Colors.yellow[50] : Colors.transparent,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(
                    color: isChanged ? Colors.orange[200]! : Colors.grey[300]!,
                  ),
                ),
                child: Text(
                  value.isEmpty ? '—' : _maskValue(key, value),
                  style: TextStyle(
                    fontSize: 13,
                    color: isChanged
                        ? Colors.orange[800]
                        : Colors.black.withAlpha(100),
                    fontWeight: isChanged ? FontWeight.w500 : FontWeight.normal,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (isChanged)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Row(
                    children: [
                      Icon(Icons.arrow_back, size: 12, color: Colors.grey[500]),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          strings.whatWasValueBefore(
                            oldValue.isEmpty
                                ? '{null}'
                                : _maskValue(key, oldValue),
                          ),
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.grey[500],
                            decoration: TextDecoration.lineThrough,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildActionButtons(
    AppLocalizations strings,
    BuildContext context,
    bool isRollbackDisabled,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: Colors.grey[300]!)),
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              icon: const Icon(Icons.delete_outline),
              label: Text(strings.deleteVersion),
              onPressed: widget.onDelete,
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                side: const BorderSide(color: Colors.red),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton.icon(
              icon: const Icon(Icons.restore),
              label: Text(strings.rollback),
              onPressed: isRollbackDisabled ? null : widget.onRollback,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatFieldName(String key) {
    // Преобразуем camelCase в читаемый текст
    final RegExp exp = RegExp(r'(?<=[a-z])[A-Z]');
    String result = key.replaceAllMapped(exp, (match) => ' ${match.group(0)}');
    return result[0].toUpperCase() + result.substring(1);
  }

  String _formatTime(DateTime date) {
    return DateFormat('HH:mm').format(date);
  }

  String _formatDateTime(DateTime date) {
    return '${DateFormat('dd.MM.yyyy').format(date)} ${_formatTime(date)}';
  }
}
