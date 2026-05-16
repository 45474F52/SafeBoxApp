import 'package:encrypt/encrypt.dart' as encrypt;

class LoginResult {
  final bool isSuccess;
  final String? message;
  final encrypt.Key? key;

  const LoginResult._({
    required this.isSuccess,
    this.message,
    this.key,
  });

  factory LoginResult.success(encrypt.Key key) {
    return LoginResult._(isSuccess: true, key: key);
  }

  factory LoginResult.failed(String message) {
    return LoginResult._(isSuccess: false, message: message);
  }
}
