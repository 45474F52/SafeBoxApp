import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:safebox/app/theme/app_colors.dart';
import 'package:safebox/shared/custom_controls/empty_list_info.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/app/l10n/strings.dart';
import 'package:safebox/models/otp_account.dart';
import 'package:safebox/core/utils/platform_extensions.dart';
import 'package:safebox/core/utils/snackbar_provider.dart';
import 'package:safebox/services/otp/two_factor_auth_codes_generator.dart';

final class OtpManagerScreen extends StatefulWidget {
  const OtpManagerScreen({super.key});

  @override
  State<StatefulWidget> createState() => _OtpManagerScreenState();
}

final class _OtpManagerScreenState extends State<OtpManagerScreen> {
  final _storage = const FlutterSecureStorage();
  List<OtpAccount> _accounts = [];
  double _progress = 1.0;
  int _secondsLeft = 30;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _loadAccounts();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  @override
  void dispose() {
    _timer?.cancel();
    _timer = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.otpTitile),
        actions: [
          if (PlatformExtensions.isMobile)
            IconButton(
              icon: const Icon(Icons.qr_code_scanner),
              onPressed: _scanQR,
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _manualInput,
        child: const Icon(Icons.add),
      ),
      body: _accounts.isEmpty
          ? EmptyListInfo(
              title: strings.emptyList,
              description: strings.emptyOtpAccounts,
              icon: Icons.no_accounts,
            )
          : RefreshIndicator(
              onRefresh: _loadAccounts,
              child: ListView.separated(
                padding: const EdgeInsets.all(16.0),
                itemCount: _accounts.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12.0),
                itemBuilder: (context, index) {
                  return _buildAccountCard(strings, _accounts[index], index);
                },
              ),
            ),
    );
  }

  Future<void> _loadAccounts() async {
    final data = await _storage.read(key: 'sb_otp_secret');
    if (data != null) {
      Iterable json = jsonDecode(data);
      setState(() {
        _accounts = json
            .map(
              (item) => OtpAccount(name: item['name'], secret: item['secret']),
            )
            .toList();
      });
    }
  }

  Future<void> _saveAccounts() async {
    final data = jsonEncode(
      _accounts.map((a) => {'name': a.name, 'secret': a.secret}).toList(),
    );
    await _storage.write(key: 'sb_otp_secret', value: data);
  }

  void _tick() {
    final now = DateTime.now();
    final ms = now.millisecondsSinceEpoch;
    final elapsedInWindow = ms % 30_000;

    setState(() {
      _secondsLeft = ((30_000 - elapsedInWindow) / 1_000).ceil();
      if (_secondsLeft >= 30) _secondsLeft = 30;
      _progress = _secondsLeft / 30;
    });
  }

  Widget _buildAccountCard(
    AppLocalizations strings,
    OtpAccount account,
    int index,
  ) {
    final code = TwoFACodesGenerator.generateTOTP(account.secret);

    if (code == null || code.isEmpty || code.length < 6) {
      return Card(
        color: context.colors.errorContainer,
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              Icon(Icons.error, size: 48.0, color: context.colors.iconError),
              const SizedBox(height: 12.0),
              Text(strings.emptyAccountError, style: TextStyle(color: context.colors.textOnErrorContainer),),
            ],
          ),
        ),
      );
    }

    return Card(
      elevation: 2.0,
      color: context.colors.cardBackground,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
      child: InkWell(
        onTap: () {
          Clipboard.setData(ClipboardData(text: code));
          SnackBarProvider.showInfo(context, strings.copyOtpCodeSuccess);
        },
        borderRadius: BorderRadius.circular(16.0),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              // Иконка и название
              CircleAvatar(
                backgroundColor: context.colors.primaryContainer,
                radius: 28.0,
                child: Icon(
                  Icons.shield,
                  color: context.colors.iconOnPrimaryContainer,
                  size: 28.0,
                ),
              ),
              const SizedBox(width: 16.0),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      account.name,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16.0,
                        color: context.colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4.0),
                    Text( // TODO: translate
                      'Обновление через $_secondsLeft сек',
                      style: TextStyle(
                        fontSize: 12.0,
                        color: context.colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16.0),
              
              // Код с таймером
              Column(
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 50.0,
                        height: 50.0,
                        child: CircularProgressIndicator(
                          value: 1.0,
                          strokeWidth: 4.0,
                          color: context.colors.borderLight,
                        ),
                      ),
                      SizedBox(
                        width: 50.0,
                        height: 50.0,
                        child: CircularProgressIndicator(
                          value: _progress,
                          strokeWidth: 4.0,
                          color: AppColors.getOtpTimerColor(_secondsLeft),
                        ),
                      ),
                      Text(
                        '$_secondsLeft',
                        style: TextStyle(
                          fontSize: 12.0,
                          fontWeight: FontWeight.bold,
                          color: context.colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(width: 12.0),
              
              // Кнопка удаления
              IconButton(
                icon: Icon(Icons.delete_outline, color: context.colors.iconError),
                onPressed: () => _confirmDelete(index),
                tooltip: strings.delete,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _confirmDelete(int index) {
    showDialog(
      context: context,
      builder: (context) {
        final strings = Strings.of(context);
        return AlertDialog(
          title: Text(strings.deleteOtpAccountQuestion),
          content: Text(
            strings.deleteOtpAccountDescription(_accounts[index].name),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(strings.cancel),
            ),
            TextButton(
              onPressed: () {
                setState(() => _accounts.removeAt(index));
                _saveAccounts();
                Navigator.pop(context);
              },
              child: Text(strings.delete, style: TextStyle(color: context.colors.textError)),
            ),
          ],
        );
      },
    );
  }

  void _scanQR() {
    showModalBottomSheet(
      context: context,
      builder: (context) => MobileScanner(
        onDetect: (capture) {
          final raw = capture.barcodes.first.rawValue ?? "";
          final uri = Uri.parse(raw);
          final secret = uri.queryParameters['secret'];
          final issuer = uri.queryParameters['issuer'] ?? "Account";
          if (secret != null) {
            setState(
              () => _accounts.add(OtpAccount(name: issuer, secret: secret)),
            );
            _saveAccounts();
            Navigator.pop(context);
          }
        },
      ),
    );
  }

  void _manualInput() {
    final nameCtrl = TextEditingController();
    final secretCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        final strings = Strings.of(context);
        return AlertDialog(
          title: Text(strings.newOtpAccount),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: InputDecoration(
                  labelText: strings.otpAccountNameHint,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                ),
              ),
              const SizedBox(height: 12.0),
              TextField(
                controller: secretCtrl,
                decoration: InputDecoration(
                  labelText: strings.otpAccountKeyHint,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(strings.cancel),
            ),
            ElevatedButton(
              onPressed: () {
                if (nameCtrl.text.isNotEmpty && secretCtrl.text.isNotEmpty) {
                  setState(
                    () => _accounts.add(
                      OtpAccount(name: nameCtrl.text, secret: secretCtrl.text),
                    ),
                  );
                  _saveAccounts();
                  Navigator.pop(context);
                }
              },
              child: Text(strings.add),
            ),
          ],
        );
      },
    );
  }
}