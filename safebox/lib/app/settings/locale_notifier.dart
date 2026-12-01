import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/app_locales.dart';
import 'package:safebox/app/settings/app_settings.dart';

final localeNotifierProvider = NotifierProvider<LocaleNotifier, Locale>(
  LocaleNotifier.new,
);

final class LocaleNotifier extends Notifier<Locale> {
  @override
  Locale build() => AppSettings.locale.cached;

  Future<void> setLocale(Locale locale) async {
    if (!AppLocales.all.contains(locale)) return;
    state = locale;
    await AppSettings.locale.set(locale);
  }
}
