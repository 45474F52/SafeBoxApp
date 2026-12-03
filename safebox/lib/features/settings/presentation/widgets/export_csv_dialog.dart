import 'package:flutter/material.dart';
import 'package:safebox/app/l10n/app_localizations.dart';

final class ExportCsvOptions {
  const ExportCsvOptions({required this.tagSeparator, required this.withBom});
  final String tagSeparator;
  final bool withBom;
}

enum _Separator { comma, semicolon, pipe, tab, custom }

class ExportCsvDialog extends StatefulWidget {
  const ExportCsvDialog({super.key});

  @override
  State<ExportCsvDialog> createState() => _ExportCsvDialogState();
}

class _ExportCsvDialogState extends State<ExportCsvDialog> {
  _Separator _separator = _Separator.semicolon;
  final _custom = TextEditingController();
  bool _withBom = true;

  @override
  void dispose() {
    _custom.dispose();
    super.dispose();
  }

  String get _value => switch (_separator) {
    _Separator.comma => ',',
    _Separator.semicolon => ';',
    _Separator.pipe => '|',
    _Separator.tab => '\t',
    _Separator.custom => _custom.text,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final value = _value;
    return AlertDialog(
      scrollable: true,
      title: Text(l10n.exportCsvTitle),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: scheme.error),
                const SizedBox(width: 12),
                Expanded(child: Text(l10n.exportCsvWarning)),
              ],
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<_Separator>(
              initialValue: _separator,
              decoration: InputDecoration(labelText: l10n.exportTagSeparator),
              onChanged: (v) => setState(() => _separator = v ?? _separator),
              items: [
                DropdownMenuItem(
                  value: _Separator.comma,
                  child: Text(l10n.exportSeparatorComma),
                ),
                DropdownMenuItem(
                  value: _Separator.semicolon,
                  child: Text(l10n.exportSeparatorSemicolon),
                ),
                DropdownMenuItem(
                  value: _Separator.pipe,
                  child: Text(l10n.exportSeparatorPipe),
                ),
                DropdownMenuItem(
                  value: _Separator.tab,
                  child: Text(l10n.exportSeparatorTab),
                ),
                DropdownMenuItem(
                  value: _Separator.custom,
                  child: Text(l10n.exportSeparatorCustom),
                ),
              ],
            ),
            if (_separator == _Separator.custom)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: TextField(
                  controller: _custom,
                  maxLength: 3,
                  decoration: InputDecoration(
                    labelText: l10n.exportSeparatorCustomLabel,
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.exportUtf8Bom),
              subtitle: Text(l10n.exportUtf8BomHint),
              value: _withBom,
              onChanged: (v) => setState(() => _withBom = v),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: value.isEmpty
              ? null
              : () => Navigator.of(
                  context,
                ).pop(ExportCsvOptions(tagSeparator: value, withBom: _withBom)),
          child: Text(l10n.exportConfirm),
        ),
      ],
    );
  }
}
