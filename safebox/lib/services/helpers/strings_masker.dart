abstract final class StringsMasker {
  static String hideWithMask(String text) {
    final mask = '***';
    if (text.length >= 6) {
      final prefix = text.substring(0, 3);
      final suffix = text.substring(text.length - 3);
      return '$prefix$mask$suffix';
    } else {
      return mask;
    }
  }
}