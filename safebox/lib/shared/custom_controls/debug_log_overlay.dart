import 'package:flutter/material.dart';
import 'package:safebox/services/clipboard_service.dart';
import 'package:safebox/shared/custom_controls/empty_list_info.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/core/logging/log_entry.dart';
import 'package:safebox/core/logging/log_level.dart';

class DebugLogOverlay extends StatefulWidget {
  const DebugLogOverlay({super.key});

  @override
  State<DebugLogOverlay> createState() => _DebugLogOverlayState();
}

class _DebugLogOverlayState extends State<DebugLogOverlay> {
  final ScrollController _scrollController = ScrollController();
  LogLevel? _filter;

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  void _copy(List<LogEntry> filteredLogs) {
    final text = filteredLogs.map((e) => e.toString()).join('\n');
    ClipboardService.instance.copy(text).then((_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            spacing: 8,
            children: const [
              Icon(Icons.check_circle, color: Colors.white),
              Expanded(child: Text("Logs copied to clipboard", overflow: TextOverflow.ellipsis)),
            ],
          ),
          action: SnackBarAction(label: "OK", onPressed: () {}),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withAlpha(229),
      child: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildFilterBar(),
            const Divider(color: Colors.white24, height: 1),
            Expanded(
              child: ValueListenableBuilder<List<LogEntry>>(
                valueListenable: AppLogger.logs,
                builder: (context, allLogs, _) {
                  final filtered = _filter == null 
                      ? allLogs 
                      : allLogs.where((l) => l.level == _filter).toList();

                  WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());

                  if (filtered.isEmpty) {
                    return EmptyListInfo(
                      title: 'Empty list',
                      description: 'No logs found :c',
                      icon: Icons.code_off,
                    );
                  }

                  return SelectionArea(
                    child: ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.all(8),
                      itemCount: filtered.length,
                      itemBuilder: (context, i) {
                        final log = filtered[i];
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Text(
                            log.toString(),
                            style: TextStyle(color: log.level.color, fontSize: 11, fontFamily: 'monospace'),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 12),
          child: Text("APP LOGS", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ),
        const Spacer(),
        IconButton(
          icon: const Icon(Icons.copy, color: Colors.white, size: 20),
          onPressed: () => _copy(AppLogger.logs.value),
        ),
        IconButton(
          icon: const Icon(Icons.delete_sweep, color: Colors.white, size: 20),
          onPressed: () => AppLogger.clear(),
        ),
        IconButton(
          icon: const Icon(Icons.close, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
  }

  Widget _buildFilterBar() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        spacing: 8,
        children: [
          _filterChip("ALL", null),
          ...LogLevel.values.map((level) => _filterChip(level.label, level)),
        ],
      ),
    );
  }

  Widget _filterChip(String label, LogLevel? level) {
    final isSelected = _filter == level;
    return ChoiceChip(
      label: Text(label, style: TextStyle(fontSize: 10, color: isSelected ? Colors.white : Colors.grey)),
      selected: isSelected,
      onSelected: (_) => setState(() => _filter = level),
      selectedColor: Colors.blueGrey,
      backgroundColor: Colors.transparent,
    );
  }
}
