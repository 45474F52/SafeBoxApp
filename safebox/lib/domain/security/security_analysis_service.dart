import 'dart:isolate';

import 'package:safebox/domain/entities/password_item.dart';
import 'package:safebox/domain/security/security_patterns_loader.dart';
import 'package:safebox/domain/security/security_report.dart';

final class SecurityAnalysisService {
  SecurityAnalysisService({
    required this.patternsLoader,
    this.weakThreshold = 0.4,
    this.oldAgeDays = 180,
  });

  final SecurityPatternsLoader patternsLoader;
  final double weakThreshold;
  final int oldAgeDays;

  Future<SecurityReport> analyze(List<PasswordItem> items) async {
    if (items.isEmpty) return SecurityReport.empty();

    // Всё read-from-this ДО замыкания, чтобы isolate не захватывал this.
    final patterns = await patternsLoader.load();
    final now = DateTime.now().toUtc();
    final cutoff = now.subtract(Duration(days: oldAgeDays));
    final threshold = weakThreshold;

    return Isolate.run(
      () => _analyzeIsolate(
        items: items,
        patterns: patterns,
        weakThreshold: threshold,
        cutoff: cutoff,
      ),
    );
  }

  static SecurityReport _analyzeIsolate({
    required List<PasswordItem> items,
    required SecurityPatterns patterns,
    required double weakThreshold,
    required DateTime cutoff,
  }) {
    final weak = <PasswordItem>[];
    final reused = <PasswordItem>[];
    final compromised = <PasswordItem>[];
    final old = <PasswordItem>[];

    final byPassword = <String, List<PasswordItem>>{};
    for (final item in items) {
      final pwd = item.password.value;
      (byPassword[pwd] ??= []).add(item);
    }

    final reusedIds = <String>{
      for (final group in byPassword.values)
        if (group.length > 1)
          for (final it in group) it.id,
    };

    for (final item in items) {
      if (item.strengthScore < weakThreshold) weak.add(item);
      if (reusedIds.contains(item.id)) reused.add(item);

      final pwdLower = item.password.value.toLowerCase();
      final isCompromised =
          patterns.exact.contains(pwdLower) ||
          patterns.substring.any((p) => pwdLower.contains(p));
      if (isCompromised) compromised.add(item);

      if (item.updatedAt.isBefore(cutoff)) old.add(item);
    }

    final problemIds = <String>{
      for (final it in weak) it.id,
      for (final it in reused) it.id,
      for (final it in compromised) it.id,
      for (final it in old) it.id,
    };

    final total = items.length;
    final goodCount = total - problemIds.length;

    return SecurityReport(
      weak: weak,
      reused: reused,
      compromised: compromised,
      old: old,
      total: total,
      goodCount: goodCount,
      uniqueProblemCount: problemIds.length,
    );
  }
}
