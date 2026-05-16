import 'package:safebox/models/sync/device.dart';
import 'package:safebox/models/sync/device_type.dart';
import 'package:safebox/services/sync/discoverer.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract final class DevicePersistence {
  static const _favKey = 'sb_favorite_devices';

  static Future<void> saveFavorite(Device favorite) async {
    final prefs = await SharedPreferences.getInstance();
    final favs = prefs.getStringList(_favKey) ?? [];
    favs.removeWhere((item) => item.startsWith('${favorite.id} '));
    favs.add('${favorite.id} ${favorite.name} ${favorite.lastIp} ${favorite.type.name}');
    await prefs.setStringList(_favKey, favs);
  }

  static Future<void> removeFavorite(Device favorite) async {
    final prefs = await SharedPreferences.getInstance();
    final favs = prefs.getStringList(_favKey) ?? [];
    favs.removeWhere((item) => item.startsWith('${favorite.id}${Discoverer.splitter}'));
    await prefs.setStringList(_favKey, favs);
  }

  static Future<List<Device>> getFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(_favKey) ?? []).map((element) {
      final p = element.split(Discoverer.splitter);
      return Device(id: p[0], name: p[1], lastIp: p[2], type: _getType(p[3]));
    }).toList();
  }

  static DeviceType _getType(String deviceName) {
    try {
      return DeviceType.values.byName(deviceName);
    } on ArgumentError {
      return DeviceType.other;
    }
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_favKey);
  }
}