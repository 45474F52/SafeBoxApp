// ignore_for_file: unnecessary_this

import 'package:safebox/domain/sync/entities/device_type.dart';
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
  }) : this.id = id ?? const Uuid().v4(),
       this.type = type ?? DeviceType.other;

  String toSmartString() {
    if (name.isNotEmpty) return name;
    if (lastIp.isNotEmpty) return lastIp;
    if (id.isNotEmpty) return id;
    return '[unknown]';
  }

  @override
  String toString() => '$id $name $lastIp';

  @override
  bool operator ==(Object other) =>
    identical(this, other) ||
    other is Device &&
      runtimeType == other.runtimeType &&
      id == other.id;

  @override
  int get hashCode => id.hashCode;
}