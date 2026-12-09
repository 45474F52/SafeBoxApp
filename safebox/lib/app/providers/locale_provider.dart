import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/features/settings/application/settings_controller.dart';

/// null = системная локаль.
final appLocaleProvider = Provider<Locale?>((ref) {
  final tag = ref.watch(
    settingsControllerProvider.select((s) => s.value?.locale),
  );
  return tag == null ? null : Locale(tag);
});
