import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/features/settings/presentation/widgets/settings_section.dart';

/// Пункт настроек: только desktop (Windows/Linux), на Android скрыт.
class HotkeysSection extends StatelessWidget {
  const HotkeysSection({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Platform.isWindows && !Platform.isLinux) {
      return const SizedBox.shrink();
    }
    return SettingsSection(
      title: context.l10n.settingsHotkeysSection,
      children: [
        ListTile(
          leading: const Icon(Icons.keyboard_outlined),
          title: Text(context.l10n.hotkeysTitle),
          subtitle: Text(context.l10n.hotkeysSubtitle),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push('/vault/settings/hotkeys'),
        ),
      ],
    );
  }
}
