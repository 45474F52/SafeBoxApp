// ignore_for_file: unnecessary_this

import 'package:safebox/models/sync/device_type.dart';
import 'package:uuid/uuid.dart';

final class Device {
  final String id;
  final String name;
  final String lastIp;
  final DeviceType type;
  bool? isOnline;

  Device({
    String? id,
    DeviceType? type,
    required this.name,
    required this.lastIp,
    this.isOnline = false,
  }) : this.id = id ?? Uuid().v4(),
       this.type = type ?? DeviceType.other;

  String toSmartString() {
    if (name.isEmpty) {
      if (lastIp.isEmpty) {
        if (id.isEmpty) {
          return '[unknown]';
        }
        return id;
      }
      return lastIp;
    }
    return name;
  }

  @override
  String toString() {
    return [id, name, lastIp].join(' ');
  }

  @override
  bool operator ==(Object other) {
    if (other is Device) {
      return other.id == this.id;
    }
    return super == other;
  }

  @override
  int get hashCode =>
      id.hashCode +
      name.hashCode +
      lastIp.hashCode +
      id.length +
      name.length +
      lastIp.length;
}