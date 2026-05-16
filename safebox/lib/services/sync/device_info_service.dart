import 'dart:io';

import 'package:safebox/models/sync/device.dart';
import 'package:safebox/models/sync/device_type.dart';
import 'package:safebox/services/helpers/network_helper.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

abstract final class DeviceInfoService {
  static const _keyId = 'sb_device_unique_id';

  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    
    if (prefs.getString(_keyId) == null) {
      final newId = const Uuid().v4();
      await prefs.setString(_keyId, newId);
    }
  }

  static Future<Device> getCurrentDeviceRecord() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getString(_keyId);
    final name = Platform.localHostname..replaceAll(' ', '_');
    final ip = await NetworkHelper.getLocalIP() ?? '';
    return Device(id: id, name: name, lastIp: ip, type: DeviceType.fromPlatform());
  }
}