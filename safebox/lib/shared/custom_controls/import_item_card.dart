import 'package:flutter/material.dart';
import 'package:safebox/services/export_import/import_item.dart';
import 'package:safebox/services/export_import/import_status.dart';

final class ImportItemCard extends StatelessWidget {
  final ImportItem importItem;
  final VoidCallback? onRetry;
  final VoidCallback? onDelete;

  const ImportItemCard({
    super.key,
    required this.importItem,
    this.onRetry,
    this.onDelete,
  });

  
  @override
  Widget build(BuildContext context) {
    final item = importItem.item;

    Color accentColor;
    IconData statusIcon;

    switch (importItem.status) {
      case ImportStatus.success:
        accentColor = Colors.green;
        statusIcon = Icons.remove_circle_outline;
        break;
      case ImportStatus.error:
        accentColor = Colors.orange;
        statusIcon = Icons.refresh;
        break;
      case ImportStatus.waiting:
        accentColor = Colors.blue;
        statusIcon = Icons.close;
        break;
    }

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6.0),
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(color: accentColor.withAlpha(76)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(12),
            blurRadius: 4.0,
            offset: const Offset(0.0, 2.0),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10.0),
            decoration: BoxDecoration(
              color: accentColor.withAlpha(25),
              borderRadius: BorderRadius.circular(8.0),
            ),
            child: Icon(Icons.description, color: accentColor),
          ),
          const SizedBox(width: 16.0),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.url,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15.0),
                ),
                Text(
                  item.login,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Colors.grey[600], fontSize: 13.0),
                ),
                const SizedBox(height: 8.0),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4.0),
                  child: LinearProgressIndicator(
                    value: importItem.status == ImportStatus.success ? 1.0 : 0.0,
                    backgroundColor: Colors.grey[200],
                    color: accentColor,
                    minHeight: 6.0,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12.0),
          Column(
            children: [
              IconButton(
                icon: Icon(statusIcon, color: accentColor, size: 20.0),
                onPressed: importItem.status == ImportStatus.error ? onRetry : onDelete,
              ),
              if (importItem.status == ImportStatus.error)
              const Text("ERROR", style: TextStyle(color: Colors.red, fontSize: 10.0)),
              if (importItem.status == ImportStatus.success)
              const Text("100%", style: TextStyle(color: Colors.green, fontSize: 10.0)),
            ],
          ),
        ],
      ),
    );
  }
}