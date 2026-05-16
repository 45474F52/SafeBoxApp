final class DigitalLegacyConfig {
  final bool isEnabled;
  final int inactivityDays;
  final String trustedInfo;
  final DateTime lastActivity;
  final int totalShares;
  final int threshold;
  final DateTime createdAt;
  
  DigitalLegacyConfig({
    required this.isEnabled,
    required this.inactivityDays,
    required this.trustedInfo,
    required this.lastActivity,
    required this.totalShares,
    required this.threshold,
    required this.createdAt,
  });
  
  Map<String, dynamic> toJson() => {
    'isEnabled': isEnabled,
    'inactivityDays': inactivityDays,
    'trustedInfo': trustedInfo,
    'lastActivity': lastActivity.toIso8601String(),
    'totalShares': totalShares,
    'threshold': threshold,
    'createdAt': createdAt.toIso8601String(),
  };
  
  factory DigitalLegacyConfig.fromJson(Map<String, dynamic> json) => DigitalLegacyConfig(
    isEnabled: json['isEnabled'],
    inactivityDays: json['inactivityDays'],
    trustedInfo: json['trustedInfo'],
    lastActivity: DateTime.parse(json['lastActivity']),
    totalShares: json['totalShares'] ?? 5,
    threshold: json['threshold'] ?? 3,
    createdAt: json['createdAt'] != null 
        ? DateTime.parse(json['createdAt']) 
        : DateTime.now(),
  );
}