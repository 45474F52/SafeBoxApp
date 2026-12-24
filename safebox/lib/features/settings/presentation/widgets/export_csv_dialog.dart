import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/domain/entities/vault_entity_type.dart';
import 'package:safebox/features/settings/application/entity_labels.dart';

final class ExportCsvOptions {
  const ExportCsvOptions({
    required this.entityType,
    required this.fieldDelimiter,
    required this.withBom,
  });

  final VaultEntityType entityType;
  final String fieldDelimiter;
  final bool withBom;
}

enum _Separator { comma, semicolon, pipe, tab, custom }

class ExportCsvDialog extends StatefulWidget {
  const ExportCsvDialog({super.key});

  @override
  State<ExportCsvDialog> createState() => _ExportCsvDialogState();
}

class _ExportCsvDialogState extends State<ExportCsvDialog> {
  VaultEntityType _entityType = VaultEntityType.password;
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

  bool get _isValid {
    final v = _value;
    return v.isNotEmpty &&
        !v.contains('"') &&
        !v.contains('\r') &&
        !v.contains('\n');
  }

  String _label(_Separator s) => switch (s) {
    _Separator.comma => context.l10n.exportSeparatorComma,
    _Separator.semicolon => context.l10n.exportSeparatorSemicolon,
    _Separator.pipe => context.l10n.exportSeparatorPipe,
    _Separator.tab => context.l10n.exportSeparatorTab,
    _Separator.custom => context.l10n.exportSeparatorCustom,
  };

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final value = _value;
    return AlertDialog(
      scrollable: true,
      title: Text(context.l10n.exportCsvTitle),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DropdownButtonFormField<VaultEntityType>(
              initialValue: _entityType,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: context.l10n.exportEntityType,
              ),
              onChanged: (v) => setState(() => _entityType = v ?? _entityType),
              items: [
                for (final t in VaultEntityType.values)
                  DropdownMenuItem(
                    value: t,
                    child: Text(entityTypeLabel(context.l10n, t)),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: scheme.error),
                const SizedBox(width: 12),
                Expanded(child: Text(context.l10n.exportCsvWarning)),
              ],
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<_Separator>(
              initialValue: _separator,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: context.l10n.exportFieldSeparator,
              ),
              onChanged: (v) => setState(() => _separator = v ?? _separator),
              items: [
                for (final s in _Separator.values)
                  DropdownMenuItem<_Separator>(
                    value: s,
                    child: Text(
                      _label(s),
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
                    labelText: context.l10n.exportSeparatorCustomLabel,
                    errorText: value.isNotEmpty && !_isValid
                        ? context.l10n.exportSeparatorInvalid
                        : null,
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(context.l10n.exportUtf8Bom),
              subtitle: Text(context.l10n.exportUtf8BomHint),
              value: _withBom,
              onChanged: (v) => setState(() => _withBom = v),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.cancel),
        ),
        FilledButton(
          // Было value.isEmpty — невалидный разделитель ('"', \r, \n) проходил.
          onPressed: _isValid
              ? () => Navigator.of(context).pop(
                  ExportCsvOptions(
                    entityType: _entityType,
                    fieldDelimiter: value,
                    withBom: _withBom,
                  ),
                )
              : null,
          child: Text(context.l10n.exportConfirm),
        ),
      ],
    );
  }
}
