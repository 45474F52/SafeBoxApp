enum MasterPasswordStrength {
  weak(0.2),
  medium(0.55),
  strong(0.9);

  const MasterPasswordStrength(this.indicatorScore);

  /// Нормализованный score для AppStrengthIndicator (0..1).
  final double indicatorScore;
}
