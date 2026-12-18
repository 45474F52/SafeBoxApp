import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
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

class AppearanceSection extends ConsumerStatefulWidget {
  const AppearanceSection({super.key, required this.settings});

  final AppSettings settings;

  @override
  ConsumerState<AppearanceSection> createState() => _AppearanceSectionState();
}

class _AppearanceSectionState extends ConsumerState<AppearanceSection> {
  final TextEditingController _deviceAliasController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _deviceAliasController.text = widget.settings.deviceAlias;
  }

  @override
  void didUpdateWidget(covariant AppearanceSection oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.settings.deviceAlias != oldWidget.settings.deviceAlias &&
        _deviceAliasController.text != widget.settings.deviceAlias) {
      _deviceAliasController.text = widget.settings.deviceAlias;
    }
  }

  @override
  void dispose() {
    _deviceAliasController.dispose();
    super.dispose();
  }

  void _saveDeviceAlias(SettingsController controller, String value) {
    final alias = value.trim();

    if (_deviceAliasController.text != alias) {
      _deviceAliasController.text = alias;
    }

    if (alias == widget.settings.deviceAlias) {
      return;
    }

    FocusScope.of(context).unfocus();

    saveSetting(context, () => controller.setDeviceAlias(alias));
  }

  @override
  Widget build(BuildContext context) {
    final controller = ref.read(settingsControllerProvider.notifier);

    return SettingsSection(
      title: context.l10n.settingsAppearanceSection,
      children: [
        ListTile(
          leading: const Icon(Icons.badge_outlined),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 8),
            child: TextFormField(
              controller: _deviceAliasController,
              decoration: InputDecoration(
                labelText: context.l10n.settingsDeviceAlias,
                hintText: context.l10n.settingsDeviceAliasHint,
              ),
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (value) => _saveDeviceAlias(controller, value),
            ),
          ),
        ),
        ListTile(
          leading: const Icon(Icons.brightness_6_outlined),
          title: Text(context.l10n.settingsTheme),
          trailing: AppDropdown<AppThemeMode>(
            value: widget.settings.theme,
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
            value: _Language.fromTag(widget.settings.locale),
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
          selected: widget.settings.accentColor,
          onChanged: (value) =>
              saveSetting(context, () => controller.setAccentColor(value)),
        ),
      ],
    );
  }
}
