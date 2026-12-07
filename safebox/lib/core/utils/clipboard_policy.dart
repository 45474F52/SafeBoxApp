/// Политика автоочистки буфера.
abstract final class ClipboardPolicy {
  static const secretTtl = Duration(seconds: 30);
  static const identifierTtl = Duration(seconds: 30);
}
