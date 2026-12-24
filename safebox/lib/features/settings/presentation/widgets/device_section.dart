import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/app/theme/device_icon.dart';
import 'package:safebox/domain/entities/app_settings.dart';
import 'package:safebox/domain/entities/device_icon.dart';
import 'package:safebox/features/settings/application/settings_controller.dart';
import 'package:safebox/features/settings/presentation/widgets/device_icon_dialog.dart';
import 'package:safebox/features/settings/presentation/widgets/settings_feedback.dart';
import 'package:safebox/features/settings/presentation/widgets/settings_section.dart';

class DeviceSection extends ConsumerStatefulWidget {
  const DeviceSection({super.key, required this.settings});

  final AppSettings settings;

  @override
  ConsumerState<DeviceSection> createState() => _DeviceSectionState();
}

class _DeviceSectionState extends ConsumerState<DeviceSection> {
  final TextEditingController _aliasController = TextEditingController();
  final FocusNode _aliasFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _aliasController.text = widget.settings.deviceAlias;
    _aliasFocus.addListener(_onAliasFocusChange);
  }

  @override
  void didUpdateWidget(covariant DeviceSection oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.settings.deviceAlias != oldWidget.settings.deviceAlias &&
        _aliasController.text != widget.settings.deviceAlias) {
      _aliasController.text = widget.settings.deviceAlias;
    }
  }

  @override
  void dispose() {
    _aliasFocus.removeListener(_onAliasFocusChange);
    _aliasFocus.dispose();
    _aliasController.dispose();
    super.dispose();
  }

  void _onAliasFocusChange() {
    if (!_aliasFocus.hasFocus) {
      _saveAlias(
        ref.read(settingsControllerProvider.notifier),
        _aliasController.text,
      );
    }
  }

  void _saveAlias(SettingsController controller, String value) {
    final alias = value.trim();
    if (_aliasController.text != alias) _aliasController.text = alias;
    if (alias == widget.settings.deviceAlias) return;
    saveSetting(context, () => controller.setDeviceAlias(alias));
  }

  Future<void> _pickIcon(SettingsController controller) async {
    final result = await showDialog<DeviceIcon>(
      context: context,
      builder: (_) => DeviceIconDialog(initial: widget.settings.deviceIcon),
    );
    if (!mounted || result == null || result == widget.settings.deviceIcon) {
      return;
    }
    saveSetting(context, () => controller.setDeviceIcon(result));
  }

  @override
  Widget build(BuildContext context) {
    final controller = ref.read(settingsControllerProvider.notifier);

    return SettingsSection(
      title: context.l10n.settingsDeviceSection,
      children: [
        ListTile(
          leading: const Icon(Icons.badge_outlined),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 8),
            child: TextFormField(
              controller: _aliasController,
              decoration: InputDecoration(
                labelText: context.l10n.settingsDeviceAlias,
                hintText: context.l10n.settingsDeviceAliasHint,
              ),
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (value) => _saveAlias(controller, value),
            ),
          ),
        ),
        ListTile(
          leading: Icon(widget.settings.deviceIcon.icon),
          title: Text(context.l10n.settingsDeviceIcon),
          subtitle: Text(widget.settings.deviceIcon.label(context.l10n)),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => _pickIcon(controller),
        ),
      ],
    );
  }
}
