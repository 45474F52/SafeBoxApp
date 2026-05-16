import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:safebox/custom_controls/expandable_text.dart';
import 'package:safebox/custom_controls/secure_keyboard.dart';
import 'package:safebox/l10n/app_localizations.dart';
import 'package:safebox/screen/recover/emergency_info_screen.dart';
import 'package:safebox/screen/recover/reset_password_screen.dart';
import 'package:safebox/services/app_values.dart';
import 'package:safebox/services/auth/login_handler.dart';
import 'package:safebox/services/helpers/snackbar_provider.dart';
import 'package:safebox/services/passwords/strength/password_security_checker.dart';
import 'package:safebox/services/reset_service.dart';
import 'package:safebox/l10n/strings.dart';
import 'package:safebox/screen/home.dart';
import 'package:safebox/services/app_settings.dart';
import 'package:safebox/services/auth/biometric_auth.dart';
import 'package:safebox/services/auth/login_attempt_manager.dart';
import 'package:safebox/services/session_manager.dart';

final class LoginWidget extends StatefulWidget {
  final bool hasMasterPassword;
  final bool isEmergencyModeActive;
  
  const LoginWidget({
    super.key,
    required this.hasMasterPassword,
    required this.isEmergencyModeActive,
  });

  @override
  State<StatefulWidget> createState() => _LoginWidgetState();
}

final class _LoginWidgetState extends State<LoginWidget> {
  final _passCtrl = TextEditingController();
  final _focusNode = FocusNode();

  late AppLocalizations _strings;
  late BiometricAuth _biometricAuth;
  late LoginHandler _loginHandler;

  bool _useSecureKeyboard = true;
  bool _isBiometricAvailable = false;
  bool _isLoading = false;
  String? _error;

  bool _hasMasterPassword = false;
  bool _isEmergencyModeActive = false;

  @override
  void initState() {
    super.initState();
    _hasMasterPassword = widget.hasMasterPassword;
    _isEmergencyModeActive = widget.isEmergencyModeActive;

    _focusNode.requestFocus();
    _useSecureKeyboard = AppSettings.useSecureKeyboard.cached;

    PackageInfo.fromPlatform().then((info) {
      AppGlobals.version = 'v${info.version}';
      if (mounted) setState(() {});
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkBiometricAvailability();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _strings = Strings.of(context);
    _biometricAuth = BiometricAuth(_strings);

    _loginHandler = LoginHandler(
      context: context,
      strings: _strings,
      biometricAuth: _biometricAuth,
      onSuccess: _onLoginSuccess,
      onFailure: () => setState(() => _error = _strings.invalidPasswordError),
      onLockout: _showLockoutMessage,
      onLoadingChanged: (loading) => setState(() => _isLoading = loading),
    );
  }

  Future<void> _checkBiometricAvailability() async {
    await _loginHandler.checkAndAutoBiometrics((available) {
      setState(() => _isBiometricAvailable = available);
    });
  }

  void _onLoginSuccess(encrypt.Key key) {
    context.read<SessionManager>().startSessionWithDataOnly(key);
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => HomeScreen(encryptedKey: key)),
      );
    }
  }

  Future<void> _showLockoutMessage() async {
    final lockoutTime = await LoginAttemptManager.getLockoutTime();

    if (lockoutTime != null && mounted) {
      final remainingTime = DateTime.fromMicrosecondsSinceEpoch(
        lockoutTime,
      ).difference(DateTime.now());

      final text = remainingTime.inMinutes <= 0
          ? '${remainingTime.inSeconds} ${_strings.secondsPrefix}'
          : '${remainingTime.inMinutes} ${_strings.minutesPrefix}';

      SnackBarProvider.showWarning(context, _strings.lockoutMessage(text));
    }
  }

  @override
  void dispose() {
    _passCtrl.dispose();
    _focusNode.dispose();
    LoginAttemptManager.resetAttempts();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isEmergencyModeActive) {
      return const EmergencyInfoScreen();
    }

    return Scaffold(
          resizeToAvoidBottomInset: true,
          appBar: _buildAppBar(),
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                physics: AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.symmetric(
                  horizontal: MediaQuery.of(context).size.width > 600
                      ? 64.0
                      : 24.0,
                  vertical: 16.0,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildLogo(),
                    const SizedBox(height: 32),
                    _buildPasswordField(),
                    const SizedBox(height: 16),
                    if (_useSecureKeyboard) _buildSecureKeyboard(),
                    _buildHintText(),
                    const SizedBox(height: 24),
                    _buildActionButtons(),
                    if (_hasMasterPassword) ...[
                      const SizedBox(height: 24),
                      _buildRecoveryButton(),
                      const SizedBox(height: 16),
                      _buildClearDataButton(),
                    ],
                    const SizedBox(height: 24),
                    _buildFooter(),
                  ],
                ),
              ),
            ),
          ),
        );
  }

  // ==================== Вспомогательные методы ====================

  AppBar _buildAppBar() {
    return AppBar(
      elevation: 0,
      actionsPadding: const EdgeInsets.only(right: 16.0),
      actions: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Text(
            AppGlobals.version,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLogo() {
    return Column(
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: Colors.deepPurple[50],
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.lock_outline,
            size: 48,
            color: Colors.deepPurple[400],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          _strings.appName,
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.deepPurple[700],
          ),
        ),
      ],
    );
  }

  Widget _buildPasswordField() {
    return TextField(
      controller: _passCtrl,
      readOnly: _useSecureKeyboard,
      autofocus: !_useSecureKeyboard,
      focusNode: _focusNode,
      obscureText: true,
      enabled: !_isLoading,
      maxLength: 20,
      style: const TextStyle(letterSpacing: 4.0),
      decoration: InputDecoration(
        prefixIcon: const Icon(Icons.lock),
        hintText: _strings.loginLabel,
        hintStyle: TextStyle(fontSize: 14),
        errorText: _error,
        errorMaxLines: 2,
        filled: true,
        fillColor: Theme.of(context).colorScheme.primaryContainer,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 16),
        suffixIcon: _passCtrl.text.isNotEmpty && !_useSecureKeyboard
            ? IconButton(
                icon: const Icon(Icons.clear, size: 20),
                onPressed: () => _passCtrl.clear(),
              )
            : null,
      ),
      onSubmitted: (_) async {
        if (_passCtrl.text.trim().isEmpty) {
          setState(() {
            _error = _strings.invalidPasswordError;
          });
          return;
        }
        else if (_passCtrl.text.trim().length < PasswordSecurityChecker.minLength) {
          setState(() {
            _error = _strings.passwordAtLeastLength(PasswordSecurityChecker.minLength);
          });
        }
        await _loginHandler.loginWithPassword(_passCtrl.text.trim());
      },
    );
  }

  Widget _buildSecureKeyboard() {
    final screenHeight = MediaQuery.of(context).size.height;

    return SecureKeyboard(
      textController: _passCtrl,
      maxLength: 32,
      keyHeight: screenHeight < 700.0 ? 28.0 : 32.0,
      keyWidth: screenHeight < 700.0 ? 26.0 : 30.0,
      backgroundColor: Colors.transparent,
      randomizeLayout: true,
      onDone: _isLoading ? null : () async {
        if (_passCtrl.text.trim().isEmpty) {
          setState(() {
            _error = _strings.invalidPasswordError;
          });
          return;
        }
        await _loginHandler.loginWithPassword(_passCtrl.text.trim());
      },
    );
  }

  Widget _buildHintText() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        _hasMasterPassword
            ? _strings.enterPasswordMsg
            : _strings.createPasswordMsg,
        style: TextStyle(color: Colors.grey[500], fontSize: 13),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton(
            onPressed: _isLoading
                ? null
                : () async {
                    if (_passCtrl.text.trim().isEmpty) {
                      setState(() {
                        _error = _strings.invalidPasswordError;
                      });
                      return;
                    }
                    await _loginHandler.loginWithPassword(
                      _passCtrl.text.trim(),
                    );
                  },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.deepPurple,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : Text(
                    _strings.signIn,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ),
        if (_isBiometricAvailable && _hasMasterPassword) ...[
          const SizedBox(width: 12),
          Container(
            decoration: BoxDecoration(
              color: Colors.grey[100],
              shape: BoxShape.circle,
            ),
            child: IconButton(
              onPressed: _isLoading
                  ? null
                  : () => _loginHandler.loginWithBiometrics(),
              icon: const Icon(Icons.fingerprint, size: 28),
              color: Colors.deepPurple,
              tooltip: _strings.useBiometricsTooltip,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildRecoveryButton() {
    return Column(
      children: [
        OutlinedButton.icon(
          icon: const Icon(Icons.lock_reset),
          label: Text(_strings.forgotPasswordBtnQuestion),
          onPressed: _isLoading ? null : () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const ResetPasswordScreen(),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildClearDataButton() {
    return OutlinedButton.icon(
      icon: const Icon(Icons.delete_sweep, size: 18),
      label: Text(_strings.clearAllData),
      onPressed: _isLoading ? null : _onClearData,
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.red,
        padding: const EdgeInsets.symmetric(vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        side: const BorderSide(color: Colors.red),
      ),
    );
  }

  Widget _buildFooter() {
    return Container(
      margin: const EdgeInsets.only(top: 24),
      child: ExpandableText(
        maxExpandableLines: 8,
        text: '${_strings.appInfo}\n\n${_strings.privacyPolicy}',
        style: TextStyle(fontSize: 11, color: Colors.grey[400]),
        color: Colors.grey[800],
      ),
    );
  }

  // ==================== Обработчики ====================

  Future<void> _onClearData() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(_strings.clearAllQuestion),
          content: Text(
            _strings.clearAllQuestionDescription
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(_strings.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: Text(_strings.clearAllData),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    setState(() => _isLoading = true);

    try {
      await ResetService.resetAllData();

      if (mounted) {
        SnackBarProvider.showInfo(context, _strings.allDataCleared);

        setState(() {
          _error = null;
          _isLoading = false;
          _isBiometricAvailable = false;
          _hasMasterPassword = false;
          _isEmergencyModeActive = false;
        });
      }
    } catch (e) {
      if (mounted) {
        SnackBarProvider.showError(context, e);
        setState(() => _isLoading = false);
      }
    }
  }
}
