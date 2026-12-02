// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:safebox/core/di/injection.dart';
// import 'package:safebox/domain/repositories/passwords_repository.dart';
// import 'package:safebox/app/l10n/app_localizations.dart';
// import 'package:safebox/app/theme/app_colors.dart';
// import 'package:safebox/features/screen/edit_data/edit_password_screen.dart';
// import 'package:safebox/app/l10n/app_localizations.dart';
// import 'package:safebox/core/utils/snackbar_provider.dart';
// import 'package:safebox/core/utils/strings_masker.dart';
// import 'package:safebox/services/passwords/strength/password_security_checker.dart';
// import 'package:safebox/services/passwords/strength/security_data.dart';
// import 'package:safebox/domain/entities/password_item.dart';
// import 'package:safebox/presentation/theme/design_tokens.dart';

// class PasswordSecurityScreen extends StatefulWidget {
//   const PasswordSecurityScreen({super.key});

//   @override
//   State<StatefulWidget> createState() => _PasswordSecurityScreenState();
// }

// class _PasswordSecurityScreenState extends State<PasswordSecurityScreen> {
//   int _weakCount = 0;

//   @override
//   Widget build(BuildContext context) {
//     final strings = AppLocalizations.of(context);
//     final repository = getIt<PasswordsRepository>();
//     final passwords = repository.active;
//     _weakCount = passwords
//         .where((item) => PasswordSecurityChecker.isWeak(item.password))
//         .length;

//     return Scaffold(
//       appBar: AppBar(title: Text(strings.securityStatsTitle)),
//       body: Column(
//         children: [
//           Container(
//             width: double.infinity,
//             padding: const EdgeInsets.all(AppSpacing.lg),
//             decoration: BoxDecoration(
//               color: context.colors.primaryContainer.withAlpha(77),
//               border: Border(
//                 bottom: BorderSide(color: context.colors.borderLight),
//               ),
//             ),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceAround,
//               children: [
//                 _buildStatItem(
//                   '${passwords.length}',
//                   strings.totalPasswords,
//                   Icons.lock_outline,
//                   context.colors.primary,
//                 ),
//                 Container(
//                   width: 1.0,
//                   height: 40.0,
//                   color: context.colors.borderLight,
//                 ),
//                 _buildStatItem(
//                   '$_weakCount',
//                   strings.weakPasswordsCount,
//                   Icons.warning,
//                   _weakCount > 0
//                       ? context.colors.error
//                       : context.colors.success,
//                 ),
//               ],
//             ),
//           ),
//           Expanded(
//             child: passwords.isEmpty
//                 ? Center(
//                     child: Column(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         Icon(
//                           Icons.shield_outlined,
//                           size: AppIconSize.xl * 2,
//                           color: context.colors.iconDisabled,
//                         ),
//                         const SizedBox(height: AppSpacing.lg),
//                         Text(
//                           strings.emptyList,
//                           style: AppTextStyles.body.copyWith(
//                             color: context.colors.textSecondary,
//                           ),
//                         ),
//                       ],
//                     ),
//                   )
//                 : ListView.separated(
//                     itemCount: passwords.length,
//                     itemBuilder: (context, index) {
//                       final item = passwords[index];
//                       final result = PasswordSecurityChecker.check(
//                         item.password,
//                       );
//                       final text = _getTextFromResult(strings, result);
//                       return Card(
//                         margin: const EdgeInsets.symmetric(
//                           horizontal: AppSpacing.lg,
//                           vertical: AppSpacing.sm,
//                         ),
//                         child: ListTile(
//                           contentPadding: const EdgeInsets.all(AppSpacing.lg),
//                           leading: CircleAvatar(
//                             backgroundColor: result.color.withAlpha(26),
//                             child: Icon(
//                               _getStrengthIcon(result.progress),
//                               color: result.color,
//                               size: AppIconSize.lg,
//                             ),
//                           ),
//                           title: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Text(
//                                 StringsMasker.hideWithMask(item.login),
//                                 style: AppTextStyles.body.copyWith(
//                                   fontWeight: FontWeight.w600,
//                                 ),
//                               ),
//                               const SizedBox(height: AppSpacing.xs),
//                               Text(
//                                 '(${item.url})',
//                                 style: AppTextStyles.caption.copyWith(
//                                   color: context.colors.textSecondary,
//                                 ),
//                               ),
//                             ],
//                           ),
//                           subtitle: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               const SizedBox(height: AppSpacing.md),
//                               LinearProgressIndicator(
//                                 value: result.progress,
//                                 backgroundColor:
//                                     context.colors.progressBackground,
//                                 valueColor: AlwaysStoppedAnimation(
//                                   result.color,
//                                 ),
//                                 minHeight: 6,
//                                 borderRadius: BorderRadius.circular(
//                                   AppRadius.sm,
//                                 ),
//                               ),
//                               const SizedBox(height: AppSpacing.sm),
//                               Text(
//                                 text,
//                                 style: AppTextStyles.caption.copyWith(
//                                   color: result.color,
//                                 ),
//                                 maxLines: 2,
//                                 overflow: TextOverflow.ellipsis,
//                               ),
//                             ],
//                           ),
//                           onTap: () async {
//                             final edited = await Navigator.push<PasswordItem>(
//                               context,
//                               MaterialPageRoute(
//                                 builder: (context) =>
//                                     EditPasswordScreen(item: item),
//                               ),
//                             );
//                             if (edited != null) {
//                               if (!await repository.update(edited) &&
//                                   context.mounted) {
//                                 SnackBarProvider.showWarning(
//                                   context,
//                                   strings.updatePasswordError(edited.id),
//                                 );
//                               } else {
//                                 setState(() {});
//                               }
//                             }
//                           },
//                         ),
//                       );
//                     },
//                     separatorBuilder: (_, _) =>
//                         const SizedBox(height: AppSpacing.xs),
//                   ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildStatItem(
//     String value,
//     String label,
//     IconData icon,
//     Color color,
//   ) {
//     return Column(
//       children: [
//         Icon(icon, size: AppIconSize.xl, color: color),
//         const SizedBox(height: AppSpacing.sm),
//         Text(
//           value,
//           style: AppTextStyles.heading2.copyWith(
//             fontWeight: FontWeight.bold,
//             color: color,
//           ),
//         ),
//         Text(
//           label,
//           style: AppTextStyles.caption.copyWith(
//             color: context.colors.textPrimary,
//           ),
//           textAlign: TextAlign.center,
//         ),
//       ],
//     );
//   }

//   IconData _getStrengthIcon(double progress) {
//     if (progress >= 0.8) return Icons.shield;
//     if (progress >= 0.5) return Icons.shield_outlined;
//     return Icons.warning;
//   }

//   String _getTextFromResult(AppLocalizations strings, SecurityData data) {
//     final tips = data.tips(strings);
//     if (tips.isEmpty) return strings.veryStrongLevelText;
//     return tips.join(Platform.lineTerminator);
//   }
// }
