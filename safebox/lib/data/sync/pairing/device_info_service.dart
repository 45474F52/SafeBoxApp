import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:safebox/domain/sync/entities/device.dart';
import 'package:safebox/domain/sync/entities/device_type.dart';
import 'package:safebox/core/utils/network_helper.dart';
import 'package:uuid/uuid.dart';

abstract final class DeviceInfoService {
  static const _keyId = 'sb_device_unique_id';
  static final _storage = FlutterSecureStorage();
  static String? _cachedId;

  static String get localId => _cachedId!;

  static Future<void> init() async {
    if (_cachedId != null) return;

    _cachedId = await _storage.read(key: _keyId);
    
    if (_cachedId == null) {
      _cachedId = const Uuid().v4();
      await _storage.write(key: _keyId, value: _cachedId!);
    }
  }

  static Future<Device> getCurrentDeviceRecord() async {
    if (_cachedId == null) {
      await init();
    }

    final name = Platform.localHostname.replaceAll(' ', '_');
    final ip = await NetworkHelper.getLocalIP() ?? '';
    
    return Device(id: _cachedId, name: name, lastIp: ip, type: DeviceType.fromPlatform());
  }
}