import 'package:flutter/services.dart';
import 'package:safebox/domain/security/security_patterns_loader.dart';

final class AssetSecurityPatternsLoader implements SecurityPatternsLoader {
  AssetSecurityPatternsLoader({
    this.assetPath = 'assets/files/common_patterns.txt',
    this.minSubstringLen = 4,
    this.maxSubstringLen = 8,
  });

  final String assetPath;
  final int minSubstringLen;
  final int maxSubstringLen;

  SecurityPatterns? _cache;

  @override
  Future<SecurityPatterns> load() async {
    final cached = _cache;
    if (cached != null) return cached;

    try {
      final raw = await rootBundle.loadString(assetPath);
      final exact = <String>{};
      final substring = <String>[];

      for (final rawLine in raw.split('\n')) {
        final line = rawLine.trim().toLowerCase();
        if (line.isEmpty) continue;
        exact.add(line);
        if (line.length >= minSubstringLen && line.length <= maxSubstringLen) {
          substring.add(line);
        }
      }
      return _cache = SecurityPatterns(exact: exact, substring: substring);
    } catch (_) {
      return SecurityPatterns.empty;
    }
  }
}
