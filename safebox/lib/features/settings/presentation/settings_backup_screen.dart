import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/features/settings/presentation/widgets/settings_backup_tiles.dart';
import 'package:safebox/shared/layout/responsive_builder.dart';
import 'package:safebox/shared/widgets/app_card.dart';

class SettingsBackupScreen extends StatelessWidget {
  const SettingsBackupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.settingsConfigBackup)),
      body: CenteredFormLayout(
        maxWidth: 800,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: const [
            Padding(
              padding: EdgeInsets.all(16),
              child: AppCard(
                padding: EdgeInsets.zero,
                child: SettingsBackupTiles(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
