import 'dart:io';

enum DeviceType {
  other,
  android,
  iphone,
  windows,
  linux,
  macos;

  factory DeviceType.fromPlatform() {
    if (Platform.isAndroid) {
      return DeviceType.android;
    } else if (Platform.isIOS) {
      return DeviceType.iphone;
    } else if (Platform.isWindows) {
      return DeviceType.windows;
    } else if (Platform.isLinux) {
      return DeviceType.linux;
    } else if (Platform.isMacOS) {
      return DeviceType.macos;
    }
    return DeviceType.other;
  }
}