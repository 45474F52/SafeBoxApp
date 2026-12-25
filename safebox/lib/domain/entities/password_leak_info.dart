/// Результат HIBP-проверки записи. Живёт отдельно от vault:
/// не влияет на updatedAt/vectorClock/history/sync.
final class PasswordLeakInfo {
  const PasswordLeakInfo({
    required this.leaked,
    required this.checkedAt,
    this.pwnedCount = 0,
  });

  final bool leaked;
  final DateTime checkedAt;
  final int pwnedCount;

  @override
  String toString() =>
      'PasswordLeakInfo(leaked: $leaked, checkedAt: $checkedAt)';
}
