/// Результат одной проверки.
enum IntegrityStatus { ok, warning, failed, skipped }

final class IntegrityItem {
  const IntegrityItem({
    required this.name,
    required this.status,
    required this.messageKey,
  });

  /// Имя файла или технический идентификатор проверки.
  final String name;
  final IntegrityStatus status;
  final String messageKey;
}

final class IntegrityReport {
  const IntegrityReport({required this.items, required this.checkedAt});

  final List<IntegrityItem> items;
  final DateTime checkedAt;

  int get total => items.length;

  int get ok => items.where((i) => i.status == IntegrityStatus.ok).length;

  int get warnings =>
      items.where((i) => i.status == IntegrityStatus.warning).length;

  List<IntegrityItem> get failed => items
      .where((i) => i.status == IntegrityStatus.failed)
      .toList(growable: false);

  bool get hasFailures => failed.isNotEmpty;
}
