import 'package:safebox/domain/vault/history/change_type.dart';

final class ItemVersion {
  final String id;
  final String itemId;
  final Map<String, dynamic> snapshot;
  final DateTime timestamp;
  final String deviceId;
  final ChangeType changeType;
  
  ItemVersion({
    required this.id,
    required this.itemId,
    required this.snapshot,
    required this.timestamp,
    required this.deviceId,
    required this.changeType,
  });
  
  Map<String, dynamic> toJson() => {
    'id': id,
    'itemId': itemId,
    'snapshot': snapshot,
    'timestamp': timestamp.toIso8601String(),
    'deviceId': deviceId,
    'changeType': changeType.name,
  };
  
  factory ItemVersion.fromJson(Map<String, dynamic> json) => ItemVersion(
    id: json['id'],
    itemId: json['itemId'],
    snapshot: json['snapshot'],
    timestamp: DateTime.parse(json['timestamp']),
    deviceId: json['deviceId'],
    changeType: ChangeType.values.byName(json['changeType']),
  );
}