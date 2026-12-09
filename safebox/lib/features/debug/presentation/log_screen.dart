import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/core/logging/log_entry.dart';
import 'package:safebox/core/logging/log_level.dart';

/// Debug-only экран (kDebugMode-роут). Новое сверху, без авто-скролла.
class LogsScreen extends StatefulWidget {
  const LogsScreen({super.key});

  @override
  State<LogsScreen> createState() => _LogsScreenState();
}

class _LogsScreenState extends State<LogsScreen> {
  final Set<LogLevel> _levels = LogLevel.values.toSet();
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.debugLogsTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: l10n.debugLogsClear,
            onPressed: AppLogger.clear,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                isDense: true,
              ),
              onChanged: (v) => setState(() => _query = v.toLowerCase()),
            ),
          ),
          Wrap(
            spacing: 8,
            children: LogLevel.values
                .map(
                  (level) => FilterChip(
                    label: Text(level.name),
                    selected: _levels.contains(level),
                    onSelected: (on) => setState(
                      () => on ? _levels.add(level) : _levels.remove(level),
                    ),
                  ),
                )
                .toList(),
          ),
          Expanded(
            child: ValueListenableBuilder<List<LogEntry>>(
              valueListenable: AppLogger.logs,
              builder: (context, logs, _) {
                final filtered = logs.reversed
                    .where((e) => _levels.contains(e.level))
                    .where(
                      (e) =>
                          _query.isEmpty ||
                          e.message.toLowerCase().contains(_query),
                    )
                    .toList();
                if (filtered.isEmpty) {
                  return Center(child: Text(l10n.debugLogsEmpty));
                }
                return ListView.builder(
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final entry = filtered[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 2,
                      ),
                      child: SelectableText(
                        entry.toString(),
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 12,
                          color: entry.level.color,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
