import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:safebox/services/storage/passwords_storage.dart';

abstract final class DataHandler {
  static Future<List<Map<String, dynamic>>> getPasswordsForDomain(
    String domain,
    encrypt.Key key,
  ) async {
    final storage = await PasswordsStorage.create(key);
    final passwords = await storage.loadActive();

    final domainPasswords = passwords
        .where((p) => _extractDomain(p.url).contains(domain))
        .map((p) => p.toJson())
        .toList();

    return domainPasswords;
  }

  static String _extractDomain(String url) {
    try {
      final uri = Uri.parse(url);
      return uri.host.replaceAll('www.', '');
    } catch (_) {
      return url;
    }
  }
}
