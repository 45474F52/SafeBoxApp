import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/domain/entities/app_settings.dart';
import 'package:safebox/domain/entities/nav_section.dart';
import 'package:safebox/features/settings/application/settings_controller.dart';
import 'package:safebox/features/settings/presentation/widgets/accent_color_tile.dart';
import 'package:safebox/features/settings/presentation/widgets/nav_sections_dialog.dart';
import 'package:safebox/features/settings/presentation/widgets/settings_feedback.dart';
import 'package:safebox/features/settings/presentation/widgets/settings_section.dart';
import 'package:safebox/shared/layout/breakpoints.dart';
import 'package:safebox/shared/widgets/app_dropdown.dart';

enum _Language {
  system(null),
  ru('ru'),
  en('en');

  const _Language(this.tag);
  final String? tag;

  static _Language fromTag(String? tag) => switch (tag) {
    'ru' => _Language.ru,
    'en' => _Language.en,
    _ => _Language.system,
  };

  String label(AppLocalizations s) => switch (this) {
    _Language.system => s.languageSystem,
    _Language.ru => s.languageRussian,
    _Language.en => s.languageEnglish,
  };
}

/// advanced = false: тема, язык, акцент. advanced = true: панель навигации.
class AppearanceSection extends ConsumerWidget {
  const AppearanceSection({
    super.key,
    required this.settings,
    this.advanced = false,
  });

  final AppSettings settings;
  final bool advanced;

  Future<void> _editNavSections(
    BuildContext context,
    SettingsController controller,
  ) async {
    final result = await showDialog<List<NavSection>>(
      context: context,
      builder: (_) => NavSectionsDialog(initial: settings.bottomNavSections),
    );
    if (!context.mounted || result == null) return;
    saveSetting(context, () => controller.setBottomNavSections(result));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(settingsControllerProvider.notifier);
    final children = advanced
        ? _advancedChildren(context, controller)
        : _basicChildren(context, controller);
    if (children.isEmpty) return const SizedBox.shrink();
    return SettingsSection(
      title: context.l10n.settingsAppearanceSection,
      children: children,
    );
  }

  List<Widget> _basicChildren(
    BuildContext context,
    SettingsController controller,
  ) {
    return [
      ListTile(
        leading: const Icon(Icons.brightness_6_outlined),
        title: Text(context.l10n.settingsTheme),
        trailing: AppDropdown<AppThemeMode>(
          value: settings.theme,
          options: [
            AppDropdownOption(
              value: AppThemeMode.system,
              label: context.l10n.themeSystem,
            ),
            AppDropdownOption(
              value: AppThemeMode.light,
              label: context.l10n.themeLight,
            ),
            AppDropdownOption(
              value: AppThemeMode.dark,
              label: context.l10n.themeDark,
            ),
          ],
          onChanged: (value) =>
              saveSetting(context, () => controller.setTheme(value)),
        ),
      ),
      ListTile(
        leading: const Icon(Icons.language_outlined),
        title: Text(context.l10n.settingsLanguage),
        trailing: AppDropdown<_Language>(
          value: _Language.fromTag(settings.locale),
          options: [
            for (final option in _Language.values)
              AppDropdownOption(
                value: option,
                label: option.label(context.l10n),
              ),
          ],
          onChanged: (value) =>
              saveSetting(context, () => controller.setLocale(value.tag)),
        ),
      ),
      AccentColorTile(
        selected: settings.accentColor,
        onChanged: (value) =>
            saveSetting(context, () => controller.setAccentColor(value)),
      ),
    ];
  }

  List<Widget> _advancedChildren(
    BuildContext context,
    SettingsController controller,
  ) {
    return [
      if (!Breakpoints.isRailExtended(MediaQuery.of(context).size.width))
        ListTile(
          leading: const Icon(Icons.navigation),
          title: Text(context.l10n.settingsNavPanel),
          subtitle: Text(context.l10n.settingsNavPanelHint),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => _editNavSections(context, controller),
        ),
    ];
  }
}
