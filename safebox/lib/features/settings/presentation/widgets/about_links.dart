/// Ссылки секции «О приложении»
abstract final class AboutLinks {
  static const String repository = 'https://github.com/45474F52/SafeBoxApp';
  static const String email = 'dev.aes.274@gmail.com';
  static const String telegramHandle = 'Ab_0Bus';
  static const String website = repository;

  static String get emailUrl => 'mailto:$email';
  static String get telegramUrl => 'https://t.me/$telegramHandle';
}
