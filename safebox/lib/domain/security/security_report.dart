import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:safebox/domain/entities/password_item.dart';

part 'security_report.freezed.dart';

@freezed
abstract class SecurityReport with _$SecurityReport {
  const factory SecurityReport({
    required List<PasswordItem> weak,
    required List<PasswordItem> reused,
    required List<PasswordItem> compromised,
    required List<PasswordItem> old,
    required int total,
    required int goodCount,
    required int uniqueProblemCount,
  }) = _SecurityReport;

  const SecurityReport._();

  factory SecurityReport.empty() => const SecurityReport(
    weak: [],
    reused: [],
    compromised: [],
    old: [],
    total: 0,
    goodCount: 0,
    uniqueProblemCount: 0,
  );

  double get scorePercent =>
      total == 0 ? 100 : (100 * goodCount / total).clamp(0, 100);
}
