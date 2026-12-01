// import 'package:encrypt/encrypt.dart' as encrypt;
// import 'package:safebox/data/sources/local/passwords_storage.dart';
// import 'package:safebox/domain/entities/password_item.dart';

// abstract final class DataHandler {
//   static Future<List<dynamic>> getPasswordsForDomain(
//     String domain,
//     encrypt.Key key,
//   ) async {
//     final storage = await PasswordsStorage.create(key);
//     final passwords = await storage.loadActive();

//     final domainPasswords = passwords
//         .where((p) => _extractDomain(p.url).contains(domain))
//         .map(_toMinimalJson)
//         .toList();

//     return domainPasswords;
//   }

//   static Map<String, dynamic> _toMinimalJson(PasswordItem p) {
//     return {
//       'id': p.id,
//       'login': p.login,
//       'password': p.password,
//       'url': p.url,
//     };
//   }

//   static String _extractDomain(String url) {
//     try {
//       final uri = Uri.parse(url);
//       return uri.host.replaceAll('www.', '');
//     } catch (_) {
//       return url;
//     }
//   }
// }
