import 'package:flutter/material.dart';
import 'package:safebox/app/l10n/app_localizations.dart';

class SyncScreen extends StatelessWidget {
  const SyncScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: Center(
        child: Text(
          l10n.syncPlaceholder,
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
    );
  }
}
