import 'package:flutter/services.dart';
import 'package:safebox/core/error/storage_exception.dart';
import 'package:safebox/data/platform/usb_key_storage.dart';
import 'package:safebox/domain/entities/usb_key_info.dart';

final class AndroidUsbKeyStorage implements UsbKeyStorage {
  static const MethodChannel _channel = MethodChannel('safebox/usb_key');

  @override
  Future<List<UsbDrive>> findDrives() async {
    try {
      final list = await _channel.invokeMethod<List<dynamic>>('getDrives');
      if (list == null) return const [];
      return [
        for (final e in list)
          UsbDrive(
            path: (e as Map)['path'] as String,
            displayName: e['displayName'] as String? ?? e['path'] as String,
          ),
      ];
    } on PlatformException {
      return const [];
    }
  }

  @override
  Future<String?> read(String drivePath) async {
    try {
      return await _channel.invokeMethod<String>('readKeyFile', {
        'path': drivePath,
      });
    } on PlatformException {
      throw const StorageException('usb key read failed');
    }
  }

  @override
  Future<void> write(String drivePath, String content) async {
    try {
      await _channel.invokeMethod<void>('writeKeyFile', {
        'path': drivePath,
        'content': content,
      });
    } on PlatformException {
      throw const StorageException('usb key write failed');
    }
  }

  @override
  Future<bool> delete(String drivePath) async {
    try {
      return await _channel.invokeMethod<bool>('deleteKeyFile', {
            'path': drivePath,
          }) ??
          false;
    } on PlatformException {
      throw const StorageException('usb key delete failed');
    }
  }

  @override
  Future<UsbDrive?> grantDrive() async {
    try {
      final map = await _channel.invokeMethod<Map<dynamic, dynamic>>(
        'grantDrive',
      );
      if (map == null) return null;
      return UsbDrive(
        path: map['path'] as String,
        displayName: map['displayName'] as String? ?? map['path'] as String,
      );
    } on PlatformException {
      return null;
    }
  }
}
