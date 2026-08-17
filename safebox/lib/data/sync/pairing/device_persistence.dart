import 'dart:convert';

import 'package:safebox/domain/sync/entities/device.dart';
import 'package:safebox/domain/sync/entities/device_type.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract final class DevicePersistence {
  static const _favKey = 'sb_favorite_devices';

  static Future<void> saveFavorite(Device favorite) async {
    final prefs = await SharedPreferences.getInstance();
    final favs = prefs.getStringList(_favKey) ?? [];

    favs.removeWhere((raw) => _readId(raw) == favorite.id);

    favs.add(jsonEncode({
      'id': favorite.id,
      'name': favorite.name,
      'lastIp': favorite.lastIp,
      'type': favorite.type.name,
    }));

    await prefs.setStringList(_favKey, favs);
  }

  static Future<void> removeFavorite(Device favorite) async {
    final prefs = await SharedPreferences.getInstance();
    final favs = prefs.getStringList(_favKey) ?? [];

    favs.removeWhere((raw) => _readId(raw) == favorite.id);

    await prefs.setStringList(_favKey, favs);
  }

  static Future<List<Device>> getFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final rawList = prefs.getStringList(_favKey) ?? [];
    final devices = <Device>[];

    for (final raw in rawList) {
      final device = _decode(raw);
      if (device != null) {
        devices.add(device);
      }
    }
    
    return devices;
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_favKey);
  }

  static String? _readId(String raw) {
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      return json['id'] as String?;
    } catch (_) {
      final parts = raw.split(' ');
      return parts.isNotEmpty ? parts.first : null;
    }
  }

  static Device? _decode(String raw) {
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;

      final id = json['id'] as String? ?? '';
      final name = json['name'] as String? ?? '';
      final lastIp = json['lastIp'] as String? ?? '';
      final typeName = json['type'] as String? ?? DeviceType.other.name;

      if (id.isEmpty) return null;

      return Device(
        id: id,
        name: name,
        lastIp: lastIp,
        type: _parseType(typeName),
      );
    } catch (_) {
      return _decodeLegacy(raw);
    }
  }

  static Device? _decodeLegacy(String raw) {
    final parts = raw.split(' ');

    if (parts.length < 4) return null;

    final id = parts.first;
    final type = _parseType(parts.last);
    final lastIp = parts[parts.length - 2];
    final name = parts.sublist(1, parts.length - 2).join(' ');

    return Device(
      id: id,
      name: name,
      lastIp: lastIp,
      type: type,
    );
  }

  static DeviceType _parseType(String value) {
    return DeviceType.values.firstWhere(
      (e) => e.name == value,
      orElse: () => DeviceType.other,
    );
  }
}