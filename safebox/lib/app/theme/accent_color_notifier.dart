import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/settings/app_settings.dart';
import 'package:safebox/app/theme/accent_color.dart';

final accentColorNotifierProvider =
    NotifierProvider<AccentColorNotifier, AppAccentColor>(
      AccentColorNotifier.new,
    );

final class AccentColorNotifier extends Notifier<AppAccentColor> {
  @override
  AppAccentColor build() {
    final savedId = AppSettings.accentColor.cached;
    return AppAccentColor.fromId(savedId);
  }

  Future<void> setAccentColor(AppAccentColor color) async {
    if (state == color) return;
    state = color;
    await AppSettings.accentColor.set(color.name);
  }
}
