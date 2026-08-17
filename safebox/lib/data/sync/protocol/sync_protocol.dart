import 'package:safebox/data/sync/protocol/sync_error_type.dart';
import 'package:safebox/domain/sync/entities/device.dart';
import 'package:safebox/domain/sync/entities/device_type.dart';
import 'package:safebox/domain/sync/entities/sync_decision.dart';

final class SyncRoutes {
  static const handshake = '/handshake';
  static const data = '/data';
  static const pushData = '/push-data';
}

final class SyncHeaders {
  static const authorization = 'Authorization';
  static const bearerPrefix = 'Bearer';

  static String bearer(String token) {
    return '$bearerPrefix $token';
  }

  static String? parseBearer(String? headerValue) {
    if (headerValue == null || headerValue.isEmpty) {
      return null;
    }

    const prefixWithSpace = '$bearerPrefix ';

    if (!headerValue.startsWith(prefixWithSpace)) {
      return null;
    }

    final token = headerValue.substring(prefixWithSpace.length).trim();

    return token.isEmpty ? null : token;
  }
}

String? _optionalString(
  Map<String, dynamic> json,
  String key,
) {
  final value = json[key];

  if (value is String && value.isNotEmpty) {
    return value;
  }

  return null;
}

final class HandshakeRequest {
  const HandshakeRequest({
    required this.publicKey,
    required this.device,
  });

  final String publicKey;
  final Device device;

  factory HandshakeRequest.fromJson(Map<String, dynamic> json) {
    final publicKey = json['publicKey'];

    if (publicKey is! String || publicKey.isEmpty) {
      throw const FormatException('publicKey is required');
    }

    final deviceJson = json['device'];

    if (deviceJson is! Map<String, dynamic>) {
      throw const FormatException('device is required');
    }

    return HandshakeRequest(
      publicKey: publicKey,
      device: _parseDevice(deviceJson),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'publicKey': publicKey,
      'device': {
        'id': device.id,
        'name': device.name,
        'type': device.type.name,
        'lastIp': device.lastIp,
      },
    };
  }

  static Device _parseDevice(Map<String, dynamic> json) {
    final id = json['id'] as String? ?? '';
    final name = json['name'] as String? ?? '';
    final lastIp = json['lastIp'] as String? ?? '';
    final typeName = json['type'] as String? ?? DeviceType.other.name;

    final type = DeviceType.values.firstWhere(
      (e) => e.name == typeName,
      orElse: () => DeviceType.other,
    );

    return Device(
      id: id,
      name: name,
      lastIp: lastIp,
      type: type,
    );
  }
}

final class HandshakeResponse {
  const HandshakeResponse({
    required this.decision,
    this.publicKey,
    this.sessionToken,
  });

  final SyncDecision decision;
  final String? publicKey;
  final String? sessionToken;

  bool get isApproved {
    return publicKey != null && sessionToken != null;
  }

  factory HandshakeResponse.fromJson(Map<String, dynamic> json) {
    final decisionName = json['decision'];

    if (decisionName is! String || decisionName.isEmpty) {
      throw const FormatException('decision is required');
    }

    final decision = SyncDecision.values.firstWhere(
      (value) => value.name == decisionName,
      orElse: () => throw FormatException(
        'Unknown sync decision: $decisionName',
      ),
    );

    return HandshakeResponse(
      decision: decision,
      publicKey: _optionalString(json, 'publicKey'),
      sessionToken: _optionalString(json, 'sessionToken'),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'decision': decision.name,
      if (publicKey != null) 'publicKey': publicKey,
      if (sessionToken != null) 'sessionToken': sessionToken,
    };
  }
}

final class EncryptedPayload {
  const EncryptedPayload({
    required this.data,
    required this.iv,
  });

  final String data;
  final String iv;

  factory EncryptedPayload.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    final iv = json['iv'];

    if (data is! String || data.isEmpty) {
      throw const FormatException('data is required');
    }

    if (iv is! String || iv.isEmpty) {
      throw const FormatException('iv is required');
    }

    return EncryptedPayload(
      data: data,
      iv: iv,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'data': data,
      'iv': iv,
    };
  }
}

final class SyncDataJson {
  const SyncDataJson({
    required this.passwords,
    required this.cards,
  });

  final List<Map<String, dynamic>> passwords;
  final List<Map<String, dynamic>> cards;

  factory SyncDataJson.fromJson(Map<String, dynamic> json) {
    final passwords = json['passwords'];
    final cards = json['cards'];

    if (passwords is! List) {
      throw const FormatException('passwords list is required');
    }

    if (cards is! List) {
      throw const FormatException('cards list is required');
    }

    return SyncDataJson(
      passwords: passwords
          .whereType<Map<String, dynamic>>()
          .toList(),
      cards: cards
          .whereType<Map<String, dynamic>>()
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'passwords': passwords,
      'cards': cards,
    };
  }
}

final class SyncErrorResponse {
  const SyncErrorResponse({
    required this.errorType,
    this.retryAfter,
  });

  final SyncErrorType errorType;
  final int? retryAfter;

  factory SyncErrorResponse.fromJson(Map<String, dynamic> json) {
    final errorTypeName = json['errorType'];
    final retryAfter = json['retryAfter'];

    if (errorTypeName is! String || errorTypeName.isEmpty) {
      throw const FormatException('errorType is required');
    }

    final errorType = SyncErrorType.values.firstWhere(
      (value) => value.name == errorTypeName,
      orElse: () => throw FormatException(
        'Unknown sync error type: $errorTypeName',
      ),
    );

    return SyncErrorResponse(
      errorType: errorType,
      retryAfter: retryAfter is int ? retryAfter : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'errorType': errorType.name,
      if (retryAfter != null) 'retryAfter': retryAfter,
    };
  }
}