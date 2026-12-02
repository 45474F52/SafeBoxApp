// import 'package:encrypt/encrypt.dart' as encrypt;
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:safebox/shared/custom_controls/secure_keyboard.dart';
// import 'package:safebox/app/l10n/app_localizations.dart';
// import 'package:safebox/app/l10n/app_localizations.dart';
// import 'package:safebox/app/settings/app_settings.dart';
// import 'package:safebox/services/auth/biometric_auth.dart';
// import 'package:safebox/services/auth/login_attempt_manager.dart';
// import 'package:safebox/services/auth/login_handler.dart';
// import 'package:safebox/core/utils/snackbar_provider.dart';
// import 'package:safebox/services/session_manager.dart';

// final class LoginDialog extends StatefulWidget {
//   const LoginDialog({super.key});

//   @override
//   State<LoginDialog> createState() => _LoginDialogState();
// }

// final class _LoginDialogState extends State<LoginDialog> {
//   final _passCtrl = TextEditingController();
//   final _focusNode = FocusNode();

//   late AppLocalizations _strings;
//   late BiometricAuth _biometricAuth;
//   late LoginHandler _loginHandler;

//   String? _error;
//   bool _isLoading = false;
//   bool _isBiometricAvailable = false;
//   bool _isBiometricChecked = false;
//   bool _isAutoBiometricTriggered = false;

//   @override
//   void initState() {
//     super.initState();
//     _focusNode.requestFocus();
//   }

//   @override
//   void didChangeDependencies() {
//     super.didChangeDependencies();
//     _strings = AppLocalizations.of(context);
//     _biometricAuth = BiometricAuth(_strings);

//     _loginHandler = LoginHandler(
//       context: context,
//       strings: _strings,
//       biometricAuth: _biometricAuth,
//       onSuccess: _onLoginSuccess,
//       onFailure: () => setState(() => _error = _strings.invalidPasswordError),
//       onLockout: _showLockoutMessage,
//       onLoadingChanged: (loading) => setState(() => _isLoading = loading),
//     );

//     if (!_isBiometricChecked) {
//       _isBiometricChecked = true;
//       _checkBiometricAvailability();
//     }
//   }

//   Future<void> _showLockoutMessage(int remainingSeconds) async {
//     if (mounted) {
//       final text = (remainingSeconds / 60) <= 0.0
//           ? '$remainingSeconds ${_strings.secondsPrefix}'
//           : '${(remainingSeconds / 60).round()} ${_strings.minutesPrefix}';

//       SnackBarProvider.showWarning(context, _strings.lockoutMessage(text));
//     }
//   }

//   Future<void> _checkBiometricAvailability() async {
//     await _loginHandler.checkAndAutoBiometrics((available) {
//       setState(() => _isBiometricAvailable = available);

//       if (available &&
//           AppSettings.biometricsEnabled.cached &&
//           !_isAutoBiometricTriggered) {
//         _isAutoBiometricTriggered = true;
//         Future.delayed(const Duration(milliseconds: 300), () {
//           if (mounted) _loginHandler.loginWithBiometrics();
//         });
//       }
//     });
//   }

//   void _onLoginSuccess(encrypt.Key key) async {
//     await context.read<SessionManager>().startSessionWithDataOnly(key);
//     if (mounted) Navigator.of(context).pop();
//   }

//   @override
//   void dispose() {
//     _passCtrl.dispose();
//     _focusNode.dispose();
//     LoginAttemptManager.resetAttempts();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final useSecureKeyboard = AppSettings.useSecureKeyboard.cached;

//     return PopScope(
//       canPop: false,
//       child: AlertDialog(
//         scrollable: true,
//         title: Text(_strings.login),
//         content: Container(
//           width: MediaQuery.of(context).size.width * 0.8,
//           constraints: const BoxConstraints(
//             minWidth: 280,
//             maxWidth: 400,
//           ),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               TextField(
//                 controller: _passCtrl,
//                 obscureText: true,
//                 focusNode: _focusNode,
//                 readOnly: useSecureKeyboard,
//                 autofocus: !useSecureKeyboard,
//                 enabled: !_isLoading,
//                 decoration: InputDecoration(
//                   labelText: _strings.loginLabel,
//                   errorText: _error,
//                 ),
//                 onSubmitted: (_) => _loginHandler.loginWithPassword(_passCtrl.text.trim()),
//               ),
//               if (useSecureKeyboard) ...[
//                 const SizedBox(height: 2.0),
//                 ClipRect(
//                   child: SizedBox(
//                     height: 260,
//                     child: SecureKeyboard(
//                       textController: _passCtrl,
//                       maxLength: 32,
//                       keyHeight: 35,
//                       keyWidth: 30,
//                       backgroundColor: Colors.transparent,
//                       randomizeLayout: true,
//                       onDone: () => _loginHandler.loginWithPassword(_passCtrl.text.trim()),
//                     ),
//                   ),
//                 ),
//               ],
//               if (_isLoading) ...[
//                 const Padding(
//                   padding: EdgeInsetsGeometry.only(top: 15.0),
//                   child: LinearProgressIndicator(),
//                 ),
//               ],
//             ],
//           ),
//         ),
//         actionsPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//         actions: [
//           TextButton(
//             onPressed: _isLoading ? null : () => _loginHandler.loginWithPassword(_passCtrl.text.trim()),
//             child: Text(_strings.signIn),
//           ),
//           if (_isBiometricAvailable) ...[
//             IconButton(
//               onPressed: _isLoading ? null : () => _loginHandler.loginWithBiometrics(),
//               icon: Icon(
//                 Icons.fingerprint,
//                 size: 36.0,
//                 color: _isLoading ? Colors.grey : Colors.blue,
//               ),
//             ),
//           ],
//         ],
//       ),
//     );
//   }
// }
