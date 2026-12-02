// // FILE: lib/features/screen/login_widget.dart
// import 'package:encrypt/encrypt.dart' as encrypt;
// import 'package:flutter/material.dart';
// import 'package:package_info_plus/package_info_plus.dart';
// import 'package:provider/provider.dart';
// import 'package:safebox/app/theme/app_colors.dart';
// import 'package:safebox/shared/custom_controls/expandable_text.dart';
// import 'package:safebox/shared/custom_controls/secure_keyboard.dart';
// import 'package:safebox/app/l10n/app_localizations.dart';
// import 'package:safebox/features/screen/recover/emergency_info_screen.dart';
// import 'package:safebox/features/screen/recover/reset_password_screen.dart';
// import 'package:safebox/services/app_values.dart';
// import 'package:safebox/services/auth/login_handler.dart';
// import 'package:safebox/core/utils/snackbar_provider.dart';
// import 'package:safebox/services/passwords/strength/password_security_checker.dart';
// import 'package:safebox/services/reset_service.dart';
// import 'package:safebox/app/l10n/app_localizations.dart';
// import 'package:safebox/features/screen/home.dart';
// import 'package:safebox/app/settings/app_settings.dart';
// import 'package:safebox/services/auth/biometric_auth.dart';
// import 'package:safebox/services/session_manager.dart';
// import 'package:safebox/presentation/theme/design_tokens.dart';

// final class LoginWidget extends StatefulWidget {
//   final bool hasMasterPassword;
//   final bool isEmergencyModeActive;

//   const LoginWidget({
//     super.key,
//     required this.hasMasterPassword,
//     required this.isEmergencyModeActive,
//   });

//   @override
//   State<StatefulWidget> createState() => _LoginWidgetState();
// }

// final class _LoginWidgetState extends State<LoginWidget> {
//   final _passCtrl = TextEditingController();
//   final _focusNode = FocusNode();
//   late AppLocalizations _strings;
//   late BiometricAuth _biometricAuth;
//   late LoginHandler _loginHandler;
//   bool _useSecureKeyboard = true;
//   bool _isBiometricAvailable = false;
//   bool _isLoading = false;
//   String? _error;
//   bool _hasMasterPassword = false;
//   bool _isEmergencyModeActive = false;

//   @override
//   void initState() {
//     super.initState();
//     _hasMasterPassword = widget.hasMasterPassword;
//     _isEmergencyModeActive = widget.isEmergencyModeActive;
//     _useSecureKeyboard = AppSettings.useSecureKeyboard.cached;
//     PackageInfo.fromPlatform().then((info) {
//       AppGlobals.version = 'v${info.version}';
//       if (mounted) setState(() {});
//     });
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       _checkBiometricAvailability();
//     });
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
//   }

//   Future<void> _checkBiometricAvailability() async {
//     await _loginHandler.checkAndAutoBiometrics((available) {
//       if (!mounted) return;
//       setState(() => _isBiometricAvailable = available);
//       if (_hasMasterPassword) {
//         if (available) {
//           Future.delayed(const Duration(milliseconds: 300), () {
//             if (mounted) {
//               _loginHandler.loginWithBiometrics();
//             }
//           });
//         } else {
//           _focusNode.requestFocus();
//         }
//       }
//     });
//   }

//   void _onLoginSuccess(encrypt.Key key) {
//     context.read<SessionManager>().startSessionWithDataOnly(key);
//     if (mounted) {
//       Navigator.pushReplacement(
//         context,
//         MaterialPageRoute(builder: (context) => HomeScreen(encryptedKey: key)),
//       );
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

//   @override
//   void dispose() {
//     _passCtrl.dispose();
//     _focusNode.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     if (_isEmergencyModeActive) {
//       return const EmergencyInfoScreen();
//     }
//     return Scaffold(
//       resizeToAvoidBottomInset: true,
//       appBar: _buildAppBar(),
//       body: SafeArea(
//         child: Center(
//           child: SingleChildScrollView(
//             physics: const AlwaysScrollableScrollPhysics(),
//             padding: EdgeInsets.symmetric(
//               horizontal: MediaQuery.of(context).size.width > 600.0
//                   ? 64.0
//                   : AppSpacing.xxl,
//               vertical: AppSpacing.lg,
//             ),
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               crossAxisAlignment: CrossAxisAlignment.stretch,
//               children: [
//                 _buildLogo(),
//                 const SizedBox(height: AppSpacing.xxl),
//                 _buildPasswordField(),
//                 const SizedBox(height: AppSpacing.lg),
//                 if (_useSecureKeyboard) _buildSecureKeyboard(),
//                 _buildHintText(),
//                 const SizedBox(height: AppSpacing.xxl),
//                 _buildActionButtons(),
//                 const SizedBox(height: AppSpacing.xxl),
//                 _buildFooter(),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   AppBar _buildAppBar() {
//     return AppBar(
//       elevation: 0,
//       actionsPadding: const EdgeInsets.only(right: AppSpacing.lg),
//       actions: [
//         Container(
//           padding: const EdgeInsets.symmetric(
//             horizontal: AppSpacing.sm,
//             vertical: AppSpacing.xs,
//           ),
//           child: Text(
//             AppGlobals.version,
//             style: AppTextStyles.caption.copyWith(
//               color: context.colors.textSecondary,
//               fontWeight: FontWeight.w500,
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildLogo() {
//     return Column(
//       children: [
//         Container(
//           width: 80,
//           height: 80,
//           decoration: BoxDecoration(
//             color: context.colors.primaryContainer,
//             shape: BoxShape.circle,
//           ),
//           child: Icon(
//             Icons.lock_outline,
//             size: AppIconSize.xl * 1.5,
//             color: context.colors.iconOnPrimaryContainer,
//           ),
//         ),
//         const SizedBox(height: AppSpacing.lg),
//         Text(
//           _strings.appName,
//           style: AppTextStyles.heading1.copyWith(color: context.colors.primary),
//         ),
//       ],
//     );
//   }

//   Widget _buildPasswordField() {
//     return TextField(
//       controller: _passCtrl,
//       readOnly: _useSecureKeyboard,
//       autofocus: !_useSecureKeyboard,
//       focusNode: _focusNode,
//       obscureText: true,
//       enabled: !_isLoading,
//       maxLength: 20,
//       style: AppTextStyles.body.copyWith(letterSpacing: 4.0),
//       decoration: InputDecoration(
//         prefixIcon: Icon(
//           Icons.lock,
//           color: context.colors.iconSecondary,
//           size: AppIconSize.lg,
//         ),
//         hintText: _strings.loginLabel,
//         hintStyle: AppTextStyles.label.copyWith(
//           color: context.colors.textSecondary,
//         ),
//         errorText: _error,
//         errorMaxLines: 2,
//         filled: true,
//         fillColor: context.colors.inputBackground,
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(AppRadius.md),
//           borderSide: BorderSide.none,
//         ),
//         contentPadding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
//         suffixIcon: _passCtrl.text.isNotEmpty && !_useSecureKeyboard
//             ? IconButton(
//                 icon: const Icon(Icons.clear, size: AppIconSize.md),
//                 onPressed: () => _passCtrl.clear(),
//               )
//             : null,
//       ),
//       onSubmitted: (_) async {
//         if (_passCtrl.text.trim().isEmpty) {
//           setState(() {
//             _error = _strings.invalidPasswordError;
//           });
//           return;
//         } else if (_passCtrl.text.trim().length <
//             PasswordSecurityChecker.minLength) {
//           setState(() {
//             _error = _strings.passwordAtLeastLength(
//               PasswordSecurityChecker.minLength,
//             );
//           });
//           return;
//         }
//         await _loginHandler.loginWithPassword(_passCtrl.text.trim());
//       },
//     );
//   }

//   Widget _buildSecureKeyboard() {
//     final screenHeight = MediaQuery.of(context).size.height;
//     return SecureKeyboard(
//       textController: _passCtrl,
//       maxLength: 32,
//       keyHeight: screenHeight < 700.0 ? 28.0 : 32.0,
//       keyWidth: screenHeight < 700.0 ? 26.0 : 30.0,
//       backgroundColor: Colors.transparent,
//       randomizeLayout: true,
//       onDone: _isLoading
//           ? null
//           : () async {
//               if (_passCtrl.text.trim().isEmpty) {
//                 setState(() {
//                   _error = _strings.invalidPasswordError;
//                 });
//                 return;
//               } else if (_passCtrl.text.trim().length <
//                   PasswordSecurityChecker.minLength) {
//                 setState(() {
//                   _error = _strings.passwordAtLeastLength(
//                     PasswordSecurityChecker.minLength,
//                   );
//                 });
//                 return;
//               }
//               await _loginHandler.loginWithPassword(_passCtrl.text.trim());
//             },
//     );
//   }

//   Widget _buildHintText() {
//     return Container(
//       padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
//       child: Text(
//         _hasMasterPassword
//             ? _strings.enterPasswordMsg
//             : _strings.createPasswordMsg,
//         style: AppTextStyles.label.copyWith(
//           color: context.colors.textSecondary,
//         ),
//         textAlign: TextAlign.center,
//       ),
//     );
//   }

//   Widget _buildActionButtons() {
//     return Column(
//       children: [
//         SizedBox(
//           width: 320.0,
//           child: ElevatedButton(
//             onPressed: _isLoading
//                 ? null
//                 : () async {
//                     /* ... */
//                   },
//             style: ElevatedButton.styleFrom(
//               backgroundColor: context.colors.primary,
//               foregroundColor: context.colors.textOnPrimary,
//               padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(AppRadius.md),
//               ),
//               elevation: 2,
//             ),
//             child: _isLoading
//                 ? const SizedBox(
//                     width: AppIconSize.md,
//                     height: AppIconSize.md,
//                     child: CircularProgressIndicator(
//                       strokeWidth: 2,
//                       valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
//                     ),
//                   )
//                 : Text(
//                     _strings.signIn,
//                     style: AppTextStyles.body.copyWith(
//                       fontWeight: FontWeight.w600,
//                       letterSpacing: 0.5,
//                     ),
//                   ),
//           ),
//         ),
//         if (_hasMasterPassword) ...[
//           const SizedBox(height: AppSpacing.lg),
//           if (_isBiometricAvailable) ...[
//             Container(
//               decoration: BoxDecoration(
//                 color: context.colors.primaryContainer.withAlpha(128),
//                 shape: BoxShape.circle,
//               ),
//               child: IconButton(
//                 onPressed: _isLoading
//                     ? null
//                     : () => _loginHandler.loginWithBiometrics(),
//                 icon: Icon(
//                   Icons.fingerprint,
//                   size: AppIconSize.xl,
//                   color: context.colors.iconOnPrimaryContainer,
//                 ),
//                 tooltip: _strings.useBiometricsTooltip,
//               ),
//             ),
//             const SizedBox(height: AppSpacing.xxl),
//           ],
//           Row(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               TextButton(
//                 onPressed: _isLoading
//                     ? null
//                     : () {
//                         Navigator.push(
//                           context,
//                           MaterialPageRoute(
//                             builder: (context) => const ResetPasswordScreen(),
//                           ),
//                         );
//                       },
//                 style: TextButton.styleFrom(
//                   foregroundColor: context.colors.textSecondary,
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: AppSpacing.lg,
//                   ),
//                 ),
//                 child: Text(
//                   _strings.forgotPasswordBtnQuestion,
//                   style: AppTextStyles.body.copyWith(fontSize: 13),
//                 ),
//               ),
//               Container(
//                 width: 1,
//                 height: 16,
//                 color: context.colors.borderLight,
//               ),
//               TextButton(
//                 onPressed: _isLoading ? null : _onClearData,
//                 style: TextButton.styleFrom(
//                   foregroundColor: context.colors.error,
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: AppSpacing.lg,
//                   ),
//                 ),
//                 child: Text(
//                   _strings.clearData,
//                   style: AppTextStyles.body.copyWith(fontSize: 13),
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ],
//     );
//   }

//   Widget _buildFooter() {
//     return Container(
//       margin: const EdgeInsets.only(top: AppSpacing.xxl),
//       child: ExpandableText(
//         maxExpandableLines: 8,
//         text: '${_strings.appInfo}\n${_strings.privacyPolicy}',
//         style: AppTextStyles.caption,
//         color: context.colors.textSecondary,
//       ),
//     );
//   }

//   Future<void> _onClearData() async {
//     final confirmed = await showDialog<bool>(
//       context: context,
//       builder: (context) {
//         return AlertDialog(
//           title: Text(_strings.clearAllQuestion),
//           content: Text(_strings.clearAllQuestionDescription),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.pop(context, false),
//               child: Text(_strings.cancel),
//             ),
//             TextButton(
//               onPressed: () => Navigator.pop(context, true),
//               style: TextButton.styleFrom(
//                 foregroundColor: context.colors.error,
//               ),
//               child: Text(_strings.clearAllData),
//             ),
//           ],
//         );
//       },
//     );
//     if (confirmed != true) return;
//     setState(() => _isLoading = true);
//     try {
//       await ResetService.resetAllData();
//       if (mounted) {
//         SnackBarProvider.showInfo(context, _strings.allDataCleared);
//         setState(() {
//           _error = null;
//           _isLoading = false;
//           _isBiometricAvailable = false;
//           _hasMasterPassword = false;
//           _isEmergencyModeActive = false;
//         });
//       }
//     } catch (e) {
//       if (mounted) {
//         SnackBarProvider.showError(context, e);
//         setState(() => _isLoading = false);
//       }
//     }
//   }
// }
