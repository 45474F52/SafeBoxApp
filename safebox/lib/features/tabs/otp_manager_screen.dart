import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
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
          IconButton(
            icon: const Icon(Icons.qr_code_scanner),
            onPressed: PlatformExtensions.isMobile ? _scanQR : null,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _manualInput,
        mouseCursor: SystemMouseCursors.click,
        child: const Icon(Icons.add),
      ),
      body: _accounts.isEmpty
          ? EmptyListInfo(
              title: strings.emptyList,
              description: strings.emptyOtpAccounts,
              icon: Icons.no_accounts,
            )
          : ListView.builder(
              itemCount: _accounts.length,
              itemBuilder: (context, index) {
                return _buildAccountCard(strings, _accounts[index], index);
              },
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
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error, size: 64.0, color: Colors.red),
            const SizedBox(height: 20.0),
            Text(strings.emptyAccountError),
          ],
        ),
      );
    }

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 8.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.0)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(15.0),
        title: Text(
          account.name,
          style: const TextStyle(color: Colors.grey, fontSize: 14.0),
        ),
        subtitle: Text(
          "${code.substring(0, 3)} ${code.substring(3)}",
          style: TextStyle(
            fontSize: 32.0,
            fontWeight: FontWeight.bold,
            color: _getColorOfProgress(_secondsLeft),
          ),
        ),
        trailing: SizedBox(
          width: 100.0,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 30.0,
                    height: 30.0,
                    child: CircularProgressIndicator(
                      value: 1.0,
                      strokeWidth: 3.0,
                      color: Colors.grey[800],
                    ),
                  ),
                  SizedBox(
                    width: 30.0,
                    height: 30.0,
                    child: CircularProgressIndicator(
                      value: _progress,
                      strokeWidth: 3.0,
                      color: _getColorOfProgress(_secondsLeft),
                    ),
                  ),
                  Text('$_secondsLeft', style: const TextStyle(fontSize: 10.0)),
                ],
              ),
              const SizedBox(width: 16.0),
              IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                onPressed: () => _confirmDelete(index),
              ),
            ],
          ),
        ),
        onTap: () {
          Clipboard.setData(ClipboardData(text: code));
          SnackBarProvider.showInfo(context, strings.copyOtpCodeSuccess);
        },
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
              child: Text(strings.delete, style: TextStyle(color: Colors.red)),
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
                  hintText: strings.otpAccountNameHint,
                ),
              ),
              TextField(
                controller: secretCtrl,
                decoration: InputDecoration(
                  hintText: strings.otpAccountKeyHint,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(strings.cancel),
            ),
            TextButton(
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

  Color _getColorOfProgress(int secondsLeft) {
    if (_secondsLeft < 5) return Colors.red;
    if (_secondsLeft < 10) return Colors.deepOrange;
    if (_secondsLeft < 15) return Colors.orange;
    return Colors.blue;
  }
}
