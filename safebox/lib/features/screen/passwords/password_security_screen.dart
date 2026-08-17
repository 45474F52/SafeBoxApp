import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:safebox/shared/custom_controls/expandable_text.dart';
import 'package:safebox/shared/custom_controls/layout_changer.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/features/screen/edit_data/edit_password_screen.dart';
import 'package:safebox/app/l10n/strings.dart';
import 'package:safebox/services/app_values.dart';
import 'package:safebox/core/utils/snackbar_provider.dart';
import 'package:safebox/core/utils/strings_masker.dart';
import 'package:safebox/services/passwords/strength/password_security_checker.dart';
import 'package:safebox/services/passwords/strength/security_data.dart';
import 'package:safebox/services/session_manager.dart';
import 'package:safebox/domain/vault/entities/password_item.dart';

class PasswordSecurityScreen extends StatefulWidget {
  const PasswordSecurityScreen({super.key});

  @override
  State<StatefulWidget> createState() => _PasswordSecurityScreenState();
}

class _PasswordSecurityScreenState extends State<PasswordSecurityScreen> {
  int _totalCount = 0;
  int _weakCount = 0;

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);

    final session = context.watch<SessionManager>();
    final repository = session.passwordsRepository;
    final passwords = repository.active;

    _totalCount = passwords.length;
    _weakCount = passwords
        .where((item) => PasswordSecurityChecker.isWeak(item.password))
        .length;

    return Scaffold(
      appBar: AppBar(title: Text(strings.securityStatsTitle)),
      body: Column(
        children: [
          Expanded(
            child: ListView.separated(
              itemCount: passwords.length,
              itemBuilder: (context, index) {
                final item = passwords[index];
                final result = PasswordSecurityChecker.check(item.password);

                final text = _getTextFromResult(
                  strings,
                  result,
                );

                return ListTile(
                  title: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            StringsMasker.hideWithMask(item.login),
                            style: TextStyle(
                              fontSize: 16.0,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(width: 8.0),
                          Text(
                            '(${item.url})',
                            style: TextStyle(
                              fontSize: 14.0,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 4.0),
                      Text(
                        StringsMasker.hideWithMask(item.password),
                        style: TextStyle(
                          fontSize: 14.0,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                  subtitle: LayoutChanger(
                    defaultLayout: Column(
  mainAxisSize: MainAxisSize.min,
                      children: [
                      Flexible(
                        fit: FlexFit.loose,
                        child: LinearProgressIndicator(
                          value: result.progress,
                          backgroundColor: Colors.grey,
                          valueColor: AlwaysStoppedAnimation(result.color),
                        ),
                      ),
                      SizedBox(height: 2.0),
                      ExpandableText(
                        text: text,
                        maxExpandableLines: 3,
                        style: TextStyle(fontSize: 14.0, color: result.color),
                      ),
                    ],
                    ),
                    layouts: {
                      ScreenSize.desktop.minWidth: (context) {
                        return Row(
  mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        fit: FlexFit.loose,
                        child: LinearProgressIndicator(
                          value: result.progress,
                          backgroundColor: Colors.grey,
                          valueColor: AlwaysStoppedAnimation(result.color),
                        ),
                      ),
                      SizedBox(width: 16.0),
                      Text(
                        text,
                        style: TextStyle(fontSize: 14.0, color: result.color),
                      ),
                    ],
                  );
                      }
                    },
                  ),
                  onTap: () async {
                    final edited = await Navigator.push<PasswordItem>(
                      context,
                      MaterialPageRoute(
                        builder: (context) => EditPasswordScreen(item: item),
                      ),
                    );

                    if (edited != null) {
                      if (!await repository.update(edited) && context.mounted) {
                        SnackBarProvider.showWarning(
                          context,
                          strings.updatePasswordError(edited.id),
                        );
                      } else {
                        setState(() {});
                      }
                    }
                  },
                );
              },
              separatorBuilder: (_, _) => Divider(),
            ),
          ),
          Padding(
            padding: EdgeInsetsGeometry.all(16.0),
            child: Text(
              Strings.of(context).statsSummaryMessage(_totalCount, _weakCount),
              style: TextStyle(fontSize: 14.0, color: Colors.grey[600]),
            ),
          ),
        ],
      ),
    );
  }

  String _getTextFromResult(
    AppLocalizations strings,
    SecurityData data,
  ) {
    final tips = data.tips(strings);
    if (tips.isEmpty) {
      return strings.veryStrongLevelText;
    }
    return tips.join(Platform.lineTerminator);
  }
}
