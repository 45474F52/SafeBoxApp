import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/app/theme/app_colors.dart';
import 'package:safebox/features/screen/edit_data/edit_password_screen.dart';
import 'package:safebox/app/l10n/strings.dart';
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
  int _weakCount = 0;

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    final session = context.watch<SessionManager>();
    final repository = session.passwordsRepository;
    final passwords = repository.active;

    _weakCount = passwords
        .where((item) => PasswordSecurityChecker.isWeak(item.password))
        .length;

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.securityStatsTitle),
      ),
      body: Column(
        children: [
          // Сводная статистика
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              color: context.colors.primaryContainer.withAlpha(77),
              border: Border(
                bottom: BorderSide(color: context.colors.borderLight),
              ),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatItem(
                      '${passwords.length}',
                      "strings.totalPasswords", // TODO: translate
                      Icons.lock_outline,
                      context.colors.primary,
                    ),
                    Container(width: 1.0, height: 40.0, color: context.colors.borderLight),
                    _buildStatItem(
                      '$_weakCount',
                      "strings.weakPasswords", // TODO: translate
                      Icons.warning,
                      _weakCount > 0 ? context.colors.error : context.colors.success,
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // Список паролей
          Expanded(
            child: passwords.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.shield_outlined, size: 64.0, color: context.colors.iconDisabled),
                        const SizedBox(height: 16.0),
                        Text(
                          strings.emptyList,
                          style: TextStyle(color: context.colors.textSecondary, fontSize: 16.0),
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    itemCount: passwords.length,
                    itemBuilder: (context, index) {
                      final item = passwords[index];
                      final result = PasswordSecurityChecker.check(item.password);
                      final text = _getTextFromResult(strings, result);

                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16.0,
                          vertical: 6.0,
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(16.0),
                          leading: CircleAvatar(
                            backgroundColor: result.color.withAlpha(26),
                            child: Icon(
                              _getStrengthIcon(result.progress),
                              color: result.color,
                            ),
                          ),
                          title: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                StringsMasker.hideWithMask(item.login),
                                style: const TextStyle(
                                  fontSize: 16.0,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4.0),
                              Text(
                                '(${item.url})',
                                style: TextStyle(
                                  fontSize: 13.0,
                                  color: context.colors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 12.0),
                              LinearProgressIndicator(
                                value: result.progress,
                                backgroundColor: context.colors.progressBackground,
                                valueColor: AlwaysStoppedAnimation(result.color),
                                minHeight: 6,
                                borderRadius: BorderRadius.circular(3.0),
                              ),
                              const SizedBox(height: 8.0),
                              Text(
                                text,
                                style: TextStyle(
                                  fontSize: 13.0,
                                  color: result.color,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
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
                        ),
                      );
                    },
                    separatorBuilder: (_, _) => const SizedBox(height: 4.0),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String value, String label, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, size: 32.0, color: color),
        const SizedBox(height: 8.0),
        Text(
          value,
          style: TextStyle(
            fontSize: 24.0,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12.0,
            color: context.colors.textPrimary,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  IconData _getStrengthIcon(double progress) {
    if (progress >= 0.8) return Icons.shield;
    if (progress >= 0.5) return Icons.shield_outlined;
    return Icons.warning;
  }

  String _getTextFromResult(AppLocalizations strings, SecurityData data) {
    final tips = data.tips(strings);
    if (tips.isEmpty) {
      return strings.veryStrongLevelText;
    }
    return tips.join(Platform.lineTerminator);
  }
}