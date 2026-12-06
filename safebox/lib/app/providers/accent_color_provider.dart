import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/domain/entities/app_settings.dart';
import 'package:safebox/features/settings/application/settings_controller.dart';

final accentColorProvider = Provider<AppAccentColor>((ref) {
  return ref.watch(
        settingsControllerProvider.select((s) => s.value?.accentColor),
      ) ??
      AppAccentColor.purple;
});
