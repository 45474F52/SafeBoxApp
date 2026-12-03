import 'package:flutter/material.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/core/services/clipboard_service.dart';
import 'package:safebox/core/utils/clipboard_policy.dart';
import 'package:safebox/core/utils/sensitive.dart';
import 'package:safebox/shared/widgets/app_card.dart';

class NewMnemonicStep extends StatefulWidget {
  const NewMnemonicStep({
    super.key,
    required this.mnemonic,
    required this.onConfirm,
    required this.clipboard,
    this.isSubmitting = false,
  });

  final Sensitive<String> mnemonic;
  final VoidCallback onConfirm;
  final ClipboardService clipboard;
  final bool isSubmitting;

  @override
  State<NewMnemonicStep> createState() => _NewMnemonicStepState();
}

class _NewMnemonicStepState extends State<NewMnemonicStep> {
  bool _confirmed = false;
  bool _copied = false;

  Future<void> _copy() async {
    await widget.clipboard.copy(
      widget.mnemonic.value,
      autoClear: ClipboardPolicy.secretTtl,
    );
    setState(() => _copied = true);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final words = widget.mnemonic.value.split(' ');

    return AbsorbPointer(
      absorbing: widget.isSubmitting,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppCard(
              child: Row(
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l10n.recoveryNewMnemonicWarning,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            AppCard(
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var i = 0; i < words.length; i++)
                    Chip(
                      label: Text(
                        '${i + 1}. ${words[i]}',
                        style: const TextStyle(fontFamily: 'monospace'),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: widget.isSubmitting ? null : _copy,
              icon: Icon(_copied ? Icons.check : Icons.copy),
              label: Text(_copied ? l10n.copied : l10n.copy),
            ),
            const SizedBox(height: 24),
            CheckboxListTile(
              value: _confirmed,
              onChanged: widget.isSubmitting
                  ? null
                  : (v) => setState(() => _confirmed = v ?? false),
              title: Text(l10n.recoveryNewMnemonicConfirm),
              controlAffinity: ListTileControlAffinity.leading,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _confirmed && !widget.isSubmitting
                  ? widget.onConfirm
                  : null,
              child: widget.isSubmitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.commonContinue),
            ),
          ],
        ),
      ),
    );
  }
}
