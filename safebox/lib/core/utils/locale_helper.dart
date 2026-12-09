import 'package:material_ui/material_ui.dart';

extension LanguageName on Locale {
  String get languageName => switch (languageCode) {
    'ru' => 'Русский',
    'en' => 'English',
    _ => languageCode,
  };
}
