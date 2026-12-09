import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/domain/entities/app_settings.dart';
import 'package:safebox/features/settings/application/settings_controller.dart';
import 'package:safebox/features/settings/presentation/widgets/accent_color_tile.dart';
import 'package:safebox/features/settings/presentation/widgets/settings_feedback.dart';
import 'package:safebox/features/settings/presentation/widgets/settings_section.dart';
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

class AppearanceSection extends ConsumerWidget {
  const AppearanceSection({super.key, required this.settings});

  final AppSettings settings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final controller = ref.read(settingsControllerProvider.notifier);

    return SettingsSection(
      title: l10n.settingsAppearanceSection,
      children: [
        ListTile(
          leading: const Icon(Icons.brightness_6_outlined),
          title: Text(l10n.settingsTheme),
          trailing: AppDropdown<AppThemeMode>(
            value: settings.theme,
            options: [
              AppDropdownOption(
                value: AppThemeMode.system,
                label: l10n.themeSystem,
              ),
              AppDropdownOption(
                value: AppThemeMode.light,
                label: l10n.themeLight,
              ),
              AppDropdownOption(
                value: AppThemeMode.dark,
                label: l10n.themeDark,
              ),
            ],
            onChanged: (value) =>
                saveSetting(context, () => controller.setTheme(value)),
          ),
        ),
        ListTile(
          leading: const Icon(Icons.language_outlined),
          title: Text(l10n.settingsLanguage),
          trailing: AppDropdown<_Language>(
            value: _Language.fromTag(settings.locale),
            options: [
              for (final option in _Language.values)
                AppDropdownOption(value: option, label: option.label(l10n)),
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
      ],
    );
  }
}
