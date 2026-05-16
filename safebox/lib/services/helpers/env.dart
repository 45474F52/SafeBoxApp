import 'package:flutter_dotenv/flutter_dotenv.dart';

abstract final class Env {
  static const _apiPortKey = '__API_PORT';
  static const _bridgePortKey = '__BRIDGE_PORT';

  static Future<void> load() async {
    await dotenv.load();
    _validateRequired();
  }
  
  static void _validateRequired() {
    const requiredKeys = [
      _apiPortKey,
      _bridgePortKey,
    ];

    for (final key in requiredKeys) {
      if (!dotenv.env.containsKey(key)) {
        throw Exception('Missing required environment variable: $key');
      }
    }
  }

  static int get apiPort => int.parse(dotenv.env[_apiPortKey]!);
  static int get bridgePort => int.parse(dotenv.env[_bridgePortKey]!);
}