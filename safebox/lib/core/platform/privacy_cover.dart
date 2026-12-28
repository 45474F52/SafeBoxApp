/// Нативная заглушка контента (Recents / фон). Android-only, иначе no-op.
abstract class PrivacyCover {
  /// true — применено. false — сбой канала.
  Future<bool> setEnabled(bool enabled);
}
