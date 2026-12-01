class VaultException implements Exception {
  final String message;

  const VaultException(this.message);

  @override
  String toString() => '$runtimeType: $message';
}
