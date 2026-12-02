// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:safebox/app/l10n/app_localizations.dart';
// import 'package:safebox/features/screen/home.dart';
// import 'package:safebox/features/screen/recover/emergency_recovery_screen.dart';
// import 'package:safebox/core/security/secure_key_manager.dart';
// import 'package:safebox/services/session_manager.dart';

// class EmergencyInfoScreen extends StatelessWidget {
//   const EmergencyInfoScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final strings = AppLocalizations.of(context);

//     return Scaffold(
//       appBar: AppBar(
//         title: Text(strings.emergencyAccess),
//         backgroundColor: Colors.red,
//       ),
//       body: Center(
//         child: Padding(
//           padding: const EdgeInsets.all(24),
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               const Icon(Icons.warning_amber, size: 64, color: Colors.orange),
//               const SizedBox(height: 24),
//               Text(
//                 strings.emergencyModeActive,
//                 style: const TextStyle(
//                   fontSize: 24,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//               const SizedBox(height: 16),
//               Text(
//                 strings.emergencyModeDescriptionLong,
//                 textAlign: TextAlign.center,
//               ),
//               const SizedBox(height: 32),
//               ElevatedButton.icon(
//                 onPressed: () {
//                   Navigator.push(
//                     context,
//                     MaterialPageRoute(
//                       builder: (context) => EmergencyRecoveryScreen(
//                         onRecovered: (key) async {
//                           await SecureKeyManager.saveKeyToMemory(key);
//                           if (context.mounted) {
//                             // context
//                             //     .read<SessionManager>()
//                             //     .startSessionWithDataOnly(key);
//                             Navigator.pushReplacement(
//                               context,
//                               MaterialPageRoute(
//                                 builder: (context) =>
//                                     HomeScreen(encryptedKey: key),
//                               ),
//                             );
//                           }
//                         },
//                       ),
//                     ),
//                   );
//                 },
//                 icon: const Icon(Icons.restore),
//                 label: Text(strings.restoreAccessWithShares),
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.red,
//                   minimumSize: const Size(double.infinity, 50),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
