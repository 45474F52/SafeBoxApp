// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:mobile_scanner/mobile_scanner.dart';
// import 'package:safebox/app/theme/app_colors.dart';
// import 'package:safebox/presentation/common/widgets/app_card.dart';
// import 'package:safebox/services/clipboard_service.dart';
// import 'package:safebox/shared/custom_controls/empty_list_info.dart';
// import 'package:safebox/app/l10n/app_localizations.dart';
// import 'package:safebox/app/l10n/app_localizations.dart';
// import 'package:safebox/models/otp_account.dart';
// import 'package:safebox/core/utils/platform_extensions.dart';
// import 'package:safebox/core/utils/snackbar_provider.dart';
// import 'package:safebox/services/otp/two_factor_auth_codes_generator.dart';
// import 'package:safebox/presentation/features/otp/bloc/otp_bloc.dart';
// import 'package:safebox/presentation/theme/design_tokens.dart';

// final class OtpManagerScreen extends StatefulWidget {
//   const OtpManagerScreen({super.key});
//   @override
//   State<StatefulWidget> createState() => _OtpManagerScreenState();
// }

// final class _OtpManagerScreenState extends State<OtpManagerScreen> {
//   @override
//   void initState() {
//     super.initState();
//     context.read<OtpBloc>().add(const LoadOtpAccountsRequested());
//   }

//   @override
//   Widget build(BuildContext context) {
//     final strings = AppLocalizations.of(context);
//     final bloc = context.read<OtpBloc>();

//     return BlocBuilder<OtpBloc, OtpState>(
//       builder: (context, state) {
//         if (state is OtpLoading) {
//           return const Scaffold(
//             body: Center(child: CircularProgressIndicator()),
//           );
//         }
//         if (state is OtpError) {
//           return Scaffold(
//             body: Center(child: Text('Ошибка: ${state.message}')),
//           );
//         }

//         final accounts = state is OtpLoaded ? state.accounts : <OtpAccount>[];
//         final secondsLeft = state is OtpLoaded ? state.secondsLeft : 30;
//         final progress = state is OtpLoaded ? state.progress : 1.0;

//         return Scaffold(
//           appBar: AppBar(
//             actions: [
//               if (PlatformExtensions.isMobile)
//                 IconButton(
//                   icon: const Icon(Icons.qr_code_scanner),
//                   onPressed: () => _scanQR(bloc, strings),
//                 ),
//             ],
//           ),
//           floatingActionButton: FloatingActionButton(
//             onPressed: () => _manualInput(bloc, strings),
//             child: const Icon(Icons.add),
//           ),
//           body: accounts.isEmpty
//               ? EmptyListInfo(
//                   title: strings.emptyList,
//                   description: strings.emptyOtpAccounts,
//                   icon: Icons.no_accounts,
//                 )
//               : RefreshIndicator(
//                   onRefresh: () async {
//                     bloc.add(const LoadOtpAccountsRequested());
//                   },
//                   child: ListView.separated(
//                     padding: const EdgeInsets.all(AppSpacing.lg),
//                     itemCount: accounts.length,
//                     separatorBuilder: (_, _) =>
//                         const SizedBox(height: AppSpacing.md),
//                     itemBuilder: (context, index) {
//                       return _buildAccountCard(
//                         strings,
//                         accounts[index],
//                         index,
//                         secondsLeft,
//                         progress,
//                         bloc,
//                       );
//                     },
//                   ),
//                 ),
//         );
//       },
//     );
//   }

//   Widget _buildAccountCard(
//     AppLocalizations strings,
//     OtpAccount account,
//     int index,
//     int secondsLeft,
//     double progress,
//     OtpBloc bloc,
//   ) {
//     final code = TwoFACodesGenerator.generateTOTP(account.secret);
//     if (code == null || code.isEmpty || code.length < 6) {
//       return Card(
//         color: context.colors.errorContainer,
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(AppRadius.lg),
//         ),
//         child: Padding(
//           padding: const EdgeInsets.all(AppSpacing.xl),
//           child: Column(
//             children: [
//               Icon(
//                 Icons.error,
//                 size: AppIconSize.xl * 1.5,
//                 color: context.colors.iconError,
//               ),
//               const SizedBox(height: AppSpacing.md),
//               Text(
//                 strings.emptyAccountError,
//                 style: TextStyle(color: context.colors.textOnErrorContainer),
//               ),
//             ],
//           ),
//         ),
//       );
//     }

//     return AppCard(
//       onTap: () async {
//         await ClipboardService.instance.copy(code);
//         if (mounted) {
//           SnackBarProvider.showInfo(context, strings.copyOtpCodeSuccess);
//         }
//       },
//       child: Row(
//         children: [
//           CircleAvatar(
//             backgroundColor: context.colors.primaryContainer,
//             radius: AppSpacing.xl + 4,
//             child: Icon(
//               Icons.shield,
//               color: context.colors.iconOnPrimaryContainer,
//               size: AppIconSize.xl,
//             ),
//           ),
//           const SizedBox(width: AppSpacing.lg),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   account.name,
//                   style: AppTextStyles.body.copyWith(
//                     fontWeight: FontWeight.w600,
//                     color: context.colors.textPrimary,
//                   ),
//                 ),
//                 const SizedBox(height: AppSpacing.xs),
//                 Text(
//                   strings.otpUpdateIn(secondsLeft),
//                   style: AppTextStyles.caption.copyWith(
//                     color: context.colors.textSecondary,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           const SizedBox(width: AppSpacing.lg),
//           Stack(
//             alignment: Alignment.center,
//             children: [
//               SizedBox(
//                 width: 50.0,
//                 height: 50.0,
//                 child: CircularProgressIndicator(
//                   value: 1.0,
//                   strokeWidth: 4.0,
//                   color: context.colors.borderLight,
//                 ),
//               ),
//               SizedBox(
//                 width: 50.0,
//                 height: 50.0,
//                 child: CircularProgressIndicator(
//                   value: progress,
//                   strokeWidth: 4.0,
//                   color: AppColors.getOtpTimerColor(secondsLeft),
//                 ),
//               ),
//               Text(
//                 '$secondsLeft',
//                 style: AppTextStyles.caption.copyWith(
//                   fontWeight: FontWeight.bold,
//                   color: context.colors.textSecondary,
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(width: AppSpacing.md),
//           IconButton(
//             icon: Icon(
//               Icons.delete_outline,
//               color: context.colors.iconError,
//               size: AppIconSize.lg,
//             ),
//             onPressed: () => _confirmDelete(bloc, strings, index, account.name),
//             tooltip: strings.delete,
//           ),
//         ],
//       ),
//     );
//   }

//   void _confirmDelete(
//     OtpBloc bloc,
//     AppLocalizations strings,
//     int index,
//     String accountName,
//   ) {
//     showDialog(
//       context: context,
//       builder: (context) {
//         return AlertDialog(
//           title: Text(strings.deleteOtpAccountQuestion),
//           content: Text(strings.deleteOtpAccountDescription(accountName)),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.pop(context),
//               child: Text(strings.cancel),
//             ),
//             TextButton(
//               onPressed: () {
//                 bloc.add(RemoveOtpAccountRequested(index));
//                 Navigator.pop(context);
//               },
//               child: Text(
//                 strings.delete,
//                 style: TextStyle(color: context.colors.textError),
//               ),
//             ),
//           ],
//         );
//       },
//     );
//   }

//   void _scanQR(OtpBloc bloc, AppLocalizations strings) {
//     showModalBottomSheet(
//       context: context,
//       builder: (context) => MobileScanner(
//         onDetect: (capture) {
//           final raw = capture.barcodes.first.rawValue ?? "";
//           final uri = Uri.parse(raw);
//           final secret = uri.queryParameters['secret'];
//           final issuer = uri.queryParameters['issuer'] ?? "Account";
//           if (secret != null) {
//             bloc.add(
//               AddOtpAccountRequested(OtpAccount(name: issuer, secret: secret)),
//             );
//             Navigator.pop(context);
//           }
//         },
//       ),
//     );
//   }

//   void _manualInput(OtpBloc bloc, AppLocalizations strings) {
//     final nameCtrl = TextEditingController();
//     final secretCtrl = TextEditingController();
//     showDialog(
//       context: context,
//       builder: (context) {
//         return AlertDialog(
//           title: Text(strings.newOtpAccount),
//           content: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               TextField(
//                 controller: nameCtrl,
//                 decoration: InputDecoration(
//                   labelText: strings.otpAccountNameHint,
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(AppRadius.md),
//                   ),
//                 ),
//               ),
//               const SizedBox(height: AppSpacing.md),
//               TextField(
//                 controller: secretCtrl,
//                 decoration: InputDecoration(
//                   labelText: strings.otpAccountKeyHint,
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(AppRadius.md),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.pop(context),
//               child: Text(strings.cancel),
//             ),
//             ElevatedButton(
//               onPressed: () {
//                 if (nameCtrl.text.isNotEmpty && secretCtrl.text.isNotEmpty) {
//                   bloc.add(
//                     AddOtpAccountRequested(
//                       OtpAccount(name: nameCtrl.text, secret: secretCtrl.text),
//                     ),
//                   );
//                   Navigator.pop(context);
//                 }
//               },
//               child: Text(strings.add),
//             ),
//           ],
//         );
//       },
//     );
//   }
// }
