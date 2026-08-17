import 'dart:io';

import 'package:safebox/domain/sync/entities/device.dart';
import 'package:safebox/domain/sync/entities/device_type.dart';
import 'package:safebox/core/utils/network_helper.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

abstract final class DeviceInfoService {
  static const _keyId = 'sb_device_unique_id';

  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    
    if (prefs.getString(_keyId) == null) {
      await prefs.setString(_keyId, const Uuid().v4());
    }
  }

  static Future<Device> getCurrentDeviceRecord() async {
    final prefs = await SharedPreferences.getInstance();

    var id = prefs.getString(_keyId);
    if (id == null) {
      id = const Uuid().v4();
      await prefs.setString(_keyId, id);
    }

    final name = Platform.localHostname.replaceAll(' ', '_');
    final ip = await NetworkHelper.getLocalIP() ?? '';
    
    return Device(id: id, name: name, lastIp: ip, type: DeviceType.fromPlatform());
  }
}