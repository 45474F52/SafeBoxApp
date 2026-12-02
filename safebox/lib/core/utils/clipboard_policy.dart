/// Политика автоочистки буфера (ARCHITECTURE.md §8).
/// Копирование секретов без autoClear запрещено.
abstract final class ClipboardPolicy {
  static const secretTtl = Duration(seconds: 30);
  static const identifierTtl = Duration(seconds: 30);
}
