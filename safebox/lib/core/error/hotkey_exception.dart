/// ОС отказалась регистрировать сочетание (занято системой/другим приложением).
final class HotkeyRegistrationException implements Exception {
  const HotkeyRegistrationException(this.actionName);

  final String actionName;

  @override
  String toString() => 'HotkeyRegistrationException($actionName)';
}
