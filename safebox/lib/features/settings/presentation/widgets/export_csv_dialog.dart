import 'package:material_ui/material_ui.dart';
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

  String _label(AppLocalizations l10n, _Separator s) => switch (s) {
    _Separator.comma => l10n.exportSeparatorComma,
    _Separator.semicolon => l10n.exportSeparatorSemicolon,
    _Separator.pipe => l10n.exportSeparatorPipe,
    _Separator.tab => l10n.exportSeparatorTab,
    _Separator.custom => l10n.exportSeparatorCustom,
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
        // Было 420 — не хватало ширины для названий разделителей.
        constraints: const BoxConstraints(maxWidth: 560),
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
              // Растягиваем на всю ширину колонки: выбранное значение
              // и пункты меню больше не обрезаются по контенту.
              isExpanded: true,
              decoration: InputDecoration(labelText: l10n.exportTagSeparator),
              onChanged: (v) => setState(() => _separator = v ?? _separator),
              items: [
                for (final s in _Separator.values)
                  DropdownMenuItem<_Separator>(
                    value: s,
                    child: Text(
                      _label(l10n, s),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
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
