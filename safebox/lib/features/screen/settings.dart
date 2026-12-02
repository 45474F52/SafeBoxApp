// import 'package:safebox/core/di/injection.dart';
// import 'package:safebox/domain/repositories/passwords_repository.dart';
// import 'package:safebox/domain/repositories/bank_cards_repository.dart';
// import 'package:encrypt/encrypt.dart' as encrypt;
// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:provider/provider.dart';
// import 'package:safebox/app/theme/accent_color.dart';
// import 'package:safebox/app/theme/accent_color_provider.dart';
// import 'package:safebox/app/theme/app_colors.dart';
// import 'package:safebox/core/utils/platform_extensions.dart';
// import 'package:safebox/data/sync/engine/synchronizer.dart';
// import 'package:safebox/models/exceptions/biometrics_exception.dart';
// import 'package:safebox/features/screen/recover/digital_legacy_setup_screen.dart';
// import 'package:safebox/features/screen/recover/setup_backup_screen.dart';
// import 'package:safebox/features/screen/export_import/export_screen.dart';
// import 'package:safebox/features/screen/export_import/import_screen.dart';
// import 'package:safebox/features/screen/splash_screen.dart';
// import 'package:safebox/services/app_values.dart';
// import 'package:safebox/services/auth/biometric_auth.dart';
// import 'package:safebox/services/global_keybindings_handler.dart';
// import 'package:safebox/services/recover/digital_legacy_service.dart';
// import 'package:safebox/services/reset_service.dart';
// import 'package:safebox/services/session_manager.dart';
// import 'package:url_launcher/url_launcher.dart';
// import 'package:safebox/models/settings/lock_option.dart';
// import 'package:safebox/shared/custom_controls/settings/info_setting.dart';
// import 'package:safebox/shared/custom_controls/settings/button_setting.dart';
// import 'package:safebox/shared/custom_controls/settings/settings_group.dart';
// import 'package:safebox/shared/custom_controls/settings/boolean_setting.dart';
// import 'package:safebox/shared/custom_controls/settings/iterable_setting.dart';
// import 'package:safebox/app/l10n/app_localizations.dart';
// import 'package:safebox/app/l10n/app_locales.dart';
// import 'package:safebox/app/l10n/locale_provider.dart';
// import 'package:safebox/app/l10n/app_localizations.dart';
// import 'package:safebox/features/screen/sync/sync_screen.dart';
// import 'package:safebox/app/settings/app_settings.dart';
// import 'package:safebox/app/theme/theme_provider.dart';
// import 'package:safebox/core/utils/locale_helper.dart';
// import 'package:safebox/core/utils/snackbar_provider.dart';
// import 'package:safebox/core/security/secure_key_manager.dart';

// class SettingsTab extends StatefulWidget {
//   final encrypt.Key secret;

//   const SettingsTab({super.key, required this.secret});

//   @override
//   State<SettingsTab> createState() => _SettingsTabState();
// }

// class _SettingsTabState extends State<SettingsTab>
//     with AutomaticKeepAliveClientMixin {
//   static final List<LockOption> _lockOptions = [
//     if (kDebugMode) LockOption.fromMinutes(1),
//     LockOption.fromMinutes(5),
//     LockOption.fromMinutes(25),
//     LockOption.fromMinutes(60),
//   ];

//   late LocaleProvider _localeProvider;
//   late ThemeProvider _themeProvider;
//   late AccentColorProvider _accentColorProvider;

//   late Future<List> _futures;
//   bool _initialized = false;

//   @override
//   bool get wantKeepAlive => true;

//   void _initData() {
//     final strings = AppLocalizations.of(context);
//     _futures = Future.wait([
//       _checkBiometricsSupport(strings),
//       DigitalLegacyService.hasEmergencyAccess(),
//     ]);
//     _initialized = true;
//   }

//   @override
//   void didChangeDependencies() {
//     super.didChangeDependencies();

//     _localeProvider = Provider.of<LocaleProvider>(context, listen: false);
//     _themeProvider = Provider.of<ThemeProvider>(context, listen: false);
//     _accentColorProvider = Provider.of<AccentColorProvider>(
//       context,
//       listen: false,
//     );

//     if (!_initialized) {
//       _initData();
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     super.build(context);

//     final strings = AppLocalizations.of(context);

//     final session = context.watch<SessionManager>();

//     final pRepo = getIt<PasswordsRepository>();
//     final cRepo = getIt<BankCardsRepository>();
//     final sync = session.synchronizer;

//     return FutureBuilder(
//       future: _futures,
//       builder: (context, snapshot) {
//         if (snapshot.connectionState == ConnectionState.waiting) {
//           return _buildSkeleton(strings);
//         }

//         if (snapshot.hasError) {
//           return Center(
//             child: Text(strings.errorMsg(snapshot.error.toString())),
//           );
//         }

//         final notSupportedReason = snapshot.requireData.first as String?;
//         final hasEmergencyAccess = snapshot.requireData.last as bool;

//         return Scaffold(
//           appBar: AppBar(title: Text(strings.settingsTab)),
//           body: ListView(
//             padding: const EdgeInsets.all(16.0),
//             children: [
//               _buildSafetyGroup(
//                 strings,
//                 notSupportedReason,
//                 hasEmergencyAccess,
//               ),
//               const SizedBox(height: 16.0),
//               _buildStorageGroup(strings, sync, pRepo, cRepo),
//               const SizedBox(height: 16.0),
//               _buildPersonalizationGroup(strings),
//               const SizedBox(height: 16.0),
//               _buildNotificationsGroup(strings),
//               const SizedBox(height: 16.0),
//               _buildAboutGroup(strings),
//             ],
//           ),
//         );
//       },
//     );
//   }

//   Widget _buildSafetyGroup(
//     AppLocalizations strings,
//     String? notSupportedReason,
//     bool hasEmergencyAccess,
//   ) {
//     return SettingsGroup(
//       titleIcon: const Icon(Icons.shield),
//       titleText: strings.safety,
//       children: [
//         BooleanSetting(
//           title: strings.biometrics,
//           subtitle: strings.biometricsUnlock,
//           value: AppSettings.biometricsEnabled.cached,
//           onInteract: (value) async {
//             if (value == true) {
//               final success = await SecureKeyManager.setupBiometrics();
//               if (success && mounted) {
//                 await AppSettings.biometricsEnabled.set(true);
//                 setState(() {});
//               }
//             } else if (value == false) {
//               await SecureKeyManager.removeBiometrics();
//               await AppSettings.biometricsEnabled.set(false);
//               if (mounted) setState(() {});
//             }
//           },
//           enabled: notSupportedReason == null,
//           disableTitle: strings.disabledWidgetBiometricsText,
//           disableReason: notSupportedReason,
//         ),
//         BooleanSetting(
//           title: strings.autolock,
//           subtitle: strings.idleBlock,
//           value: AppSettings.autolockEnabled.cached,
//           onInteract: (value) async {
//             await AppSettings.autolockEnabled.set(value!);
//             if (mounted) setState(() {});
//           },
//         ),
//         if (AppSettings.autolockEnabled.cached)
//           IterableSetting<LockOption>(
//             title: strings.timeBeforeBlocking,
//             padding: const EdgeInsets.only(left: 24.0, top: 8.0, bottom: 8.0),
//             identifier: _lockOptions.first.minutes,
//             initialValue: LockOption.parse(AppSettings.autolockTime.cached),
//             items: _lockOptions,
//             getItemAlias: (item) => '${item.minutes} ${strings.minutesPrefix}',
//             onInteract: (value) async {
//               if (value != null) {
//                 await AppSettings.autolockTime.set(value.minutes);
//                 if (mounted) setState(() {});
//               }
//             },
//           ),
//         if (AppSettings.autolockEnabled.cached && PlatformExtensions.isMobile)
//           BooleanSetting(
//             title: strings.lockSession,
//             subtitle: strings.lockSessionDescription,
//             value: AppSettings.deactivateSession.cached,
//             onInteract: (value) async {
//               await AppSettings.deactivateSession.set(value!);
//               if (mounted) setState(() {});
//             },
//           ),
//         BooleanSetting(
//           title: strings.secureKeyboardTitle,
//           subtitle: strings.secureKeyboardSubtitle,
//           value: AppSettings.useSecureKeyboard.cached,
//           onInteract: (value) async {
//             await AppSettings.useSecureKeyboard.set(value!);
//             if (mounted) setState(() {});
//           },
//         ),
//         BooleanSetting(
//           title: strings.allowScreenshots,
//           subtitle: strings.allowScreenshotsDescription,
//           value: AppSettings.allowScreenshots.cached,
//           onInteract: (value) async {
//             await AppSettings.allowScreenshots.set(value!);
//             if (mounted) setState(() {});
//           },
//         ),
//         BooleanSetting(
//           title: strings.autoclearClipboard,
//           subtitle: strings.autoclearClipboardDescription,
//           value: AppSettings.autoclearClipboard.cached,
//           onInteract: (value) async {
//             await AppSettings.autoclearClipboard.set(value!);
//             if (mounted) setState(() {});
//           },
//         ),
//         if (AppSettings.autoclearClipboard.cached)
//           IterableSetting<int>(
//             title: strings.autoclearDelay,
//             initialValue: AppSettings.clearDelay.cached,
//             identifier: AppSettings.clearDelay.cached.toString(),
//             getItemAlias: (item) => '$item ${strings.minutesPrefix}',
//             padding: const EdgeInsets.only(left: 24.0, top: 8.0, bottom: 8.0),
//             items: <int>[2, 5, 10, 30, 60],
//             onInteract: (value) async {
//               if (value != null) {
//                 await AppSettings.clearDelay.set(value);
//                 if (mounted) setState(() {});
//               }
//             },
//           ),
//         ButtonSetting(
//           title: strings.backup,
//           trailingIcon: const Icon(Icons.backup_table),
//           onInteract: (_) => Navigator.push(
//             context,
//             MaterialPageRoute(builder: (context) => const SetupBackupScreen()),
//           ),
//         ),
//         ButtonSetting(
//           title: strings.digitalLegacy,
//           subtitle: strings.digitalLegacyDescription,
//           trailingIcon: const Icon(Icons.family_restroom),
//           onInteract: (_) {
//             Navigator.push(
//               context,
//               MaterialPageRoute(
//                 builder: (context) =>
//                     DigitalLegacySetupScreen(masterKey: widget.secret),
//               ),
//             );
//           },
//         ),
//         ButtonSetting(
//           visible: hasEmergencyAccess,
//           title: strings.disableEmergencyAccess,
//           titleStyle: TextStyle(color: context.colors.textError),
//           trailingIcon: Icon(
//             Icons.delete_forever,
//             color: context.colors.iconError,
//           ),
//           onInteract: (_) async {
//             final confirmed = await showDialog<bool>(
//               context: context,
//               builder: (context) => AlertDialog(
//                 title: Text(strings.disableEmergencyAccess),
//                 content: Text(strings.disableEmergencyAccessConfirm),
//                 actions: [
//                   TextButton(
//                     onPressed: () => Navigator.pop(context, false),
//                     child: Text(strings.cancel),
//                   ),
//                   ElevatedButton(
//                     onPressed: () => Navigator.pop(context, true),
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: context.colors.errorContainer,
//                     ),
//                     child: Text(
//                       strings.disable,
//                       style: TextStyle(
//                         color: context.colors.textOnErrorContainer,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             );

//             if (confirmed == true) {
//               await DigitalLegacyService.disableEmergencyAccess();
//               if (mounted) {
//                 setState(() {});
//                 SnackBarProvider.showInfo(
//                   context,
//                   strings.emergencyAccessDisabled,
//                 );
//               }
//             }
//           },
//         ),
//       ],
//     );
//   }

//   Widget _buildStorageGroup(
//     AppLocalizations strings,
//     Synchronizer sync,
//     PasswordsRepository pRepo,
//     BankCardsRepository cRepo,
//   ) {
//     return SettingsGroup(
//       titleIcon: const Icon(Icons.storage),
//       titleText: strings.storage,
//       children: [
//         ButtonSetting(
//           title: strings.synchronization,
//           subtitle: strings.forceSync,
//           trailingIcon: const Icon(Icons.sync_alt),
//           onInteract: (_) => Navigator.push(
//             context,
//             MaterialPageRoute(
//               builder: (context) => SyncScreen(synchronizer: sync),
//             ),
//           ),
//         ),
//         ButtonSetting(
//           title: strings.exportData,
//           trailingIcon: const Icon(Icons.import_export),
//           onInteract: (_) => Navigator.push(
//             context,
//             MaterialPageRoute(builder: (context) => const ExportScreen()),
//           ),
//         ),
//         ButtonSetting(
//           title: strings.importData,
//           trailingIcon: const Icon(Icons.import_export),
//           onInteract: (_) => Navigator.push(
//             context,
//             MaterialPageRoute(builder: (context) => const ImportScreen()),
//           ),
//         ),
//         ButtonSetting(
//           title: strings.clearData,
//           titleStyle: TextStyle(color: context.colors.textError),
//           trailingIcon: Icon(Icons.delete, color: context.colors.iconError),
//           onInteract: (value) => _onClearData(),
//         ),
//       ],
//     );
//   }

//   Widget _buildPersonalizationGroup(AppLocalizations strings) {
//     return SettingsGroup(
//       titleIcon: const Icon(Icons.color_lens),
//       titleText: strings.personalizationSettings,
//       children: [
//         IterableSetting<Locale>(
//           title: strings.languageSettings,
//           padding: const EdgeInsets.only(left: 24.0, top: 8.0, bottom: 8.0),
//           initialValue: _localeProvider.locale,
//           identifier: _localeProvider.locale.languageName,
//           onInteract: (value) {
//             if (value != null) {
//               _localeProvider.locale = value;
//             }
//           },
//           getItemAlias: (item) => item.languageName,
//           items: AppLocales.all,
//         ),
//         IterableSetting<ThemeMode>(
//           title: strings.themeSettings,
//           padding: const EdgeInsets.only(left: 24.0, top: 8.0, bottom: 8.0),
//           initialValue: _themeProvider.theme,
//           identifier: _themeProvider.getName(strings, _themeProvider.theme),
//           onInteract: (value) {
//             if (value != null) {
//               _themeProvider.theme = value;
//             }
//           },
//           getItemAlias: (item) => _themeProvider.getName(strings, item),
//           items: ThemeMode.values,
//         ),
//         Padding(
//           padding: const EdgeInsets.only(left: 24.0, top: 16.0, bottom: 8.0),
//           child: Wrap(
//             spacing: 16.0,
//             runSpacing: 16.0,
//             children: AppAccentColor.values.map((item) {
//               final isSelected = _accentColorProvider.accentColor == item;

//               return GestureDetector(
//                 onTap: () {
//                   _accentColorProvider.accentColor = item;
//                 },
//                 child: AnimatedContainer(
//                   duration: const Duration(milliseconds: 200),
//                   padding: EdgeInsets.all(isSelected ? 3.0 : 0.0),
//                   decoration: BoxDecoration(
//                     shape: BoxShape.circle,
//                     border: isSelected
//                         ? Border.all(color: context.colors.primary, width: 2.5)
//                         : null,
//                   ),
//                   child: Container(
//                     width: 40.0,
//                     height: 40.0,
//                     decoration: BoxDecoration(
//                       color: item.color,
//                       shape: BoxShape.circle,
//                       boxShadow: [
//                         BoxShadow(
//                           color: item.color.withAlpha(77),
//                           blurRadius: 8.0,
//                           offset: const Offset(0.0, 4.0),
//                         ),
//                       ],
//                     ),
//                     child: isSelected
//                         ? Icon(
//                             Icons.check,
//                             color: context.colors.iconOnPrimary,
//                             size: 20.0,
//                           )
//                         : null,
//                   ),
//                 ),
//               );
//             }).toList(),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildNotificationsGroup(AppLocalizations strings) {
//     return SettingsGroup(
//       titleIcon: const Icon(Icons.notifications),
//       titleText: strings.notificationsSettingsTitle,
//       children: [
//         BooleanSetting(
//           title: strings.notificationsSettingsTitle,
//           subtitle: strings.notificationsSettingsEnable,
//           value: AppSettings.notificationsEnabled.cached,
//           onInteract: (value) async {
//             await AppSettings.notificationsEnabled.set(value!);
//             if (mounted) setState(() {});
//           },
//         ),
//       ],
//     );
//   }

//   Widget _buildAboutGroup(AppLocalizations strings) {
//     return SettingsGroup(
//       titleIcon: const Icon(Icons.info),
//       titleText: strings.aboutApp,
//       bottomPadding: 0.0,
//       children: [
//         ButtonSetting(
//           title: strings.appLogs,
//           subtitle: strings.openAppLogs,
//           trailingIcon: const Icon(Icons.description),
//           onInteract: (_) => GlobalKeybindingsHandler.showDebugOverlay(),
//         ),
//         InfoSetting(
//           title: strings.version,
//           subtitle: 'SafeBox ${AppGlobals.version}',
//           onInteract: (_) {},
//         ),
//         InfoSetting(
//           title: strings.developer,
//           subtitle: 'Diego',
//           onInteract: (_) {},
//         ),
//         InfoSetting(
//           title: strings.license,
//           subtitle: 'MIT',
//           onInteract: (_) async {
//             final url = Uri.parse('');
//             try {
//               await launchUrl(url);
//             } on PlatformException catch (e) {
//               if (mounted) {
//                 SnackBarProvider.showError(context, e);
//               }
//             }
//           },
//         ),
//       ],
//     );
//   }

//   // Скелетон для лучшего UX вместо крутилки на весь экран
//   Widget _buildSkeleton(AppLocalizations strings) {
//     return ListView(
//       padding: const EdgeInsets.all(16.0),
//       children: [
//         Text(
//           strings.appSettingsTitle,
//           style: const TextStyle(fontSize: 22.0, fontWeight: FontWeight.bold),
//         ),
//         const SizedBox(height: 24.0),
//         ...List.generate(
//           5,
//           (index) => Padding(
//             padding: const EdgeInsets.only(bottom: 16.0),
//             child: Container(
//               height: 60.0,
//               decoration: BoxDecoration(
//                 color: Colors.grey.withAlpha(25),
//                 borderRadius: BorderRadius.circular(12.0),
//               ),
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   Future<String?> _checkBiometricsSupport(AppLocalizations strings) async {
//     try {
//       final auth = BiometricAuth(strings);
//       await auth.isBiometricsAvailable();
//     } on BiometricsException catch (e) {
//       return e.toString();
//     } on MissingPluginException {
//       return strings.biometricsPluginNotSupportedWarning;
//     } catch (e) {
//       return e.toString();
//     }
//     return null;
//   }

//   Future<void> _onClearData() async {
//     final confirmed = await showDialog<bool>(
//       context: context,
//       builder: (context) {
//         final strings = AppLocalizations.of(context);

//         return AlertDialog(
//           title: Text(strings.clearAllQuestion),
//           content: Text(strings.clearAllQuestionDescription),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.pop(context, false),
//               child: Text(strings.cancel),
//             ),
//             TextButton(
//               onPressed: () => Navigator.pop(context, true),
//               style: TextButton.styleFrom(
//                 foregroundColor: context.colors.textError,
//               ),
//               child: Text(strings.clearAllData),
//             ),
//           ],
//         );
//       },
//     );

//     if (confirmed != true) return;

//     if (mounted) {
//       showDialog(
//         context: context,
//         barrierDismissible: false,
//         builder: (context) => const Center(child: CircularProgressIndicator()),
//       );
//     }

//     try {
//       await ResetService.resetAllData();

//       if (mounted) {
//         Navigator.pop(context);

//         final strings = AppLocalizations.of(context);

//         SnackBarProvider.showInfo(context, strings.allDataCleared);

//         await _restartApp(context);
//       }
//     } catch (e) {
//       if (mounted) {
//         Navigator.pop(context);
//         SnackBarProvider.showError(context, e);
//       }
//     }
//   }

//   Future<void> _restartApp(BuildContext context) async {
//     Navigator.of(context).pushAndRemoveUntil(
//       MaterialPageRoute(builder: (context) => const SplashScreen()),
//       (route) => false,
//     );
//   }
// }
