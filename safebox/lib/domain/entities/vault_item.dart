/// Общий интерфейс хранимых vault-сущностей.
/// Реализуется freezed-классами через `implements`.
abstract interface class VaultItem {
  String get id;
  List<String> get tags;
  bool get favorite;
  DateTime get createdAt;
  DateTime get updatedAt;
  DateTime? get deletedAt;
  Map<String, int> get vectorClock;
}

extension VaultItemStatus on VaultItem {
  bool get isDeleted => deletedAt != null;
}
