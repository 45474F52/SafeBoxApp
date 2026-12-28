import 'package:flutter/services.dart';
import 'package:safebox/core/error/biometrics_exception.dart';

/// Снимок возможностей биометрии устройства (Android-мост).
final class BiometricCapabilities {
  const BiometricCapabilities({
    required this.supported,
    required this.canAuthenticate,
    required this.kinds,
  });

  final bool supported;
  final bool canAuthenticate;
  final Set<String> kinds;

  static const empty = BiometricCapabilities(
    supported: false,
    canAuthenticate: false,
    kinds: <String>{},
  );
}

/// MethodChannel 'safebox/biometric'. Ошибки — таксономия BiometricsException.
final class BiometricChannel {
  static const _channel = MethodChannel('safebox/biometric');

  Future<BiometricCapabilities> getCapabilities() async {
    try {
      final raw = await _channel.invokeMapMethod<String, dynamic>(
        'getCapabilities',
      );
      if (raw == null) return BiometricCapabilities.empty;
      return BiometricCapabilities(
        supported: raw['supported'] == true,
        canAuthenticate: raw['canAuthenticate'] == true,
        kinds:
            (raw['kinds'] as List?)?.whereType<String>().toSet() ??
            const <String>{},
      );
    } on MissingPluginException {
      return BiometricCapabilities.empty;
    } on PlatformException {
      return BiometricCapabilities.empty;
    }
  }

  Future<void> authenticate({
    required String title,
    String? subtitle,
    required String cancelLabel,
  }) async {
    try {
      await _channel.invokeMethod<void>('authenticate', {
        'title': title,
        'subtitle': subtitle,
        'cancel': cancelLabel,
      });
    } on PlatformException catch (e) {
      throw switch (e.code) {
        'cancelled' => const BiometricsCancelledException(),
        'unavailable' => const BiometricsUnavailableException(),
        'locked' => const BiometricsLockedException(),
        _ => const BiometricsFailedException(),
      };
    } on MissingPluginException {
      throw const BiometricsUnavailableException();
    }
  }
}
