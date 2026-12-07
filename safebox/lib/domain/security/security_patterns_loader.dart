final class SecurityPatterns {
  const SecurityPatterns({required this.exact, required this.substring});
  final Set<String> exact;
  final List<String> substring;

  static const empty = SecurityPatterns(exact: {}, substring: []);
}

abstract class SecurityPatternsLoader {
  Future<SecurityPatterns> load();
}
