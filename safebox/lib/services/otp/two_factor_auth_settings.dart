import 'package:otp/otp.dart';

final class TwoFASettings {
  /// Длина кода
  final int length;
  /// Интервал обновления
  final int interval;
  final Algorithm algorithm;
  final bool isGoogle;

  const TwoFASettings({
    this.length = 6, 
    this.interval = 30, 
    this.algorithm = Algorithm.SHA256, 
    this.isGoogle = false,
  });
}