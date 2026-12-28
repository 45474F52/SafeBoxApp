import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ru'),
  ];

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get language;

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'SafeBox'**
  String get appName;

  /// No description provided for @unknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get unknown;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @deleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get deleted;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @discover.
  ///
  /// In en, this message translates to:
  /// **'Discover'**
  String get discover;

  /// No description provided for @stop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stop;

  /// No description provided for @checkAll.
  ///
  /// In en, this message translates to:
  /// **'Check all'**
  String get checkAll;

  /// No description provided for @uncheckAll.
  ///
  /// In en, this message translates to:
  /// **'Uncheck all'**
  String get uncheckAll;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restore;

  /// No description provided for @rollback.
  ///
  /// In en, this message translates to:
  /// **'Rollback'**
  String get rollback;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @disable.
  ///
  /// In en, this message translates to:
  /// **'Disable'**
  String get disable;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @commonContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get commonContinue;

  /// No description provided for @commonDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get commonDone;

  /// No description provided for @selection.
  ///
  /// In en, this message translates to:
  /// **'Selection'**
  String get selection;

  /// Enter selected length
  ///
  /// In en, this message translates to:
  /// **'Selected: {count}'**
  String selectedCount(int count);

  /// No description provided for @minutesPrefix.
  ///
  /// In en, this message translates to:
  /// **'min.'**
  String get minutesPrefix;

  /// No description provided for @secondsPrefix.
  ///
  /// In en, this message translates to:
  /// **'sec.'**
  String get secondsPrefix;

  /// No description provided for @piecesPrefix.
  ///
  /// In en, this message translates to:
  /// **'pcs.'**
  String get piecesPrefix;

  /// Enter error message
  ///
  /// In en, this message translates to:
  /// **'Error: {message}'**
  String errorMsg(String message);

  /// No description provided for @enterValue.
  ///
  /// In en, this message translates to:
  /// **'Enter value'**
  String get enterValue;

  /// Enter unnecessary state
  ///
  /// In en, this message translates to:
  /// **'State \"{state}\" not supported'**
  String notInCaseError(String state);

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter master-password'**
  String get loginTitle;

  /// No description provided for @loginLabel.
  ///
  /// In en, this message translates to:
  /// **'Master-password'**
  String get loginLabel;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signIn;

  /// No description provided for @authReasonText.
  ///
  /// In en, this message translates to:
  /// **'Enter to SafeBox'**
  String get authReasonText;

  /// No description provided for @appInfo.
  ///
  /// In en, this message translates to:
  /// **'SafeBox is a secure storage for your confidential data: passwords, bank details, personal notes and other sensitive information. The application uses strong encryption, ensuring that your data remains inaccessible to outsiders. All information is stored locally on your device, without being transferred to external servers. Access to the content is protected by a master password or biometric authentication (fingerprint or face recognition). SafeBox provides maximum privacy: You are in full control of your data, and its security is backed by modern cryptographic technologies.'**
  String get appInfo;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'SafeBox does not collect or transfer your personal or confidential data to third parties. All information is stored exclusively on your device and encrypted using modern cryptographic algorithms. Access to the data is possible only after entering the master password or passing biometric verification. Deleting an application permanently deletes all the data stored in it. We will notify you of any changes to the privacy policy directly in the app.'**
  String get privacyPolicy;

  /// No description provided for @cannotCheckAuthException.
  ///
  /// In en, this message translates to:
  /// **'Device does not support biometrics verification'**
  String get cannotCheckAuthException;

  /// No description provided for @biometricsNotSupportedInDeviceException.
  ///
  /// In en, this message translates to:
  /// **'Device does not support credential switching'**
  String get biometricsNotSupportedInDeviceException;

  /// No description provided for @chekcBiometricsNotSetsException.
  ///
  /// In en, this message translates to:
  /// **'Biometrics verification is not configured on the device'**
  String get chekcBiometricsNotSetsException;

  /// No description provided for @attempsErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'Too many failed attempts'**
  String get attempsErrorMessage;

  /// No description provided for @notAuthenticatedMessage.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t confirm identity'**
  String get notAuthenticatedMessage;

  /// Enter lockout duration
  ///
  /// In en, this message translates to:
  /// **'Access is blocked for {message}'**
  String lockoutMessage(String message);

  /// No description provided for @invalidPasswordError.
  ///
  /// In en, this message translates to:
  /// **'Invalid master password'**
  String get invalidPasswordError;

  /// No description provided for @enterPasswordMsg.
  ///
  /// In en, this message translates to:
  /// **'Enter the master password to access the data'**
  String get enterPasswordMsg;

  /// No description provided for @createPasswordMsg.
  ///
  /// In en, this message translates to:
  /// **'Create a master password. Don\'t forget him!'**
  String get createPasswordMsg;

  /// No description provided for @biometricsPluginNotSupportedWarning.
  ///
  /// In en, this message translates to:
  /// **'Biometrics are unavailable'**
  String get biometricsPluginNotSupportedWarning;

  /// No description provided for @disabledWidgetBiometricsText.
  ///
  /// In en, this message translates to:
  /// **'Not supported'**
  String get disabledWidgetBiometricsText;

  /// No description provided for @disabledWidgetBiometricsInfo.
  ///
  /// In en, this message translates to:
  /// **'In-app biometric authentication is not supported by the operating system.'**
  String get disabledWidgetBiometricsInfo;

  /// No description provided for @loadingMsg.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loadingMsg;

  /// No description provided for @initMsg.
  ///
  /// In en, this message translates to:
  /// **'Initialization...'**
  String get initMsg;

  /// No description provided for @initError.
  ///
  /// In en, this message translates to:
  /// **'Initialization error'**
  String get initError;

  /// No description provided for @passwordsTab.
  ///
  /// In en, this message translates to:
  /// **'Passwords'**
  String get passwordsTab;

  /// No description provided for @bankCardsTab.
  ///
  /// In en, this message translates to:
  /// **'Bank cards'**
  String get bankCardsTab;

  /// No description provided for @generatorTab.
  ///
  /// In en, this message translates to:
  /// **'Generator'**
  String get generatorTab;

  /// No description provided for @settingsTab.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTab;

  /// No description provided for @othersCategory.
  ///
  /// In en, this message translates to:
  /// **'Others'**
  String get othersCategory;

  /// No description provided for @removeQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete?'**
  String get removeQuestion;

  /// Enter url
  ///
  /// In en, this message translates to:
  /// **'Delete password for {url}?'**
  String removePasswordQuestion(String url);

  /// Enter card number
  ///
  /// In en, this message translates to:
  /// **'Delete card {number}?'**
  String removeBankCardQuestion(String number);

  /// No description provided for @cardNumber.
  ///
  /// In en, this message translates to:
  /// **'Card number'**
  String get cardNumber;

  /// No description provided for @expirationDate.
  ///
  /// In en, this message translates to:
  /// **'Expiration date'**
  String get expirationDate;

  /// No description provided for @ownerName.
  ///
  /// In en, this message translates to:
  /// **'Owner\'s name'**
  String get ownerName;

  /// No description provided for @cardName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get cardName;

  /// No description provided for @cardDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get cardDescription;

  /// No description provided for @filters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filters;

  /// No description provided for @showAll.
  ///
  /// In en, this message translates to:
  /// **'Show all'**
  String get showAll;

  /// No description provided for @enterSearchQuery.
  ///
  /// In en, this message translates to:
  /// **'Enter search query'**
  String get enterSearchQuery;

  /// No description provided for @passwordCopied.
  ///
  /// In en, this message translates to:
  /// **'Password has been copied'**
  String get passwordCopied;

  /// No description provided for @generatorTabTitle.
  ///
  /// In en, this message translates to:
  /// **'Passwords generator'**
  String get generatorTabTitle;

  /// No description provided for @passwordLength.
  ///
  /// In en, this message translates to:
  /// **'Password length:'**
  String get passwordLength;

  /// No description provided for @uppercase.
  ///
  /// In en, this message translates to:
  /// **'Uppercase'**
  String get uppercase;

  /// No description provided for @lowercase.
  ///
  /// In en, this message translates to:
  /// **'Lowercase'**
  String get lowercase;

  /// No description provided for @numbers.
  ///
  /// In en, this message translates to:
  /// **'Numbers'**
  String get numbers;

  /// No description provided for @symbols.
  ///
  /// In en, this message translates to:
  /// **'Sybmols'**
  String get symbols;

  /// No description provided for @excludeAmbigious.
  ///
  /// In en, this message translates to:
  /// **'Exclude ambigious (0,O,l,1)'**
  String get excludeAmbigious;

  /// No description provided for @generate.
  ///
  /// In en, this message translates to:
  /// **'Generate'**
  String get generate;

  /// No description provided for @generatedPassword.
  ///
  /// In en, this message translates to:
  /// **'Generated password:'**
  String get generatedPassword;

  /// No description provided for @passphraseGenTitle.
  ///
  /// In en, this message translates to:
  /// **'Password phrase generator'**
  String get passphraseGenTitle;

  /// No description provided for @passphraseCopied.
  ///
  /// In en, this message translates to:
  /// **'Password phrase has been copied'**
  String get passphraseCopied;

  /// No description provided for @wordsCount.
  ///
  /// In en, this message translates to:
  /// **'Words count:'**
  String get wordsCount;

  /// No description provided for @addYourWord.
  ///
  /// In en, this message translates to:
  /// **'Add your word'**
  String get addYourWord;

  /// No description provided for @yourWords.
  ///
  /// In en, this message translates to:
  /// **'Your words:'**
  String get yourWords;

  /// No description provided for @passphraseDelimiter.
  ///
  /// In en, this message translates to:
  /// **'Delimiter'**
  String get passphraseDelimiter;

  /// No description provided for @generatedPassphrase.
  ///
  /// In en, this message translates to:
  /// **'Generated password phrase:'**
  String get generatedPassphrase;

  /// No description provided for @appSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'App settings'**
  String get appSettingsTitle;

  /// No description provided for @safety.
  ///
  /// In en, this message translates to:
  /// **'Safety'**
  String get safety;

  /// No description provided for @biometrics.
  ///
  /// In en, this message translates to:
  /// **'Biometrics'**
  String get biometrics;

  /// No description provided for @biometricsUnlock.
  ///
  /// In en, this message translates to:
  /// **'Face or fingerprint unlock'**
  String get biometricsUnlock;

  /// No description provided for @autolock.
  ///
  /// In en, this message translates to:
  /// **'Autolock'**
  String get autolock;

  /// No description provided for @idleBlock.
  ///
  /// In en, this message translates to:
  /// **'Block application when idle'**
  String get idleBlock;

  /// No description provided for @timeBeforeBlocking.
  ///
  /// In en, this message translates to:
  /// **'Time before blocking'**
  String get timeBeforeBlocking;

  /// No description provided for @lockSession.
  ///
  /// In en, this message translates to:
  /// **'Lock session'**
  String get lockSession;

  /// No description provided for @lockSessionDescription.
  ///
  /// In en, this message translates to:
  /// **'Lock session immediately when app is minimized'**
  String get lockSessionDescription;

  /// No description provided for @storage.
  ///
  /// In en, this message translates to:
  /// **'Storage'**
  String get storage;

  /// No description provided for @synchronization.
  ///
  /// In en, this message translates to:
  /// **'Synchronization'**
  String get synchronization;

  /// No description provided for @forceSync.
  ///
  /// In en, this message translates to:
  /// **'Force synchronization of passwords'**
  String get forceSync;

  /// No description provided for @exportImport.
  ///
  /// In en, this message translates to:
  /// **'Export/Import'**
  String get exportImport;

  /// No description provided for @clearData.
  ///
  /// In en, this message translates to:
  /// **'Clear data'**
  String get clearData;

  /// No description provided for @aboutApp.
  ///
  /// In en, this message translates to:
  /// **'About app'**
  String get aboutApp;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get version;

  /// No description provided for @developer.
  ///
  /// In en, this message translates to:
  /// **'Developer'**
  String get developer;

  /// No description provided for @license.
  ///
  /// In en, this message translates to:
  /// **'License'**
  String get license;

  /// No description provided for @clearAllQuestion.
  ///
  /// In en, this message translates to:
  /// **'Clear all?'**
  String get clearAllQuestion;

  /// No description provided for @clearAllQuestionDescription.
  ///
  /// In en, this message translates to:
  /// **'All saved data will be permanently deleted. Are you sure?'**
  String get clearAllQuestionDescription;

  /// No description provided for @allDataCleared.
  ///
  /// In en, this message translates to:
  /// **'All data cleared'**
  String get allDataCleared;

  /// No description provided for @enterPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter password'**
  String get enterPassword;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @emptyFieldError.
  ///
  /// In en, this message translates to:
  /// **'Empty field'**
  String get emptyFieldError;

  /// No description provided for @addTag.
  ///
  /// In en, this message translates to:
  /// **'Add tag'**
  String get addTag;

  /// No description provided for @loginIsRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Login is required'**
  String get loginIsRequiredError;

  /// No description provided for @fileSaved.
  ///
  /// In en, this message translates to:
  /// **'The file was saved successfully'**
  String get fileSaved;

  /// No description provided for @selectFileForImport.
  ///
  /// In en, this message translates to:
  /// **'Select file for import'**
  String get selectFileForImport;

  /// No description provided for @dataImported.
  ///
  /// In en, this message translates to:
  /// **'Data was successfully imported'**
  String get dataImported;

  /// No description provided for @exportPasswords.
  ///
  /// In en, this message translates to:
  /// **'Export passwords'**
  String get exportPasswords;

  /// No description provided for @importPasswords.
  ///
  /// In en, this message translates to:
  /// **'Import passwords'**
  String get importPasswords;

  /// Enter selected file path
  ///
  /// In en, this message translates to:
  /// **'File is selected: {file}'**
  String selectedFileMessage(String file);

  /// No description provided for @securityStatsTitle.
  ///
  /// In en, this message translates to:
  /// **'Password Security Statistics'**
  String get securityStatsTitle;

  /// No description provided for @noDataError.
  ///
  /// In en, this message translates to:
  /// **'No data'**
  String get noDataError;

  /// Enter total count of passwords and count of weak passwords
  ///
  /// In en, this message translates to:
  /// **'Passwords analyzed {totalCount}\nNon-secure passwords: {weakCount}'**
  String statsSummaryMessage(int totalCount, int weakCount);

  /// No description provided for @tipsLength.
  ///
  /// In en, this message translates to:
  /// **'Increase your password length (at least 8-12 characters)'**
  String get tipsLength;

  /// No description provided for @tipsUppercase.
  ///
  /// In en, this message translates to:
  /// **'Add uppercase letters (A-Z)'**
  String get tipsUppercase;

  /// No description provided for @tipsLowercase.
  ///
  /// In en, this message translates to:
  /// **'Add lowercase letters (a-z)'**
  String get tipsLowercase;

  /// No description provided for @tipsNumbers.
  ///
  /// In en, this message translates to:
  /// **'Use at least one digit (0-9)'**
  String get tipsNumbers;

  /// No description provided for @tipsSpecialSymbols.
  ///
  /// In en, this message translates to:
  /// **'Add special characters (e.g., !, #, \$, %)'**
  String get tipsSpecialSymbols;

  /// No description provided for @tipsCommonPatterns.
  ///
  /// In en, this message translates to:
  /// **'Avoid simple combinations (12345, qwerty, password)'**
  String get tipsCommonPatterns;

  /// No description provided for @tipsNotVeryStrong.
  ///
  /// In en, this message translates to:
  /// **'A password is good, but the longer it is, the harder it is to crack'**
  String get tipsNotVeryStrong;

  /// No description provided for @veryWeakLevelText.
  ///
  /// In en, this message translates to:
  /// **'Extremely unreliable password.\nYou need to increase the length and add special characters'**
  String get veryWeakLevelText;

  /// No description provided for @weakLevelText.
  ///
  /// In en, this message translates to:
  /// **'Weak password.\nAdd special characters and letters in different registers'**
  String get weakLevelText;

  /// No description provided for @moderateLevelText.
  ///
  /// In en, this message translates to:
  /// **'Average reliability.\nIt is recommended to increase the length to 16+ characters'**
  String get moderateLevelText;

  /// No description provided for @strongLevelText.
  ///
  /// In en, this message translates to:
  /// **'A strong password.\nContains all types of characters'**
  String get strongLevelText;

  /// No description provided for @veryStrongLevelText.
  ///
  /// In en, this message translates to:
  /// **'Great password!\nMeets all safety requirements'**
  String get veryStrongLevelText;

  /// No description provided for @discoverDevices.
  ///
  /// In en, this message translates to:
  /// **'Discover devices'**
  String get discoverDevices;

  /// No description provided for @searchMsg.
  ///
  /// In en, this message translates to:
  /// **'Discover...'**
  String get searchMsg;

  /// Enter discovered count
  ///
  /// In en, this message translates to:
  /// **'Devices found: {count}'**
  String discoveredCountMessage(int count);

  /// No description provided for @devicesNotFoundMsg.
  ///
  /// In en, this message translates to:
  /// **'Devices not found'**
  String get devicesNotFoundMsg;

  /// Enter device IP to sync with
  ///
  /// In en, this message translates to:
  /// **'Start synchronization with {device}'**
  String startSyncWith(String device);

  /// No description provided for @passwordsSynchronized.
  ///
  /// In en, this message translates to:
  /// **'Passwords was synchronized'**
  String get passwordsSynchronized;

  /// No description provided for @selectLeastOneCharError.
  ///
  /// In en, this message translates to:
  /// **'Select at least one character type'**
  String get selectLeastOneCharError;

  /// No description provided for @personalizationSettings.
  ///
  /// In en, this message translates to:
  /// **'Personalization'**
  String get personalizationSettings;

  /// No description provided for @languageSettings.
  ///
  /// In en, this message translates to:
  /// **'App language'**
  String get languageSettings;

  /// No description provided for @themeSettings.
  ///
  /// In en, this message translates to:
  /// **'App theme'**
  String get themeSettings;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// Enter file path
  ///
  /// In en, this message translates to:
  /// **'File saved to {path}'**
  String savedToMessage(String path);

  /// No description provided for @syncConfirmDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Synchronization request'**
  String get syncConfirmDialogTitle;

  /// No description provided for @syncConfirmDialogQuestion.
  ///
  /// In en, this message translates to:
  /// **'Perform two-way synchronization?'**
  String get syncConfirmDialogQuestion;

  /// Enter time and time prefix
  ///
  /// In en, this message translates to:
  /// **'Time left: {time} {prefix}'**
  String syncConfirmDialogTimer(int time, String prefix);

  /// No description provided for @syncConfirmDialogCancel.
  ///
  /// In en, this message translates to:
  /// **'Only send'**
  String get syncConfirmDialogCancel;

  /// No description provided for @syncConfirmDialogAccept.
  ///
  /// In en, this message translates to:
  /// **'Two-way sync'**
  String get syncConfirmDialogAccept;

  /// No description provided for @notificationsSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsSettingsTitle;

  /// No description provided for @notificationsSettingsEnable.
  ///
  /// In en, this message translates to:
  /// **'Enable notifications'**
  String get notificationsSettingsEnable;

  /// No description provided for @notificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Update passwords'**
  String get notificationTitle;

  /// No description provided for @notificationMessage.
  ///
  /// In en, this message translates to:
  /// **'Check your passwords to update them'**
  String get notificationMessage;

  /// No description provided for @notificationChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'SafeBox notifications channel'**
  String get notificationChannelDescription;

  /// No description provided for @inAppNotificationMessage.
  ///
  /// In en, this message translates to:
  /// **'Passwords need to be updated'**
  String get inAppNotificationMessage;

  /// No description provided for @backgroundSyncSettingTitle.
  ///
  /// In en, this message translates to:
  /// **'Background sync'**
  String get backgroundSyncSettingTitle;

  /// No description provided for @backgroundSyncSettingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'On/Off background synchronization'**
  String get backgroundSyncSettingSubtitle;

  /// No description provided for @syncPeriodSettingTitle.
  ///
  /// In en, this message translates to:
  /// **'Period of synchronization'**
  String get syncPeriodSettingTitle;

  /// No description provided for @periodSettingLabel.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get periodSettingLabel;

  /// No description provided for @periodSettingEmptyValueError.
  ///
  /// In en, this message translates to:
  /// **'Enter value'**
  String get periodSettingEmptyValueError;

  /// Enter period type, period number and valid min value and max value
  ///
  /// In en, this message translates to:
  /// **'Period {type} cannot be {number} (must be from {min} to {max})'**
  String periodSettingInvalidValueError(
    String type,
    int number,
    int min,
    int max,
  );

  /// No description provided for @periodMs.
  ///
  /// In en, this message translates to:
  /// **'ms.'**
  String get periodMs;

  /// No description provided for @periodSec.
  ///
  /// In en, this message translates to:
  /// **'sec.'**
  String get periodSec;

  /// No description provided for @periodMin.
  ///
  /// In en, this message translates to:
  /// **'min.'**
  String get periodMin;

  /// No description provided for @periodH.
  ///
  /// In en, this message translates to:
  /// **'h.'**
  String get periodH;

  /// No description provided for @periodD.
  ///
  /// In en, this message translates to:
  /// **'d.'**
  String get periodD;

  /// No description provided for @exportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Data exported successfully!'**
  String get exportSuccess;

  /// No description provided for @shareFile.
  ///
  /// In en, this message translates to:
  /// **'Share file'**
  String get shareFile;

  /// No description provided for @selectDir.
  ///
  /// In en, this message translates to:
  /// **'Select directory'**
  String get selectDir;

  /// No description provided for @exportData.
  ///
  /// In en, this message translates to:
  /// **'Export data'**
  String get exportData;

  /// No description provided for @importData.
  ///
  /// In en, this message translates to:
  /// **'Import data'**
  String get importData;

  /// No description provided for @removeAfterImport.
  ///
  /// In en, this message translates to:
  /// **'Remove file after import'**
  String get removeAfterImport;

  /// No description provided for @removeTempFile.
  ///
  /// In en, this message translates to:
  /// **'Remove temp file'**
  String get removeTempFile;

  /// No description provided for @conflictsSimilarError.
  ///
  /// In en, this message translates to:
  /// **'Multiple conflicts for one record'**
  String get conflictsSimilarError;

  /// No description provided for @conflictsResolutionTitle.
  ///
  /// In en, this message translates to:
  /// **'Conflicts resolution'**
  String get conflictsResolutionTitle;

  /// No description provided for @conflictsResolutionCurrent.
  ///
  /// In en, this message translates to:
  /// **'Old'**
  String get conflictsResolutionCurrent;

  /// No description provided for @conflictsResolutionImported.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get conflictsResolutionImported;

  /// No description provided for @importResultEmpty.
  ///
  /// In en, this message translates to:
  /// **'Empty file'**
  String get importResultEmpty;

  /// No description provided for @importResultNoPassword.
  ///
  /// In en, this message translates to:
  /// **'Unable to find password'**
  String get importResultNoPassword;

  /// No description provided for @importResultSuccess.
  ///
  /// In en, this message translates to:
  /// **'Data imported successfully!'**
  String get importResultSuccess;

  /// Enter import error
  ///
  /// In en, this message translates to:
  /// **'Error importing: {err}'**
  String importResultError(String err);

  /// No description provided for @resolutionRefuseBoth.
  ///
  /// In en, this message translates to:
  /// **'Refuse both'**
  String get resolutionRefuseBoth;

  /// No description provided for @resolutionKeepOld.
  ///
  /// In en, this message translates to:
  /// **'Keep old'**
  String get resolutionKeepOld;

  /// No description provided for @resolutionAcceptNew.
  ///
  /// In en, this message translates to:
  /// **'Accept new'**
  String get resolutionAcceptNew;

  /// Enter remaining seconds
  ///
  /// In en, this message translates to:
  /// **'Synchronization request ({seconds} sec.)'**
  String syncRequestNotify(int seconds);

  /// Enter PasswordItem identificator
  ///
  /// In en, this message translates to:
  /// **'Update password error: item with id = \"{id}\" not found in repository'**
  String updatePasswordError(String id);

  /// No description provided for @noItemsFound.
  ///
  /// In en, this message translates to:
  /// **'No items found'**
  String get noItemsFound;

  /// Enter domain name
  ///
  /// In en, this message translates to:
  /// **'No passwords found for {domain}'**
  String domainPasswordsEmptyError(String domain);

  /// No description provided for @invalidDataError.
  ///
  /// In en, this message translates to:
  /// **'Error: Invalid data'**
  String get invalidDataError;

  /// No description provided for @notAllowedMsg.
  ///
  /// In en, this message translates to:
  /// **'Not allowed'**
  String get notAllowedMsg;

  /// No description provided for @selectFileToAllow.
  ///
  /// In en, this message translates to:
  /// **'Select file to allow'**
  String get selectFileToAllow;

  /// Enter joined allowed formats
  ///
  /// In en, this message translates to:
  /// **'Invalid file format. Allowed: {formats}'**
  String ivalidFileFormatError(String formats);

  /// No description provided for @dragDropTooltip.
  ///
  /// In en, this message translates to:
  /// **'Drag file or click to select'**
  String get dragDropTooltip;

  /// No description provided for @pickFileForImport.
  ///
  /// In en, this message translates to:
  /// **'Select file to import'**
  String get pickFileForImport;

  /// No description provided for @qrCode.
  ///
  /// In en, this message translates to:
  /// **'QR code'**
  String get qrCode;

  /// No description provided for @qrSemantics.
  ///
  /// In en, this message translates to:
  /// **'SafeBox QR code synchronization'**
  String get qrSemantics;

  /// No description provided for @scanSomeoneElseQr.
  ///
  /// In en, this message translates to:
  /// **'Scan someone else\'s QR code'**
  String get scanSomeoneElseQr;

  /// No description provided for @qrScanning.
  ///
  /// In en, this message translates to:
  /// **'Scanning QR code'**
  String get qrScanning;

  /// No description provided for @qrScanningNotSupported.
  ///
  /// In en, this message translates to:
  /// **'Scanning QR code not supported'**
  String get qrScanningNotSupported;

  /// No description provided for @undoDeletionQuestion.
  ///
  /// In en, this message translates to:
  /// **'Undo deletion?'**
  String get undoDeletionQuestion;

  /// No description provided for @selectDeleted.
  ///
  /// In en, this message translates to:
  /// **'Select deleted'**
  String get selectDeleted;

  /// Enter IP address
  ///
  /// In en, this message translates to:
  /// **'My IP: {ip}'**
  String myIP(String ip);

  /// Enter IP address
  ///
  /// In en, this message translates to:
  /// **'Last IP: {ip}'**
  String lastIp(String ip);

  /// No description provided for @favoriteDevices.
  ///
  /// In en, this message translates to:
  /// **'Favorite devices'**
  String get favoriteDevices;

  /// No description provided for @removeFromFavQuestion.
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites?'**
  String get removeFromFavQuestion;

  /// No description provided for @updateStatuses.
  ///
  /// In en, this message translates to:
  /// **'Update statuses'**
  String get updateStatuses;

  /// No description provided for @emptyList.
  ///
  /// In en, this message translates to:
  /// **'List is empty'**
  String get emptyList;

  /// No description provided for @favDevTip.
  ///
  /// In en, this message translates to:
  /// **'Find the device on your local network or scan its QR code to add it to your favorites for quick access.'**
  String get favDevTip;

  /// Enter any device property
  ///
  /// In en, this message translates to:
  /// **'Connecting to {device}...'**
  String handleConnectingTitle(String device);

  /// No description provided for @discoverTargetDeviceTitle.
  ///
  /// In en, this message translates to:
  /// **'The device address has changed. Searching the local network...'**
  String get discoverTargetDeviceTitle;

  /// No description provided for @deviceNotFoundMsg.
  ///
  /// In en, this message translates to:
  /// **'Device not found :с'**
  String get deviceNotFoundMsg;

  /// No description provided for @authExAuthInProgress.
  ///
  /// In en, this message translates to:
  /// **'Authentication is already in progress, please wait'**
  String get authExAuthInProgress;

  /// No description provided for @authExUiUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Could not display the login window. Please try again'**
  String get authExUiUnavailable;

  /// No description provided for @authExUserCanceled.
  ///
  /// In en, this message translates to:
  /// **'Biometric login was canceled'**
  String get authExUserCanceled;

  /// No description provided for @authExTimeout.
  ///
  /// In en, this message translates to:
  /// **'Authentication timed out. Please try again'**
  String get authExTimeout;

  /// No description provided for @authExSystemCanceled.
  ///
  /// In en, this message translates to:
  /// **'Login interrupted by the system. Did you switch apps?'**
  String get authExSystemCanceled;

  /// No description provided for @authExNoCredentialsSet.
  ///
  /// In en, this message translates to:
  /// **'No PIN or passcode set up on this device'**
  String get authExNoCredentialsSet;

  /// No description provided for @authExNoBiometricsEnrolled.
  ///
  /// In en, this message translates to:
  /// **'No fingerprints or face data registered on this device'**
  String get authExNoBiometricsEnrolled;

  /// No description provided for @authExNoBiometricHardware.
  ///
  /// In en, this message translates to:
  /// **'This device does not support biometric login'**
  String get authExNoBiometricHardware;

  /// No description provided for @authExBiometricHardwareTemporarilyUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The sensor is temporarily unavailable. Please try again in a moment'**
  String get authExBiometricHardwareTemporarilyUnavailable;

  /// No description provided for @authExTemporaryLockout.
  ///
  /// In en, this message translates to:
  /// **'Too many failed attempts. Please wait a bit and try again'**
  String get authExTemporaryLockout;

  /// No description provided for @authExBiometricLockout.
  ///
  /// In en, this message translates to:
  /// **'Biometrics locked due to too many failures. Unlock with your device PIN to re-enable'**
  String get authExBiometricLockout;

  /// No description provided for @authExUserRequestedFallback.
  ///
  /// In en, this message translates to:
  /// **'Switching to password entry as requested'**
  String get authExUserRequestedFallback;

  /// No description provided for @authExDeviceError.
  ///
  /// In en, this message translates to:
  /// **'A device error occurred. Please use your master password'**
  String get authExDeviceError;

  /// No description provided for @authExUnknownError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please log in using your password'**
  String get authExUnknownError;

  /// No description provided for @androidAuthMsgBiometricHint.
  ///
  /// In en, this message translates to:
  /// **'Touch the sensor to log in'**
  String get androidAuthMsgBiometricHint;

  /// No description provided for @androidAuthMsgBiometricNotRecognized.
  ///
  /// In en, this message translates to:
  /// **'Fingerprint not recognized. Please try again'**
  String get androidAuthMsgBiometricNotRecognized;

  /// No description provided for @androidAuthMsgBiometricRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Biometric authentication required'**
  String get androidAuthMsgBiometricRequiredTitle;

  /// No description provided for @androidAuthMsgBiometricSuccess.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get androidAuthMsgBiometricSuccess;

  /// No description provided for @androidAuthMsgCancelButton.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get androidAuthMsgCancelButton;

  /// No description provided for @androidAuthMsgDeviceCredentialsRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'PIN or device password required'**
  String get androidAuthMsgDeviceCredentialsRequiredTitle;

  /// No description provided for @androidAuthMsgDeviceCredentialsSetupDescription.
  ///
  /// In en, this message translates to:
  /// **'Please set up a screen lock in your device settings'**
  String get androidAuthMsgDeviceCredentialsSetupDescription;

  /// No description provided for @androidAuthMsgGoToSettingsButton.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get androidAuthMsgGoToSettingsButton;

  /// No description provided for @androidAuthMsgGoToSettingsDescription.
  ///
  /// In en, this message translates to:
  /// **'Biometrics are not set up on this device. Open settings to add them'**
  String get androidAuthMsgGoToSettingsDescription;

  /// No description provided for @androidAuthMsgSignInTitle.
  ///
  /// In en, this message translates to:
  /// **'Complete biometrics'**
  String get androidAuthMsgSignInTitle;

  /// No description provided for @emptyListPasswordsTip.
  ///
  /// In en, this message translates to:
  /// **'Create a new password, import your database, or sync with another device on the network to get started'**
  String get emptyListPasswordsTip;

  /// No description provided for @emptyListBankCardsTip.
  ///
  /// In en, this message translates to:
  /// **'Your wallet is currently empty — add your first bank card by clicking the create button'**
  String get emptyListBankCardsTip;

  /// No description provided for @emptyListDevicesTip.
  ///
  /// In en, this message translates to:
  /// **'Make sure your devices are connected to the same network, and click the discover button again to refresh the list'**
  String get emptyListDevicesTip;

  /// No description provided for @emptyListForExportTip.
  ///
  /// In en, this message translates to:
  /// **'There is no password for export'**
  String get emptyListForExportTip;

  /// Enter any device property
  ///
  /// In en, this message translates to:
  /// **'Synchronization with device {device} has started'**
  String syncStartedMessage(String device);

  /// Enter any device property
  ///
  /// In en, this message translates to:
  /// **'Device Editor {device}'**
  String deviceEditorTitle(String device);

  /// No description provided for @deviceEditorNameHint.
  ///
  /// In en, this message translates to:
  /// **'Device name...'**
  String get deviceEditorNameHint;

  /// No description provided for @selectSyncType.
  ///
  /// In en, this message translates to:
  /// **'Select sync type'**
  String get selectSyncType;

  /// Enter remaining time
  ///
  /// In en, this message translates to:
  /// **'{sec} sec. left'**
  String syncTimeLeftMessage(String sec);

  /// No description provided for @syncTypeCancel.
  ///
  /// In en, this message translates to:
  /// **'Call off'**
  String get syncTypeCancel;

  /// No description provided for @syncTypeSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get syncTypeSend;

  /// No description provided for @syncTypeTwoWay.
  ///
  /// In en, this message translates to:
  /// **'Two-Way'**
  String get syncTypeTwoWay;

  /// No description provided for @twoFATitle.
  ///
  /// In en, this message translates to:
  /// **'Two-factor authentication'**
  String get twoFATitle;

  /// No description provided for @twoFASubtitle.
  ///
  /// In en, this message translates to:
  /// **'TOTP-codes (Time-based One-Time Password)'**
  String get twoFASubtitle;

  /// No description provided for @secureKeyboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Secure Keyboard'**
  String get secureKeyboardTitle;

  /// No description provided for @secureKeyboardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Use secure keyboard instead of regular keyboard to enter master password'**
  String get secureKeyboardSubtitle;

  /// No description provided for @changingHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'History of changes'**
  String get changingHistoryTitle;

  /// No description provided for @noItemHistory.
  ///
  /// In en, this message translates to:
  /// **'There is no history of changes to the item'**
  String get noItemHistory;

  /// Enter time of the version that was restored
  ///
  /// In en, this message translates to:
  /// **'Restored to {time}'**
  String restoredToMessage(String time);

  /// No description provided for @syncErrorEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Request body is empty!'**
  String get syncErrorEmptyBody;

  /// No description provided for @syncErrorCooldown.
  ///
  /// In en, this message translates to:
  /// **'Synchronization has a waiting period. Try after {time} sec.'**
  String syncErrorCooldown(int time);

  /// No description provided for @noHistoryVersions.
  ///
  /// In en, this message translates to:
  /// **'No change history records'**
  String get noHistoryVersions;

  /// No description provided for @filterByTime.
  ///
  /// In en, this message translates to:
  /// **'Filter by change time'**
  String get filterByTime;

  /// No description provided for @clearFilter.
  ///
  /// In en, this message translates to:
  /// **'Clear filter'**
  String get clearFilter;

  /// No description provided for @rollbackAll.
  ///
  /// In en, this message translates to:
  /// **'Rollback everything'**
  String get rollbackAll;

  /// No description provided for @deleteCurrentHistory.
  ///
  /// In en, this message translates to:
  /// **'Delete all current history'**
  String get deleteCurrentHistory;

  /// No description provided for @deleteAllHistory.
  ///
  /// In en, this message translates to:
  /// **'Delete the entire history'**
  String get deleteAllHistory;

  /// No description provided for @deleteHistory.
  ///
  /// In en, this message translates to:
  /// **'Delete history'**
  String get deleteHistory;

  /// No description provided for @totalRecords.
  ///
  /// In en, this message translates to:
  /// **'Total: {count}'**
  String totalRecords(int count);

  /// No description provided for @noChangeSessionsFound.
  ///
  /// In en, this message translates to:
  /// **'No modification sessions found on the selected date'**
  String get noChangeSessionsFound;

  /// No description provided for @versionDeviceInfo.
  ///
  /// In en, this message translates to:
  /// **'Device: {deviceInfo}'**
  String versionDeviceInfo(String deviceInfo);

  /// No description provided for @versionChangeType.
  ///
  /// In en, this message translates to:
  /// **'Change type: {changeType, select, manual{Manual} sync{Synchronization} rollback{Rollback} other{Unknown}}'**
  String versionChangeType(String changeType);

  /// No description provided for @versionsOfItemTypeInfo.
  ///
  /// In en, this message translates to:
  /// **'{type, select, PasswordItem{Password: {itemId}} BankCardItem{Map: {itemId}} other{{type}: {itemId}}}'**
  String versionsOfItemTypeInfo(String type, String itemId);

  /// No description provided for @rollbackAllQuestion.
  ///
  /// In en, this message translates to:
  /// **'Are you sure? This will restore {count} {count, plural, one{{count} element} many{{count}elements} other{{count} elements}} to the state before {dateTime}'**
  String rollbackAllQuestion(int count, String dateTime);

  /// No description provided for @rollbackSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Changes were successfully canceled'**
  String get rollbackSuccessfully;

  /// No description provided for @deleteVersionQuestion.
  ///
  /// In en, this message translates to:
  /// **'You Are you sure? This will permanently remove the version from {dateTime}'**
  String deleteVersionQuestion(String dateTime);

  /// No description provided for @versionDeleteSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Version successfully deleted'**
  String get versionDeleteSuccessfully;

  /// No description provided for @passwordsFilterMode.
  ///
  /// In en, this message translates to:
  /// **'{mode, select, showAll{Display all} showPinnedOnly{Pinned only} showDuplicates{Display duplicates} showWeakOnly{Only weak ones} other{Unknown}}'**
  String passwordsFilterMode(String mode);

  /// No description provided for @passwordsSortType.
  ///
  /// In en, this message translates to:
  /// **'{type, select, groupByDomain{Group by domain} lastEdited{Sort by date of change} byName{Sort by name} byStrength{Sort by reliability} other{Unknown}}'**
  String passwordsSortType(String type);

  /// No description provided for @recoveryTitle.
  ///
  /// In en, this message translates to:
  /// **'Emergency Recovery'**
  String get recoveryTitle;

  /// No description provided for @loadFile.
  ///
  /// In en, this message translates to:
  /// **'Upload file'**
  String get loadFile;

  /// No description provided for @sharesLoadingProgress.
  ///
  /// In en, this message translates to:
  /// **'Loaded {count} of {total} shares needed'**
  String sharesLoadingProgress(int count, int total);

  /// No description provided for @loadedShares.
  ///
  /// In en, this message translates to:
  /// **'Loaded Shares:'**
  String get loadedShares;

  /// No description provided for @shareItemTitle.
  ///
  /// In en, this message translates to:
  /// **'Share {index}'**
  String shareItemTitle(int index);

  /// No description provided for @restoreWithShares.
  ///
  /// In en, this message translates to:
  /// **'Restore with {count} shares'**
  String restoreWithShares(int count);

  /// No description provided for @loadShareFile.
  ///
  /// In en, this message translates to:
  /// **'Load emergency share file'**
  String get loadShareFile;

  /// No description provided for @selectShareFile.
  ///
  /// In en, this message translates to:
  /// **'Select .txt file containing data for emergency recovery'**
  String get selectShareFile;

  /// No description provided for @selectFiles.
  ///
  /// In en, this message translates to:
  /// **'Select files'**
  String get selectFiles;

  /// No description provided for @totalLoadedShares.
  ///
  /// In en, this message translates to:
  /// **'Total {count} {count, plural, one{share} many{shares} other{pcs.}} uploaded'**
  String totalLoadedShares(int count);

  /// No description provided for @switchToScanner.
  ///
  /// In en, this message translates to:
  /// **'Switch to scanner'**
  String get switchToScanner;

  /// No description provided for @selectShareFiles.
  ///
  /// In en, this message translates to:
  /// **'Select file(s) for emergency recovery'**
  String get selectShareFiles;

  /// No description provided for @faildToLoadFileError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load file {error}'**
  String faildToLoadFileError(String error);

  /// No description provided for @invalidShareFormat.
  ///
  /// In en, this message translates to:
  /// **'Invalid data format for emergency access'**
  String get invalidShareFormat;

  /// No description provided for @shareHasBeenLoaded.
  ///
  /// In en, this message translates to:
  /// **'This share has already been uploaded'**
  String get shareHasBeenLoaded;

  /// No description provided for @restoreFromSharesFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to restore. Please check that the files for emergency access are correct'**
  String get restoreFromSharesFailed;

  /// No description provided for @shareLoaded.
  ///
  /// In en, this message translates to:
  /// **'Share {index} has been uploaded!'**
  String shareLoaded(int index);

  /// No description provided for @sharesTitle.
  ///
  /// In en, this message translates to:
  /// **'Emergency Shares'**
  String get sharesTitle;

  /// No description provided for @shareQRs.
  ///
  /// In en, this message translates to:
  /// **'Share all QR codes'**
  String get shareQRs;

  /// No description provided for @generatedQrCodes.
  ///
  /// In en, this message translates to:
  /// **'{count} {count, plural, other{unknown} one{QR code} many{QR codes}} generated'**
  String generatedQrCodes(int count);

  /// No description provided for @neededSharesCount.
  ///
  /// In en, this message translates to:
  /// **'At least {count, plural, one{{count} share} other{{count} shares}} needed for recovery'**
  String neededSharesCount(int count);

  /// No description provided for @emergencyShareItem.
  ///
  /// In en, this message translates to:
  /// **'Share {index}'**
  String emergencyShareItem(int index);

  /// No description provided for @shareSuggestions.
  ///
  /// In en, this message translates to:
  /// **'Give to family member (home safe), Store with lawyer/notary, Bank safe deposit box, Give to close friend, Personal backup safe, Work colleague (HR), Digital vault backup, Relatives in other city, Accountant/advisor'**
  String get shareSuggestions;

  /// No description provided for @storeInSecureLocation.
  ///
  /// In en, this message translates to:
  /// **'Store share {index} in a secure location'**
  String storeInSecureLocation(int index);

  /// No description provided for @emergencyShareTitle.
  ///
  /// In en, this message translates to:
  /// **'SafeBox emergency share {index}'**
  String emergencyShareTitle(int index);

  /// No description provided for @emergencyShareDescription.
  ///
  /// In en, this message translates to:
  /// **'This is emergency share {index} for SafeBox. Store it securely.'**
  String emergencyShareDescription(int index);

  /// No description provided for @emergencySharesTitle.
  ///
  /// In en, this message translates to:
  /// **'SafeBox emergency shares'**
  String get emergencySharesTitle;

  /// Enter count of shares and how many need to restore
  ///
  /// In en, this message translates to:
  /// **'These are all {count} emergency shares. Any {needed} can restore access.'**
  String emergencySharesDescription(int count, int needed);

  /// No description provided for @qrSaved.
  ///
  /// In en, this message translates to:
  /// **'QR code saved locally'**
  String get qrSaved;

  /// No description provided for @useBiometricsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Use biometrics'**
  String get useBiometricsTooltip;

  /// No description provided for @recoverFromBackup.
  ///
  /// In en, this message translates to:
  /// **'Restore from backup'**
  String get recoverFromBackup;

  /// No description provided for @emergencyRecovery.
  ///
  /// In en, this message translates to:
  /// **'Emergency Recovery'**
  String get emergencyRecovery;

  /// No description provided for @clearAllData.
  ///
  /// In en, this message translates to:
  /// **'Clear all data'**
  String get clearAllData;

  /// No description provided for @restoreAccess.
  ///
  /// In en, this message translates to:
  /// **'Restore access'**
  String get restoreAccess;

  /// No description provided for @enterRecoveryPhraseHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your 12-word recovery phrase to restore data access'**
  String get enterRecoveryPhraseHint;

  /// No description provided for @recoveryPhraseHintAddition.
  ///
  /// In en, this message translates to:
  /// **'Enter words separated by spaces...'**
  String get recoveryPhraseHintAddition;

  /// No description provided for @invalidRecoveryPhrase.
  ///
  /// In en, this message translates to:
  /// **'Invalid recovery phrase'**
  String get invalidRecoveryPhrase;

  /// No description provided for @backup.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get backup;

  /// No description provided for @digitalLegacy.
  ///
  /// In en, this message translates to:
  /// **'Digital Legacy'**
  String get digitalLegacy;

  /// No description provided for @digitalLegacyDescription.
  ///
  /// In en, this message translates to:
  /// **'Setup emergency access for trusted people'**
  String get digitalLegacyDescription;

  /// No description provided for @backupSavedInfo.
  ///
  /// In en, this message translates to:
  /// **'Backup phrase is saved! Write it down!'**
  String get backupSavedInfo;

  /// No description provided for @writeDownDescription.
  ///
  /// In en, this message translates to:
  /// **'Write down these 12 words in order. They can restore access if you forget your master password'**
  String get writeDownDescription;

  /// No description provided for @backupOkButton.
  ///
  /// In en, this message translates to:
  /// **'I wrote this phrase down'**
  String get backupOkButton;

  /// No description provided for @recoverySetttings.
  ///
  /// In en, this message translates to:
  /// **'Recovery parameters'**
  String get recoverySetttings;

  /// No description provided for @recoverySettingsQuestion.
  ///
  /// In en, this message translates to:
  /// **'How many shares are needed for recovery?'**
  String get recoverySettingsQuestion;

  /// Enter shares count
  ///
  /// In en, this message translates to:
  /// **'{count} {count, plural, other{unknown} one{share} many{shares}}'**
  String recoveryShareItem(int count);

  /// No description provided for @otpTitile.
  ///
  /// In en, this message translates to:
  /// **'SafeBox 2FA'**
  String get otpTitile;

  /// No description provided for @emptyOtpAccounts.
  ///
  /// In en, this message translates to:
  /// **'List of account entries is empty. Add first code'**
  String get emptyOtpAccounts;

  /// No description provided for @emptyAccountError.
  ///
  /// In en, this message translates to:
  /// **'Account code is empty!'**
  String get emptyAccountError;

  /// No description provided for @copyOtpCodeSuccess.
  ///
  /// In en, this message translates to:
  /// **'Code copied'**
  String get copyOtpCodeSuccess;

  /// No description provided for @deleteOtpAccountQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete account?'**
  String get deleteOtpAccountQuestion;

  /// No description provided for @deleteOtpAccountDescription.
  ///
  /// In en, this message translates to:
  /// **'You lose access to {account} if you don\'t have the key'**
  String deleteOtpAccountDescription(String account);

  /// No description provided for @newOtpAccount.
  ///
  /// In en, this message translates to:
  /// **'New account'**
  String get newOtpAccount;

  /// No description provided for @otpAccountNameHint.
  ///
  /// In en, this message translates to:
  /// **'Name: GitHub...'**
  String get otpAccountNameHint;

  /// No description provided for @otpAccountKeyHint.
  ///
  /// In en, this message translates to:
  /// **'Secret key...'**
  String get otpAccountKeyHint;

  /// No description provided for @generatingEmergencyShares.
  ///
  /// In en, this message translates to:
  /// **'Generating emergency shares...'**
  String get generatingEmergencyShares;

  /// No description provided for @emergencyAccessFirstInfo.
  ///
  /// In en, this message translates to:
  /// **'Split your master key into {count} shares. '**
  String emergencyAccessFirstInfo(int count);

  /// No description provided for @emergencyAccessSecondInfo.
  ///
  /// In en, this message translates to:
  /// **'Any {count} of them can restore access'**
  String emergencyAccessSecondInfo(int count);

  /// No description provided for @numberOfShares.
  ///
  /// In en, this message translates to:
  /// **'Number of shares'**
  String get numberOfShares;

  /// No description provided for @sharesCountLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} {count, plural, other{unknown} one{share} many{shares}}'**
  String sharesCountLabel(int count);

  /// No description provided for @sharesCountSetting.
  ///
  /// In en, this message translates to:
  /// **'More shares = more places to store, but harder to manage'**
  String get sharesCountSetting;

  /// No description provided for @thresholdTitle.
  ///
  /// In en, this message translates to:
  /// **'Minimum recovery shares (threshold value)'**
  String get thresholdTitle;

  /// No description provided for @securityLevelHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get securityLevelHigh;

  /// No description provided for @securityLevelMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get securityLevelMedium;

  /// No description provided for @securityLevelInfo.
  ///
  /// In en, this message translates to:
  /// **'Security level: {level}'**
  String securityLevelInfo(String level);

  /// No description provided for @sharesCountExplanationFirst.
  ///
  /// In en, this message translates to:
  /// **'With {threshold}-of-{total}, you can lose up to {lost} {lost, plural, other{unknown} one{share} many{shares}} and still recover access. '**
  String sharesCountExplanationFirst(int threshold, int total, int lost);

  /// No description provided for @sharesCountExplanationSecond.
  ///
  /// In en, this message translates to:
  /// **'An attacker would need to steal at least {threshold} {threshold, plural, other{unknown} one{share} many{shares}} to compromise data'**
  String sharesCountExplanationSecond(int threshold);

  /// No description provided for @generateEmergencyQRs.
  ///
  /// In en, this message translates to:
  /// **'Generate emergency QR codes'**
  String get generateEmergencyQRs;

  /// No description provided for @emergencyQRsExplanation.
  ///
  /// In en, this message translates to:
  /// **'Keep QR codes secure! Anyone with {count} {count, plural, other{unknown} one{code} many{codes}} can access all the data'**
  String emergencyQRsExplanation(int count);

  /// No description provided for @qrSharesHints.
  ///
  /// In en, this message translates to:
  /// **'You have {count} QR codes. Distribute them as follows:'**
  String qrSharesHints(int count);

  /// No description provided for @qrSharesExplanationFirst.
  ///
  /// In en, this message translates to:
  /// **'Any {count} of these {total} QR codes can recover the data. '**
  String qrSharesExplanationFirst(int count, int total);

  /// No description provided for @qrSharesExplanationSecond.
  ///
  /// In en, this message translates to:
  /// **'Store each QR code in different physical location!'**
  String get qrSharesExplanationSecond;

  /// No description provided for @openFolder.
  ///
  /// In en, this message translates to:
  /// **'Open directory'**
  String get openFolder;

  /// No description provided for @versionComparison.
  ///
  /// In en, this message translates to:
  /// **'Version comparison'**
  String get versionComparison;

  /// No description provided for @beforeModifying.
  ///
  /// In en, this message translates to:
  /// **'Before modifying'**
  String get beforeModifying;

  /// No description provided for @currentVersion.
  ///
  /// In en, this message translates to:
  /// **'Current version'**
  String get currentVersion;

  /// No description provided for @didNotExistsBefore.
  ///
  /// In en, this message translates to:
  /// **'Item did not exist before'**
  String get didNotExistsBefore;

  /// No description provided for @itemNotFound.
  ///
  /// In en, this message translates to:
  /// **'Item not found'**
  String get itemNotFound;

  /// No description provided for @whatWasValueBefore.
  ///
  /// In en, this message translates to:
  /// **'Was: {value}'**
  String whatWasValueBefore(String value);

  /// No description provided for @deleteVersion.
  ///
  /// In en, this message translates to:
  /// **'Delete version'**
  String get deleteVersion;

  /// No description provided for @resetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get resetPassword;

  /// No description provided for @enterRecoveryCode.
  ///
  /// In en, this message translates to:
  /// **'Enter a recovery phrase (12 words) and set a new master password'**
  String get enterRecoveryCode;

  /// No description provided for @recoveryPhrase.
  ///
  /// In en, this message translates to:
  /// **'Recovery phrase'**
  String get recoveryPhrase;

  /// No description provided for @newMasterPassword.
  ///
  /// In en, this message translates to:
  /// **'New master password'**
  String get newMasterPassword;

  /// No description provided for @confirmNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm new password'**
  String get confirmNewPassword;

  /// No description provided for @resetBtnResettingState.
  ///
  /// In en, this message translates to:
  /// **'Reset...'**
  String get resetBtnResettingState;

  /// No description provided for @invalidRecovery.
  ///
  /// In en, this message translates to:
  /// **'Invalid recovery phrase'**
  String get invalidRecovery;

  /// No description provided for @passwordAtLeastLength.
  ///
  /// In en, this message translates to:
  /// **'Password must contain at least {number} characters'**
  String passwordAtLeastLength(int number);

  /// No description provided for @passwordsNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords don\'t match'**
  String get passwordsNotMatch;

  /// No description provided for @successPasswordResetting.
  ///
  /// In en, this message translates to:
  /// **'Password successfully reset! Log in with a new password'**
  String get successPasswordResetting;

  /// No description provided for @resettingPasswordError.
  ///
  /// In en, this message translates to:
  /// **'Incorrect recovery phrase or reset failed'**
  String get resettingPasswordError;

  /// No description provided for @invalidPhraseError.
  ///
  /// In en, this message translates to:
  /// **'Reset failed. Check recovery phrase'**
  String get invalidPhraseError;

  /// No description provided for @forgotPasswordBtnQuestion.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPasswordBtnQuestion;

  /// No description provided for @shamirSettings.
  ///
  /// In en, this message translates to:
  /// **'Shamir Secret Sharing Settings'**
  String get shamirSettings;

  /// No description provided for @trustedPersonName.
  ///
  /// In en, this message translates to:
  /// **'Trusted Person Name'**
  String get trustedPersonName;

  /// No description provided for @trustedPersonNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., John Smith'**
  String get trustedPersonNameHint;

  /// No description provided for @emergencyCode.
  ///
  /// In en, this message translates to:
  /// **'Emergency Code'**
  String get emergencyCode;

  /// No description provided for @emergencyCodeHint.
  ///
  /// In en, this message translates to:
  /// **'6-8 digit code'**
  String get emergencyCodeHint;

  /// No description provided for @emergencyCodeHelper.
  ///
  /// In en, this message translates to:
  /// **'Share this code with your trusted person'**
  String get emergencyCodeHelper;

  /// No description provided for @inactivityPeriod.
  ///
  /// In en, this message translates to:
  /// **'Inactivity Period'**
  String get inactivityPeriod;

  /// No description provided for @days.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get days;

  /// No description provided for @inactivityPeriodDescription.
  ///
  /// In en, this message translates to:
  /// **'After this many days without opening SafeBox, emergency mode activates'**
  String get inactivityPeriodDescription;

  /// No description provided for @emergencyAccessDescription.
  ///
  /// In en, this message translates to:
  /// **'Your trusted person can recover access using the emergency code and shares'**
  String get emergencyAccessDescription;

  /// No description provided for @emergencyAccess.
  ///
  /// In en, this message translates to:
  /// **'Emergency Access'**
  String get emergencyAccess;

  /// No description provided for @emergencyModeActive.
  ///
  /// In en, this message translates to:
  /// **'Emergency Mode Active'**
  String get emergencyModeActive;

  /// No description provided for @emergencyModeDescription.
  ///
  /// In en, this message translates to:
  /// **'The owner has been inactive for {inactivityDays} days'**
  String emergencyModeDescription(int inactivityDays);

  /// No description provided for @emergencyModeContact.
  ///
  /// In en, this message translates to:
  /// **'Contact {trustedPerson} for the emergency code'**
  String emergencyModeContact(String trustedPerson);

  /// No description provided for @enterTrustedPersonName.
  ///
  /// In en, this message translates to:
  /// **'Enter trusted person name'**
  String get enterTrustedPersonName;

  /// No description provided for @emergencyModeDescriptionLong.
  ///
  /// In en, this message translates to:
  /// **'Emergency mode activated due to prolonged inactivity.\nPlease use the emergency shares (QR codes or text files) that were distributed during setup to restore access.'**
  String get emergencyModeDescriptionLong;

  /// No description provided for @restoreAccessWithShares.
  ///
  /// In en, this message translates to:
  /// **'Restore Access with Shares'**
  String get restoreAccessWithShares;

  /// No description provided for @fileNotFoundOrReadError.
  ///
  /// In en, this message translates to:
  /// **'File not found or reading error: {error}'**
  String fileNotFoundOrReadError(Object error);

  /// No description provided for @howManySharesNeeded.
  ///
  /// In en, this message translates to:
  /// **'How many shares are needed to restore access?'**
  String get howManySharesNeeded;

  /// No description provided for @sharesValue.
  ///
  /// In en, this message translates to:
  /// **'{value} shares'**
  String sharesValue(int value);

  /// No description provided for @recoveryPhraseUsedOrInvalid.
  ///
  /// In en, this message translates to:
  /// **'Recovery phrase has already been used or is invalid'**
  String get recoveryPhraseUsedOrInvalid;

  /// No description provided for @disableEmergencyAccess.
  ///
  /// In en, this message translates to:
  /// **'Disable Emergency Access'**
  String get disableEmergencyAccess;

  /// No description provided for @disableEmergencyAccessConfirm.
  ///
  /// In en, this message translates to:
  /// **'This will remove all emergency access settings. Trusted persons will no longer be able to recover your data. Are you sure?'**
  String get disableEmergencyAccessConfirm;

  /// No description provided for @emergencyAccessDisabled.
  ///
  /// In en, this message translates to:
  /// **'Emergency access disabled'**
  String get emergencyAccessDisabled;

  /// No description provided for @twoFATab.
  ///
  /// In en, this message translates to:
  /// **'2FA'**
  String get twoFATab;

  /// No description provided for @countOfWords.
  ///
  /// In en, this message translates to:
  /// **'{number} {number, plural, other{unknown} one{word} many{words}}'**
  String countOfWords(int number);

  /// No description provided for @enterWord.
  ///
  /// In en, this message translates to:
  /// **'Enter word'**
  String get enterWord;

  /// No description provided for @totalPasswords.
  ///
  /// In en, this message translates to:
  /// **'Total passwords'**
  String get totalPasswords;

  /// No description provided for @weakPasswordsCount.
  ///
  /// In en, this message translates to:
  /// **'Weak passwords'**
  String get weakPasswordsCount;

  /// No description provided for @backupCreated.
  ///
  /// In en, this message translates to:
  /// **'Backup created'**
  String get backupCreated;

  /// No description provided for @backupSuccessInfo.
  ///
  /// In en, this message translates to:
  /// **'Now you can restore access to your data if necessary'**
  String get backupSuccessInfo;

  /// No description provided for @otpUpdateIn.
  ///
  /// In en, this message translates to:
  /// **'Update in {sec} sec.'**
  String otpUpdateIn(int sec);

  /// No description provided for @genPasLength.
  ///
  /// In en, this message translates to:
  /// **'Length: {number} {number, plural, other{unknown} one{character} many{characters}}'**
  String genPasLength(int number);

  /// No description provided for @parameters.
  ///
  /// In en, this message translates to:
  /// **'Parameters'**
  String get parameters;

  /// No description provided for @sort.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get sort;

  /// No description provided for @filter.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get filter;

  /// No description provided for @sasVerifyInstruction.
  ///
  /// In en, this message translates to:
  /// **'Compare this code with the one shown on the other device'**
  String get sasVerifyInstruction;

  /// No description provided for @syncInitiatorConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync with device'**
  String get syncInitiatorConfirmTitle;

  /// No description provided for @syncInitiatorConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Make sure the codes match. Otherwise, cancel the sync'**
  String get syncInitiatorConfirmBody;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copied;

  /// No description provided for @allowScreenshots.
  ///
  /// In en, this message translates to:
  /// **'Allow screenshots'**
  String get allowScreenshots;

  /// No description provided for @allowScreenshotsDescription.
  ///
  /// In en, this message translates to:
  /// **'Enable or disable screenshots in the app'**
  String get allowScreenshotsDescription;

  /// No description provided for @autoclearClipboard.
  ///
  /// In en, this message translates to:
  /// **'Autoclear clipboard'**
  String get autoclearClipboard;

  /// No description provided for @autoclearClipboardDescription.
  ///
  /// In en, this message translates to:
  /// **'Automatically clear clipboard after copying'**
  String get autoclearClipboardDescription;

  /// No description provided for @autoclearDelay.
  ///
  /// In en, this message translates to:
  /// **'Autoclear delay'**
  String get autoclearDelay;

  /// No description provided for @appLogs.
  ///
  /// In en, this message translates to:
  /// **'App logs'**
  String get appLogs;

  /// No description provided for @openAppLogs.
  ///
  /// In en, this message translates to:
  /// **'Open app logs'**
  String get openAppLogs;

  /// No description provided for @validityPeriod.
  ///
  /// In en, this message translates to:
  /// **'Validity period'**
  String get validityPeriod;

  /// No description provided for @invalidMonth.
  ///
  /// In en, this message translates to:
  /// **'Invalid month'**
  String get invalidMonth;

  /// No description provided for @lastUpdate.
  ///
  /// In en, this message translates to:
  /// **'Last update: {date}'**
  String lastUpdate(String date);

  /// No description provided for @alreadyShared.
  ///
  /// In en, this message translates to:
  /// **'I\'ve already shared'**
  String get alreadyShared;

  /// No description provided for @copyLogin.
  ///
  /// In en, this message translates to:
  /// **'Copy Login'**
  String get copyLogin;

  /// No description provided for @copyPassword.
  ///
  /// In en, this message translates to:
  /// **'Copy Password'**
  String get copyPassword;

  /// No description provided for @showHistory.
  ///
  /// In en, this message translates to:
  /// **'Show History'**
  String get showHistory;

  /// No description provided for @pin.
  ///
  /// In en, this message translates to:
  /// **'Pin'**
  String get pin;

  /// No description provided for @unpin.
  ///
  /// In en, this message translates to:
  /// **'Unpin'**
  String get unpin;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @undoPasswordDeleted.
  ///
  /// In en, this message translates to:
  /// **'Password deleted'**
  String get undoPasswordDeleted;

  /// No description provided for @undoCancel.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undoCancel;

  /// No description provided for @undoDeleteNow.
  ///
  /// In en, this message translates to:
  /// **'Delete now'**
  String get undoDeleteNow;

  /// No description provided for @undoApplyNow.
  ///
  /// In en, this message translates to:
  /// **'Apply now'**
  String get undoApplyNow;

  /// No description provided for @undoRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get undoRetry;

  /// No description provided for @undoMore.
  ///
  /// In en, this message translates to:
  /// **'{n} more'**
  String undoMore(int n);

  /// No description provided for @undoCommitFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to apply the operation'**
  String get undoCommitFailed;

  /// No description provided for @undoUndoFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to undo the operation'**
  String get undoUndoFailed;

  /// No description provided for @undoGenericMessage.
  ///
  /// In en, this message translates to:
  /// **'Change applied'**
  String get undoGenericMessage;

  /// No description provided for @passwordsTitle.
  ///
  /// In en, this message translates to:
  /// **'Passwords'**
  String get passwordsTitle;

  /// No description provided for @passwordsAdd.
  ///
  /// In en, this message translates to:
  /// **'Add password'**
  String get passwordsAdd;

  /// No description provided for @passwordsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by title, login, tag…'**
  String get passwordsSearchHint;

  /// No description provided for @passwordsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No passwords yet'**
  String get passwordsEmptyTitle;

  /// No description provided for @passwordsEmptyDescription.
  ///
  /// In en, this message translates to:
  /// **'Tap the button below to add your first entry.'**
  String get passwordsEmptyDescription;

  /// No description provided for @passwordsSearchEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing found'**
  String get passwordsSearchEmptyTitle;

  /// No description provided for @passwordsSearchEmptyDescription.
  ///
  /// In en, this message translates to:
  /// **'Try changing the query or reset the filters.'**
  String get passwordsSearchEmptyDescription;

  /// No description provided for @passwordsResetFilters.
  ///
  /// In en, this message translates to:
  /// **'Reset filters'**
  String get passwordsResetFilters;

  /// No description provided for @passwordsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load passwords. Please try again.'**
  String get passwordsLoadError;

  /// No description provided for @passwordsCopyLogin.
  ///
  /// In en, this message translates to:
  /// **'Copy login'**
  String get passwordsCopyLogin;

  /// No description provided for @passwordsCopyPassword.
  ///
  /// In en, this message translates to:
  /// **'Copy password'**
  String get passwordsCopyPassword;

  /// No description provided for @passwordsDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get passwordsDelete;

  /// No description provided for @passwordsFilterFavorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get passwordsFilterFavorites;

  /// No description provided for @passwordsFilterAllTags.
  ///
  /// In en, this message translates to:
  /// **'All tags'**
  String get passwordsFilterAllTags;

  /// No description provided for @passwordsSortName.
  ///
  /// In en, this message translates to:
  /// **'By name'**
  String get passwordsSortName;

  /// No description provided for @passwordsSortUpdated.
  ///
  /// In en, this message translates to:
  /// **'Recently updated'**
  String get passwordsSortUpdated;

  /// No description provided for @passwordsSortStrength.
  ///
  /// In en, this message translates to:
  /// **'By strength'**
  String get passwordsSortStrength;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get commonRetry;

  /// No description provided for @passwordsEditTitleNew.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get passwordsEditTitleNew;

  /// No description provided for @passwordsEditTitleEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit password'**
  String get passwordsEditTitleEdit;

  /// No description provided for @passwordsFieldTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get passwordsFieldTitle;

  /// No description provided for @passwordsFieldUsername.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get passwordsFieldUsername;

  /// No description provided for @passwordsFieldPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordsFieldPassword;

  /// No description provided for @passwordsFieldUrl.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get passwordsFieldUrl;

  /// No description provided for @passwordsFieldNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get passwordsFieldNotes;

  /// No description provided for @passwordsFieldTotpSeed.
  ///
  /// In en, this message translates to:
  /// **'TOTP seed'**
  String get passwordsFieldTotpSeed;

  /// No description provided for @passwordsFieldTag.
  ///
  /// In en, this message translates to:
  /// **'Tag'**
  String get passwordsFieldTag;

  /// No description provided for @passwordsFieldFavorite.
  ///
  /// In en, this message translates to:
  /// **'Favorite'**
  String get passwordsFieldFavorite;

  /// No description provided for @passwordsSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get passwordsSave;

  /// No description provided for @passwordsDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete password?'**
  String get passwordsDeleteConfirmTitle;

  /// No description provided for @passwordsDeleteConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'The entry will be moved to undo. You can restore it within a few seconds.'**
  String get passwordsDeleteConfirmMessage;

  /// No description provided for @passwordsCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get passwordsCopied;

  /// No description provided for @passwordsUnsavedTitle.
  ///
  /// In en, this message translates to:
  /// **'Unsaved changes'**
  String get passwordsUnsavedTitle;

  /// No description provided for @passwordsUnsavedMessage.
  ///
  /// In en, this message translates to:
  /// **'There are unsaved changes. What do you want to do?'**
  String get passwordsUnsavedMessage;

  /// No description provided for @passwordsUnsavedSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get passwordsUnsavedSave;

  /// No description provided for @passwordsUnsavedDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get passwordsUnsavedDiscard;

  /// No description provided for @passwordsUnsavedCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get passwordsUnsavedCancel;

  /// No description provided for @passwordNotFound.
  ///
  /// In en, this message translates to:
  /// **'Password not found'**
  String get passwordNotFound;

  /// No description provided for @passwordLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load password'**
  String get passwordLoadFailed;

  /// No description provided for @passwordSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to save password'**
  String get passwordSaveFailed;

  /// No description provided for @validationRequired.
  ///
  /// In en, this message translates to:
  /// **'Required field'**
  String get validationRequired;

  /// No description provided for @validationUrlSoft.
  ///
  /// In en, this message translates to:
  /// **'URL looks invalid'**
  String get validationUrlSoft;

  /// No description provided for @generatorTitle.
  ///
  /// In en, this message translates to:
  /// **'Password generator'**
  String get generatorTitle;

  /// No description provided for @generatorLength.
  ///
  /// In en, this message translates to:
  /// **'Length'**
  String get generatorLength;

  /// No description provided for @generatorLowercase.
  ///
  /// In en, this message translates to:
  /// **'Lowercase (a-z)'**
  String get generatorLowercase;

  /// No description provided for @generatorUppercase.
  ///
  /// In en, this message translates to:
  /// **'Uppercase (A-Z)'**
  String get generatorUppercase;

  /// No description provided for @generatorDigits.
  ///
  /// In en, this message translates to:
  /// **'Digits (0-9)'**
  String get generatorDigits;

  /// No description provided for @generatorSymbols.
  ///
  /// In en, this message translates to:
  /// **'Symbols (!@#...)'**
  String get generatorSymbols;

  /// No description provided for @generatorExcludeSimilar.
  ///
  /// In en, this message translates to:
  /// **'Exclude similar (0O1lI)'**
  String get generatorExcludeSimilar;

  /// No description provided for @generatorExcludeAmbiguous.
  ///
  /// In en, this message translates to:
  /// **'Exclude ambiguous'**
  String get generatorExcludeAmbiguous;

  /// No description provided for @generatorRegenerate.
  ///
  /// In en, this message translates to:
  /// **'Regenerate'**
  String get generatorRegenerate;

  /// No description provided for @generatorCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get generatorCopy;

  /// No description provided for @generatorUse.
  ///
  /// In en, this message translates to:
  /// **'Use'**
  String get generatorUse;

  /// No description provided for @masterPassword.
  ///
  /// In en, this message translates to:
  /// **'Master-password'**
  String get masterPassword;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPassword;

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @createMasterPassword.
  ///
  /// In en, this message translates to:
  /// **'Creating a master-password'**
  String get createMasterPassword;

  /// No description provided for @loginError.
  ///
  /// In en, this message translates to:
  /// **'Incorrect master-password'**
  String get loginError;

  /// No description provided for @createMasterError.
  ///
  /// In en, this message translates to:
  /// **'Error during master-password creation'**
  String get createMasterError;

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'Required field'**
  String get fieldRequired;

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Minimum of 8 characters'**
  String get passwordTooShort;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'The passwords do not match.'**
  String get passwordsDoNotMatch;

  /// No description provided for @settingsPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Настройки — будут в сессии 4b'**
  String get settingsPlaceholder;

  /// No description provided for @syncPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Синхронизация — позже'**
  String get syncPlaceholder;

  /// No description provided for @lockVault.
  ///
  /// In en, this message translates to:
  /// **'Lock'**
  String get lockVault;

  /// No description provided for @import_title.
  ///
  /// In en, this message translates to:
  /// **'Import from CSV'**
  String get import_title;

  /// No description provided for @import_drag_drop.
  ///
  /// In en, this message translates to:
  /// **'Drag & drop a CSV file here'**
  String get import_drag_drop;

  /// No description provided for @import_pick_file.
  ///
  /// In en, this message translates to:
  /// **'Choose file'**
  String get import_pick_file;

  /// No description provided for @import_parsing.
  ///
  /// In en, this message translates to:
  /// **'Importing…'**
  String get import_parsing;

  /// No description provided for @import_success.
  ///
  /// In en, this message translates to:
  /// **'Imported: {count}'**
  String import_success(int count);

  /// No description provided for @import_skipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped: {count}'**
  String import_skipped(int count);

  /// No description provided for @import_errors_count.
  ///
  /// In en, this message translates to:
  /// **'Errors: {count}'**
  String import_errors_count(int count);

  /// No description provided for @import_failed.
  ///
  /// In en, this message translates to:
  /// **'Import failed'**
  String get import_failed;

  /// No description provided for @import_empty.
  ///
  /// In en, this message translates to:
  /// **'File is empty or has no data rows'**
  String get import_empty;

  /// No description provided for @import_retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get import_retry;

  /// No description provided for @passwordsDeleteAllConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete all passwords?'**
  String get passwordsDeleteAllConfirmTitle;

  /// No description provided for @passwordsDeleteAllConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Records to be deleted: {count}. You can cancel within 5 seconds.'**
  String passwordsDeleteAllConfirmMessage(int count);

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get historyTitle;

  /// No description provided for @historyLoadError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load history'**
  String get historyLoadError;

  /// No description provided for @historyEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'The story is empty'**
  String get historyEmptyTitle;

  /// No description provided for @historyEmptyDescription.
  ///
  /// In en, this message translates to:
  /// **'Your recent activity with your storage will be shown here'**
  String get historyEmptyDescription;

  /// No description provided for @historyTypePassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get historyTypePassword;

  /// No description provided for @historyTypeCard.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get historyTypeCard;

  /// No description provided for @historyTypeOtp.
  ///
  /// In en, this message translates to:
  /// **'OTP-code'**
  String get historyTypeOtp;

  /// No description provided for @historyTypeNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get historyTypeNote;

  /// No description provided for @historyTypeIdentity.
  ///
  /// In en, this message translates to:
  /// **'Identity data'**
  String get historyTypeIdentity;

  /// No description provided for @historyBatchDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted records: {count}'**
  String historyBatchDeleted(int count);

  /// No description provided for @historyBatchRestored.
  ///
  /// In en, this message translates to:
  /// **'Restored records: {count}'**
  String historyBatchRestored(int count);

  /// No description provided for @historySingleDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleting: {type}'**
  String historySingleDeleted(String type);

  /// No description provided for @historySingleCreated.
  ///
  /// In en, this message translates to:
  /// **'Creating: {type}'**
  String historySingleCreated(String type);

  /// No description provided for @historySingleRestored.
  ///
  /// In en, this message translates to:
  /// **'Restoring: {type}'**
  String historySingleRestored(String type);

  /// No description provided for @historySelectedCount.
  ///
  /// In en, this message translates to:
  /// **'Selected: {count}'**
  String historySelectedCount(int count);

  /// No description provided for @historySelectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get historySelectAll;

  /// No description provided for @historyRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get historyRestore;

  /// No description provided for @historyDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get historyDelete;

  /// No description provided for @historySelect.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get historySelect;

  /// No description provided for @historySingleUpdated.
  ///
  /// In en, this message translates to:
  /// **'Changing: {type}'**
  String historySingleUpdated(String type);

  /// No description provided for @commonClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// No description provided for @syncTab.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get syncTab;

  /// No description provided for @cardsTab.
  ///
  /// In en, this message translates to:
  /// **'Cards'**
  String get cardsTab;

  /// No description provided for @cardsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search cards'**
  String get cardsSearchHint;

  /// No description provided for @cardsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No cards'**
  String get cardsEmptyTitle;

  /// No description provided for @cardsEmptyDescription.
  ///
  /// In en, this message translates to:
  /// **'Add your first bank card'**
  String get cardsEmptyDescription;

  /// No description provided for @cardsSearchEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing found'**
  String get cardsSearchEmptyTitle;

  /// No description provided for @cardsSearchEmptyDescription.
  ///
  /// In en, this message translates to:
  /// **'Try changing your search or filters'**
  String get cardsSearchEmptyDescription;

  /// No description provided for @cardsResetFilters.
  ///
  /// In en, this message translates to:
  /// **'Reset filters'**
  String get cardsResetFilters;

  /// No description provided for @cardsAdd.
  ///
  /// In en, this message translates to:
  /// **'Add card'**
  String get cardsAdd;

  /// No description provided for @cardsDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get cardsDelete;

  /// No description provided for @cardsDeleteAllConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete all cards?'**
  String get cardsDeleteAllConfirmTitle;

  /// No description provided for @cardsDeleteAllConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Delete all cards?} one{Delete {count} card?} other{Delete {count} cards?}}'**
  String cardsDeleteAllConfirmMessage(int count);

  /// No description provided for @cardsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load cards'**
  String get cardsLoadError;

  /// No description provided for @cardsFilterFavorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get cardsFilterFavorites;

  /// No description provided for @cardsFilterAllTags.
  ///
  /// In en, this message translates to:
  /// **'All tags'**
  String get cardsFilterAllTags;

  /// No description provided for @cardsSortName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get cardsSortName;

  /// No description provided for @cardsSortUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated'**
  String get cardsSortUpdated;

  /// No description provided for @cardsCopyNumber.
  ///
  /// In en, this message translates to:
  /// **'Copy card number'**
  String get cardsCopyNumber;

  /// No description provided for @cardsNumberCopied.
  ///
  /// In en, this message translates to:
  /// **'Card number copied'**
  String get cardsNumberCopied;

  /// No description provided for @cardsEditTitleNew.
  ///
  /// In en, this message translates to:
  /// **'New card'**
  String get cardsEditTitleNew;

  /// No description provided for @cardsEditTitleEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit card'**
  String get cardsEditTitleEdit;

  /// No description provided for @cardsSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get cardsSave;

  /// No description provided for @cardsFieldNumber.
  ///
  /// In en, this message translates to:
  /// **'Card number'**
  String get cardsFieldNumber;

  /// No description provided for @cardsFieldExpiry.
  ///
  /// In en, this message translates to:
  /// **'Expiry date (MM/YY)'**
  String get cardsFieldExpiry;

  /// No description provided for @cardsFieldCvv.
  ///
  /// In en, this message translates to:
  /// **'CVV'**
  String get cardsFieldCvv;

  /// No description provided for @cardsFieldHolder.
  ///
  /// In en, this message translates to:
  /// **'Cardholder name'**
  String get cardsFieldHolder;

  /// No description provided for @cardsFieldBank.
  ///
  /// In en, this message translates to:
  /// **'Bank'**
  String get cardsFieldBank;

  /// No description provided for @cardsFieldNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get cardsFieldNotes;

  /// No description provided for @cardsFieldTag.
  ///
  /// In en, this message translates to:
  /// **'Tag'**
  String get cardsFieldTag;

  /// No description provided for @cardsFieldFavorite.
  ///
  /// In en, this message translates to:
  /// **'Favorite'**
  String get cardsFieldFavorite;

  /// No description provided for @cardsValidationLuhn.
  ///
  /// In en, this message translates to:
  /// **'Invalid card number'**
  String get cardsValidationLuhn;

  /// No description provided for @cardsValidationExpiry.
  ///
  /// In en, this message translates to:
  /// **'Use MM/YY format'**
  String get cardsValidationExpiry;

  /// No description provided for @cardsValidationCvv.
  ///
  /// In en, this message translates to:
  /// **'CVV must be 3 or 4 digits'**
  String get cardsValidationCvv;

  /// No description provided for @cardNotFound.
  ///
  /// In en, this message translates to:
  /// **'Card not found'**
  String get cardNotFound;

  /// No description provided for @cardLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load card'**
  String get cardLoadFailed;

  /// No description provided for @cardSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to save card'**
  String get cardSaveFailed;

  /// No description provided for @cardsUnsavedTitle.
  ///
  /// In en, this message translates to:
  /// **'Unsaved changes'**
  String get cardsUnsavedTitle;

  /// No description provided for @cardsUnsavedMessage.
  ///
  /// In en, this message translates to:
  /// **'Save changes before leaving?'**
  String get cardsUnsavedMessage;

  /// No description provided for @cardsUnsavedSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get cardsUnsavedSave;

  /// No description provided for @cardsUnsavedDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get cardsUnsavedDiscard;

  /// No description provided for @cardsUnsavedCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cardsUnsavedCancel;

  /// No description provided for @undoCardDeleted.
  ///
  /// In en, this message translates to:
  /// **'Card deleted'**
  String get undoCardDeleted;

  /// No description provided for @notesTab.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notesTab;

  /// No description provided for @notesSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search notes'**
  String get notesSearchHint;

  /// No description provided for @notesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No notes'**
  String get notesEmptyTitle;

  /// No description provided for @notesEmptyDescription.
  ///
  /// In en, this message translates to:
  /// **'Add your first note'**
  String get notesEmptyDescription;

  /// No description provided for @notesSearchEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing found'**
  String get notesSearchEmptyTitle;

  /// No description provided for @notesSearchEmptyDescription.
  ///
  /// In en, this message translates to:
  /// **'Try changing your search or filters'**
  String get notesSearchEmptyDescription;

  /// No description provided for @notesResetFilters.
  ///
  /// In en, this message translates to:
  /// **'Reset filters'**
  String get notesResetFilters;

  /// No description provided for @notesAdd.
  ///
  /// In en, this message translates to:
  /// **'Add note'**
  String get notesAdd;

  /// No description provided for @notesDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get notesDelete;

  /// No description provided for @notesDeleteAllConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete all notes?'**
  String get notesDeleteAllConfirmTitle;

  /// No description provided for @notesDeleteAllConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Delete all notes?} one{Delete {count} note?} other{Delete {count} notes?}}'**
  String notesDeleteAllConfirmMessage(int count);

  /// No description provided for @notesLoadError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load notes'**
  String get notesLoadError;

  /// No description provided for @notesFilterFavorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get notesFilterFavorites;

  /// No description provided for @notesFilterAllTags.
  ///
  /// In en, this message translates to:
  /// **'All tags'**
  String get notesFilterAllTags;

  /// No description provided for @notesSortName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get notesSortName;

  /// No description provided for @notesSortUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated'**
  String get notesSortUpdated;

  /// No description provided for @notesEditTitleNew.
  ///
  /// In en, this message translates to:
  /// **'New note'**
  String get notesEditTitleNew;

  /// No description provided for @notesEditTitleEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit note'**
  String get notesEditTitleEdit;

  /// No description provided for @notesSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get notesSave;

  /// No description provided for @notesFieldTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get notesFieldTitle;

  /// No description provided for @notesFieldContent.
  ///
  /// In en, this message translates to:
  /// **'Note text'**
  String get notesFieldContent;

  /// No description provided for @notesFieldTag.
  ///
  /// In en, this message translates to:
  /// **'Tag'**
  String get notesFieldTag;

  /// No description provided for @notesFieldFavorite.
  ///
  /// In en, this message translates to:
  /// **'Favorite'**
  String get notesFieldFavorite;

  /// No description provided for @noteNotFound.
  ///
  /// In en, this message translates to:
  /// **'Note not found'**
  String get noteNotFound;

  /// No description provided for @noteLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load note'**
  String get noteLoadFailed;

  /// No description provided for @noteSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to save note'**
  String get noteSaveFailed;

  /// No description provided for @notesUnsavedTitle.
  ///
  /// In en, this message translates to:
  /// **'Unsaved changes'**
  String get notesUnsavedTitle;

  /// No description provided for @notesUnsavedMessage.
  ///
  /// In en, this message translates to:
  /// **'Save changes before leaving?'**
  String get notesUnsavedMessage;

  /// No description provided for @notesUnsavedSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get notesUnsavedSave;

  /// No description provided for @notesUnsavedDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get notesUnsavedDiscard;

  /// No description provided for @notesUnsavedCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get notesUnsavedCancel;

  /// No description provided for @undoNoteDeleted.
  ///
  /// In en, this message translates to:
  /// **'Note deleted'**
  String get undoNoteDeleted;

  /// No description provided for @identitiesTab.
  ///
  /// In en, this message translates to:
  /// **'Profiles'**
  String get identitiesTab;

  /// No description provided for @menu.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get menu;

  /// No description provided for @lock.
  ///
  /// In en, this message translates to:
  /// **'Lock'**
  String get lock;

  /// No description provided for @identitiesSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search for profiles'**
  String get identitiesSearchHint;

  /// No description provided for @identitiesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No profiles'**
  String get identitiesEmptyTitle;

  /// No description provided for @identitiesEmptyDescription.
  ///
  /// In en, this message translates to:
  /// **'Add your first profile'**
  String get identitiesEmptyDescription;

  /// No description provided for @identitiesSearchEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing found'**
  String get identitiesSearchEmptyTitle;

  /// No description provided for @identitiesSearchEmptyDescription.
  ///
  /// In en, this message translates to:
  /// **'Try changing the search or filters'**
  String get identitiesSearchEmptyDescription;

  /// No description provided for @identitiesResetFilters.
  ///
  /// In en, this message translates to:
  /// **'Reset filters'**
  String get identitiesResetFilters;

  /// No description provided for @identitiesAdd.
  ///
  /// In en, this message translates to:
  /// **'Add profile'**
  String get identitiesAdd;

  /// No description provided for @identitiesDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get identitiesDelete;

  /// No description provided for @identitiesDeleteAllConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete all profiles?'**
  String get identitiesDeleteAllConfirmTitle;

  /// No description provided for @identitiesDeleteAllConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Delete all profiles?} one{Delete {count} profile?} few{Delete {count} profile?} many{Delete {count} profiles?} other{Delete {count} of the profile?}}'**
  String identitiesDeleteAllConfirmMessage(int count);

  /// No description provided for @identitiesLoadError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load profiles'**
  String get identitiesLoadError;

  /// No description provided for @identitiesFilterFavorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get identitiesFilterFavorites;

  /// No description provided for @identitiesFilterAllTags.
  ///
  /// In en, this message translates to:
  /// **'All tags'**
  String get identitiesFilterAllTags;

  /// No description provided for @identitiesSortName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get identitiesSortName;

  /// No description provided for @identitiesSortUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated'**
  String get identitiesSortUpdated;

  /// No description provided for @identitiesEditTitleNew.
  ///
  /// In en, this message translates to:
  /// **'New profile'**
  String get identitiesEditTitleNew;

  /// No description provided for @identitiesEditTitleEdit.
  ///
  /// In en, this message translates to:
  /// **'Editing profile'**
  String get identitiesEditTitleEdit;

  /// No description provided for @identitiesSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get identitiesSave;

  /// No description provided for @identitiesSectionPersonal.
  ///
  /// In en, this message translates to:
  /// **'Personal data'**
  String get identitiesSectionPersonal;

  /// No description provided for @identitiesSectionContacts.
  ///
  /// In en, this message translates to:
  /// **'Contacts'**
  String get identitiesSectionContacts;

  /// No description provided for @identitiesSectionDocuments.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get identitiesSectionDocuments;

  /// No description provided for @deleteDocument.
  ///
  /// In en, this message translates to:
  /// **'Delete document'**
  String get deleteDocument;

  /// No description provided for @identitiesSectionAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get identitiesSectionAddress;

  /// No description provided for @identitiesSectionNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get identitiesSectionNotes;

  /// No description provided for @identitiesFieldFirstName.
  ///
  /// In en, this message translates to:
  /// **'First name'**
  String get identitiesFieldFirstName;

  /// No description provided for @identitiesFieldLastName.
  ///
  /// In en, this message translates to:
  /// **'Last name'**
  String get identitiesFieldLastName;

  /// No description provided for @identitiesFieldMiddleName.
  ///
  /// In en, this message translates to:
  /// **'Middle name'**
  String get identitiesFieldMiddleName;

  /// No description provided for @identitiesFieldEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get identitiesFieldEmail;

  /// No description provided for @identitiesFieldPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get identitiesFieldPhone;

  /// No description provided for @identitiesFieldStreet.
  ///
  /// In en, this message translates to:
  /// **'Street'**
  String get identitiesFieldStreet;

  /// No description provided for @identitiesFieldCity.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get identitiesFieldCity;

  /// No description provided for @identitiesFieldRegion.
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get identitiesFieldRegion;

  /// No description provided for @identitiesFieldPostalCode.
  ///
  /// In en, this message translates to:
  /// **'Postal'**
  String get identitiesFieldPostalCode;

  /// No description provided for @identitiesFieldCountry.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get identitiesFieldCountry;

  /// No description provided for @identitiesFieldNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get identitiesFieldNotes;

  /// No description provided for @identitiesFieldTag.
  ///
  /// In en, this message translates to:
  /// **'Tag'**
  String get identitiesFieldTag;

  /// No description provided for @identitiesFieldFavorite.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get identitiesFieldFavorite;

  /// No description provided for @identitiesAddDocument.
  ///
  /// In en, this message translates to:
  /// **'Add document'**
  String get identitiesAddDocument;

  /// No description provided for @identitiesFieldDocNumber.
  ///
  /// In en, this message translates to:
  /// **'Document number'**
  String get identitiesFieldDocNumber;

  /// No description provided for @identitiesFieldDocIssuedBy.
  ///
  /// In en, this message translates to:
  /// **'Issued by'**
  String get identitiesFieldDocIssuedBy;

  /// No description provided for @docTypePassport.
  ///
  /// In en, this message translates to:
  /// **'Passport'**
  String get docTypePassport;

  /// No description provided for @docTypeNationalId.
  ///
  /// In en, this message translates to:
  /// **'Identity document'**
  String get docTypeNationalId;

  /// No description provided for @docTypeDriverLicense.
  ///
  /// In en, this message translates to:
  /// **'Driver\'s license'**
  String get docTypeDriverLicense;

  /// No description provided for @docTypeTaxId.
  ///
  /// In en, this message translates to:
  /// **'Tax identification number'**
  String get docTypeTaxId;

  /// No description provided for @docTypeInsurance.
  ///
  /// In en, this message translates to:
  /// **'Insurance policy'**
  String get docTypeInsurance;

  /// No description provided for @docTypeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get docTypeOther;

  /// No description provided for @identityNotFound.
  ///
  /// In en, this message translates to:
  /// **'Profile not found'**
  String get identityNotFound;

  /// No description provided for @identityLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load profile'**
  String get identityLoadFailed;

  /// No description provided for @identitySaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to save the profile'**
  String get identitySaveFailed;

  /// No description provided for @identitiesUnsavedTitle.
  ///
  /// In en, this message translates to:
  /// **'Unsaved changes'**
  String get identitiesUnsavedTitle;

  /// No description provided for @identitiesUnsavedMessage.
  ///
  /// In en, this message translates to:
  /// **'Save changes before exiting?'**
  String get identitiesUnsavedMessage;

  /// No description provided for @identitiesUnsavedSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get identitiesUnsavedSave;

  /// No description provided for @identitiesUnsavedDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get identitiesUnsavedDiscard;

  /// No description provided for @identitiesUnsavedCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get identitiesUnsavedCancel;

  /// No description provided for @undoIdentityDeleted.
  ///
  /// In en, this message translates to:
  /// **'Profile deleted'**
  String get undoIdentityDeleted;

  /// No description provided for @otpTab.
  ///
  /// In en, this message translates to:
  /// **'OTP'**
  String get otpTab;

  /// No description provided for @otpSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by service or account'**
  String get otpSearchHint;

  /// No description provided for @otpFilterFavorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get otpFilterFavorites;

  /// No description provided for @otpFilterAllTags.
  ///
  /// In en, this message translates to:
  /// **'All tags'**
  String get otpFilterAllTags;

  /// No description provided for @otpSortIssuer.
  ///
  /// In en, this message translates to:
  /// **'By service'**
  String get otpSortIssuer;

  /// No description provided for @otpSortAccount.
  ///
  /// In en, this message translates to:
  /// **'By account'**
  String get otpSortAccount;

  /// No description provided for @otpSortUpdated.
  ///
  /// In en, this message translates to:
  /// **'By update'**
  String get otpSortUpdated;

  /// No description provided for @otpAdd.
  ///
  /// In en, this message translates to:
  /// **'Add account'**
  String get otpAdd;

  /// No description provided for @otpDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get otpDelete;

  /// No description provided for @otpSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get otpSave;

  /// No description provided for @otpLoadError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load OTP accounts'**
  String get otpLoadError;

  /// No description provided for @otpEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No OTP accounts'**
  String get otpEmptyTitle;

  /// No description provided for @otpEmptyDescription.
  ///
  /// In en, this message translates to:
  /// **'Add a two‑factor authentication account'**
  String get otpEmptyDescription;

  /// No description provided for @otpSearchEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing found'**
  String get otpSearchEmptyTitle;

  /// No description provided for @otpSearchEmptyDescription.
  ///
  /// In en, this message translates to:
  /// **'Change the query or reset the filters'**
  String get otpSearchEmptyDescription;

  /// No description provided for @otpResetFilters.
  ///
  /// In en, this message translates to:
  /// **'Reset filters'**
  String get otpResetFilters;

  /// No description provided for @otpDeleteAllConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete accounts?'**
  String get otpDeleteAllConfirmTitle;

  /// No description provided for @otpDeleteAllConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'The following accounts will be deleted: {count}'**
  String otpDeleteAllConfirmMessage(int count);

  /// No description provided for @otpEditTitleNew.
  ///
  /// In en, this message translates to:
  /// **'New OTP account'**
  String get otpEditTitleNew;

  /// No description provided for @otpEditTitleEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit OTP account'**
  String get otpEditTitleEdit;

  /// No description provided for @otpFieldIssuer.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get otpFieldIssuer;

  /// No description provided for @otpFieldAccount.
  ///
  /// In en, this message translates to:
  /// **'Login or email'**
  String get otpFieldAccount;

  /// No description provided for @otpFieldSecret.
  ///
  /// In en, this message translates to:
  /// **'Secret key (Base32)'**
  String get otpFieldSecret;

  /// No description provided for @otpFieldAlgorithm.
  ///
  /// In en, this message translates to:
  /// **'Algorithm'**
  String get otpFieldAlgorithm;

  /// No description provided for @otpFieldDigits.
  ///
  /// In en, this message translates to:
  /// **'Code length'**
  String get otpFieldDigits;

  /// No description provided for @otpFieldPeriod.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get otpFieldPeriod;

  /// No description provided for @otpFieldTag.
  ///
  /// In en, this message translates to:
  /// **'Tag'**
  String get otpFieldTag;

  /// No description provided for @otpFieldFavorite.
  ///
  /// In en, this message translates to:
  /// **'Add to favorites'**
  String get otpFieldFavorite;

  /// No description provided for @otpSecondsSuffix.
  ///
  /// In en, this message translates to:
  /// **'s'**
  String get otpSecondsSuffix;

  /// No description provided for @otpAlgorithmSha1.
  ///
  /// In en, this message translates to:
  /// **'SHA1'**
  String get otpAlgorithmSha1;

  /// No description provided for @otpAlgorithmSha256.
  ///
  /// In en, this message translates to:
  /// **'SHA256'**
  String get otpAlgorithmSha256;

  /// No description provided for @otpAlgorithmSha512.
  ///
  /// In en, this message translates to:
  /// **'SHA512'**
  String get otpAlgorithmSha512;

  /// No description provided for @otpSecretInvalid.
  ///
  /// In en, this message translates to:
  /// **'The secret must be Base32 (A–Z, 2–7), without spaces'**
  String get otpSecretInvalid;

  /// No description provided for @otpCopied.
  ///
  /// In en, this message translates to:
  /// **'Code copied'**
  String get otpCopied;

  /// No description provided for @otpCopyCode.
  ///
  /// In en, this message translates to:
  /// **'Copy code'**
  String get otpCopyCode;

  /// No description provided for @otpCopyAccount.
  ///
  /// In en, this message translates to:
  /// **'Copy login'**
  String get otpCopyAccount;

  /// No description provided for @otpCodeUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Invalid secret'**
  String get otpCodeUnavailable;

  /// No description provided for @otpSecondsLeft.
  ///
  /// In en, this message translates to:
  /// **'Seconds left: {count}'**
  String otpSecondsLeft(int count);

  /// No description provided for @otpScanQr.
  ///
  /// In en, this message translates to:
  /// **'Scan QR'**
  String get otpScanQr;

  /// No description provided for @otpScanQrSoon.
  ///
  /// In en, this message translates to:
  /// **'Under development'**
  String get otpScanQrSoon;

  /// No description provided for @otpNotFound.
  ///
  /// In en, this message translates to:
  /// **'Account not found'**
  String get otpNotFound;

  /// No description provided for @otpLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to open account'**
  String get otpLoadFailed;

  /// No description provided for @otpSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to save the account'**
  String get otpSaveFailed;

  /// No description provided for @otpDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete the account'**
  String get otpDeleteFailed;

  /// No description provided for @otpUnsavedTitle.
  ///
  /// In en, this message translates to:
  /// **'Unsaved changes'**
  String get otpUnsavedTitle;

  /// No description provided for @otpUnsavedMessage.
  ///
  /// In en, this message translates to:
  /// **'Save changes before exiting?'**
  String get otpUnsavedMessage;

  /// No description provided for @otpUnsavedSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get otpUnsavedSave;

  /// No description provided for @otpUnsavedDiscard.
  ///
  /// In en, this message translates to:
  /// **'Do not save'**
  String get otpUnsavedDiscard;

  /// No description provided for @otpUnsavedCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get otpUnsavedCancel;

  /// No description provided for @undoOtpDeleted.
  ///
  /// In en, this message translates to:
  /// **'Account deleted'**
  String get undoOtpDeleted;

  /// No description provided for @passwordsRefreshFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to refresh the list'**
  String get passwordsRefreshFailed;

  /// No description provided for @otpRefreshFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to refresh the list'**
  String get otpRefreshFailed;

  /// No description provided for @cardsRefreshFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to refresh the list'**
  String get cardsRefreshFailed;

  /// No description provided for @notesRefreshFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to refresh the list'**
  String get notesRefreshFailed;

  /// No description provided for @identitiesRefreshFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to refresh the list'**
  String get identitiesRefreshFailed;

  /// No description provided for @passwordDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete the entry'**
  String get passwordDeleteFailed;

  /// No description provided for @cardDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete the card'**
  String get cardDeleteFailed;

  /// No description provided for @noteDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete the note'**
  String get noteDeleteFailed;

  /// No description provided for @identityDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete the identity'**
  String get identityDeleteFailed;

  /// No description provided for @identitiesCopyEmail.
  ///
  /// In en, this message translates to:
  /// **'Copy email'**
  String get identitiesCopyEmail;

  /// No description provided for @identitiesCopyPhone.
  ///
  /// In en, this message translates to:
  /// **'Copy phone'**
  String get identitiesCopyPhone;

  /// No description provided for @historyRefreshFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to refresh the history'**
  String get historyRefreshFailed;

  /// No description provided for @historyRollbackFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to restore the records'**
  String get historyRollbackFailed;

  /// No description provided for @historyRollbackPartial.
  ///
  /// In en, this message translates to:
  /// **'Part of the records could not be restored'**
  String get historyRollbackPartial;

  /// No description provided for @historyDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete the history records'**
  String get historyDeleteFailed;

  /// No description provided for @fieldShow.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get fieldShow;

  /// No description provided for @fieldHide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get fieldHide;

  /// No description provided for @fieldCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get fieldCopy;

  /// No description provided for @fieldClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get fieldClear;

  /// No description provided for @fieldGenerate.
  ///
  /// In en, this message translates to:
  /// **'Generate'**
  String get fieldGenerate;

  /// No description provided for @settingsSecuritySection.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get settingsSecuritySection;

  /// No description provided for @settingsDataSection.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get settingsDataSection;

  /// No description provided for @settingsAboutSection.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAboutSection;

  /// No description provided for @settingsAutoLock.
  ///
  /// In en, this message translates to:
  /// **'Auto-lock'**
  String get settingsAutoLock;

  /// No description provided for @autoLockNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get autoLockNever;

  /// No description provided for @autoLock1Min.
  ///
  /// In en, this message translates to:
  /// **'1 minute'**
  String get autoLock1Min;

  /// No description provided for @autoLock5Min.
  ///
  /// In en, this message translates to:
  /// **'5 minutes'**
  String get autoLock5Min;

  /// No description provided for @autoLock15Min.
  ///
  /// In en, this message translates to:
  /// **'15 minutes'**
  String get autoLock15Min;

  /// No description provided for @autoLock1Hour.
  ///
  /// In en, this message translates to:
  /// **'1 hour'**
  String get autoLock1Hour;

  /// No description provided for @settingsLockOnBackground.
  ///
  /// In en, this message translates to:
  /// **'Lock on background'**
  String get settingsLockOnBackground;

  /// No description provided for @settingsLockOnBackgroundHint.
  ///
  /// In en, this message translates to:
  /// **'Lock immediately when the app goes to background'**
  String get settingsLockOnBackgroundHint;

  /// No description provided for @settingsChangeMasterPassword.
  ///
  /// In en, this message translates to:
  /// **'Change master password'**
  String get settingsChangeMasterPassword;

  /// No description provided for @settingsChangeMasterPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'All data will be re-encrypted with a new key'**
  String get settingsChangeMasterPasswordHint;

  /// No description provided for @settingsExportPasswords.
  ///
  /// In en, this message translates to:
  /// **'Export passwords'**
  String get settingsExportPasswords;

  /// No description provided for @settingsExportPasswordsHint.
  ///
  /// In en, this message translates to:
  /// **'Unencrypted CSV file'**
  String get settingsExportPasswordsHint;

  /// No description provided for @settingsVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String settingsVersion(String version);

  /// No description provided for @settingsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load settings'**
  String get settingsLoadError;

  /// No description provided for @settingsSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to save the setting'**
  String get settingsSaveFailed;

  /// No description provided for @changeMasterPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Change master password'**
  String get changeMasterPasswordTitle;

  /// No description provided for @changeMasterPasswordAction.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get changeMasterPasswordAction;

  /// No description provided for @currentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get currentPassword;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPassword;

  /// No description provided for @repeatNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Repeat new password'**
  String get repeatNewPassword;

  /// No description provided for @passwordSameAsCurrent.
  ///
  /// In en, this message translates to:
  /// **'New password matches the current one'**
  String get passwordSameAsCurrent;

  /// No description provided for @changeMasterPasswordWrongCurrent.
  ///
  /// In en, this message translates to:
  /// **'Wrong current password'**
  String get changeMasterPasswordWrongCurrent;

  /// No description provided for @changeMasterPasswordFailed.
  ///
  /// In en, this message translates to:
  /// **'Password change failed. Data is unchanged'**
  String get changeMasterPasswordFailed;

  /// No description provided for @changeMasterPasswordCritical.
  ///
  /// In en, this message translates to:
  /// **'Password change was interrupted while writing. Keep the app open and retry'**
  String get changeMasterPasswordCritical;

  /// No description provided for @reencryptingVault.
  ///
  /// In en, this message translates to:
  /// **'Re-encrypting vault…'**
  String get reencryptingVault;

  /// No description provided for @masterPasswordChanged.
  ///
  /// In en, this message translates to:
  /// **'Password changed'**
  String get masterPasswordChanged;

  /// No description provided for @exportCsvTitle.
  ///
  /// In en, this message translates to:
  /// **'Export passwords to CSV'**
  String get exportCsvTitle;

  /// No description provided for @exportCsvWarning.
  ///
  /// In en, this message translates to:
  /// **'The file will be saved unencrypted: passwords and notes will be readable in plain text'**
  String get exportCsvWarning;

  /// No description provided for @exportTagSeparator.
  ///
  /// In en, this message translates to:
  /// **'Tag separator'**
  String get exportTagSeparator;

  /// No description provided for @exportSeparatorComma.
  ///
  /// In en, this message translates to:
  /// **'Comma (,)'**
  String get exportSeparatorComma;

  /// No description provided for @exportSeparatorSemicolon.
  ///
  /// In en, this message translates to:
  /// **'Semicolon (;)'**
  String get exportSeparatorSemicolon;

  /// No description provided for @exportSeparatorPipe.
  ///
  /// In en, this message translates to:
  /// **'Pipe (|)'**
  String get exportSeparatorPipe;

  /// No description provided for @exportSeparatorTab.
  ///
  /// In en, this message translates to:
  /// **'Tab'**
  String get exportSeparatorTab;

  /// No description provided for @exportSeparatorCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get exportSeparatorCustom;

  /// No description provided for @exportSeparatorCustomLabel.
  ///
  /// In en, this message translates to:
  /// **'Custom separator'**
  String get exportSeparatorCustomLabel;

  /// No description provided for @exportUtf8Bom.
  ///
  /// In en, this message translates to:
  /// **'UTF-8 BOM'**
  String get exportUtf8Bom;

  /// No description provided for @exportUtf8BomHint.
  ///
  /// In en, this message translates to:
  /// **'For correct opening in Excel'**
  String get exportUtf8BomHint;

  /// No description provided for @exportConfirm.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get exportConfirm;

  /// No description provided for @exportDone.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Exported 0 records} one{Exported {count} record} other{Exported {count} records}}'**
  String exportDone(int count);

  /// No description provided for @exportEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing to export'**
  String get exportEmpty;

  /// No description provided for @exportFailed.
  ///
  /// In en, this message translates to:
  /// **'Export failed'**
  String get exportFailed;

  /// No description provided for @recovery_invalid_mnemonic.
  ///
  /// In en, this message translates to:
  /// **'Invalid recovery phrase.'**
  String get recovery_invalid_mnemonic;

  /// No description provided for @recovery_invalid_shamir_params.
  ///
  /// In en, this message translates to:
  /// **'Invalid recovery share parameters.'**
  String get recovery_invalid_shamir_params;

  /// No description provided for @recovery_split_failed.
  ///
  /// In en, this message translates to:
  /// **'Failed to create recovery shares.'**
  String get recovery_split_failed;

  /// No description provided for @recovery_insufficient_shares.
  ///
  /// In en, this message translates to:
  /// **'Not enough recovery shares provided.'**
  String get recovery_insufficient_shares;

  /// No description provided for @recovery_corrupt_shares.
  ///
  /// In en, this message translates to:
  /// **'Recovery shares are corrupted or incompatible.'**
  String get recovery_corrupt_shares;

  /// No description provided for @recovery_invalid_key.
  ///
  /// In en, this message translates to:
  /// **'Recovery key does not match the vault.'**
  String get recovery_invalid_key;

  /// No description provided for @emergency_access_config_io.
  ///
  /// In en, this message translates to:
  /// **'Cannot read or write emergency access settings.'**
  String get emergency_access_config_io;

  /// No description provided for @emergency_access_config_corrupt.
  ///
  /// In en, this message translates to:
  /// **'Emergency access settings are corrupted.'**
  String get emergency_access_config_corrupt;

  /// No description provided for @emergency_access_invalid_config.
  ///
  /// In en, this message translates to:
  /// **'Emergency access settings contain invalid values.'**
  String get emergency_access_invalid_config;

  /// No description provided for @backupTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup Recovery Phrase'**
  String get backupTitle;

  /// No description provided for @backupWarningWriteDown.
  ///
  /// In en, this message translates to:
  /// **'Write down these 12 words in order. Store them in a safe place. They are the only way to recover your vault if you forget your master password.'**
  String get backupWarningWriteDown;

  /// No description provided for @backupConfirmSaved.
  ///
  /// In en, this message translates to:
  /// **'I have safely stored the recovery phrase'**
  String get backupConfirmSaved;

  /// No description provided for @backupSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to save backup status'**
  String get backupSaveFailed;

  /// No description provided for @backupLoadError.
  ///
  /// In en, this message translates to:
  /// **'Failed to generate recovery phrase'**
  String get backupLoadError;

  /// No description provided for @resetPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset Master Password'**
  String get resetPasswordTitle;

  /// No description provided for @resetPasswordAction.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get resetPasswordAction;

  /// No description provided for @resetPasswordSuccess.
  ///
  /// In en, this message translates to:
  /// **'Master password has been reset. Please sign in with the new password.'**
  String get resetPasswordSuccess;

  /// No description provided for @resetPasswordFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to reset master password'**
  String get resetPasswordFailed;

  /// No description provided for @resetPasswordCritical.
  ///
  /// In en, this message translates to:
  /// **'Critical error during password reset. Contact support.'**
  String get resetPasswordCritical;

  /// No description provided for @recoveryPhraseHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your 12 or 24 words separated by spaces'**
  String get recoveryPhraseHint;

  /// No description provided for @recoveryInvalidMnemonic.
  ///
  /// In en, this message translates to:
  /// **'Recovery phrase must contain 12 or 24 words'**
  String get recoveryInvalidMnemonic;

  /// No description provided for @recoveryInvalidKey.
  ///
  /// In en, this message translates to:
  /// **'Recovery phrase does not match this vault'**
  String get recoveryInvalidKey;

  /// No description provided for @recoveryNotEnoughShares.
  ///
  /// In en, this message translates to:
  /// **'Not enough shares collected'**
  String get recoveryNotEnoughShares;

  /// No description provided for @emergencyAccessSetup.
  ///
  /// In en, this message translates to:
  /// **'Emergency Access'**
  String get emergencyAccessSetup;

  /// No description provided for @emergencyInactivityPeriod.
  ///
  /// In en, this message translates to:
  /// **'Inactivity period (days)'**
  String get emergencyInactivityPeriod;

  /// No description provided for @emergencyDaysLabel.
  ///
  /// In en, this message translates to:
  /// **'{days} days'**
  String emergencyDaysLabel(int days);

  /// No description provided for @emergencyNumberOfShares.
  ///
  /// In en, this message translates to:
  /// **'Number of shares'**
  String get emergencyNumberOfShares;

  /// No description provided for @emergencyThreshold.
  ///
  /// In en, this message translates to:
  /// **'Threshold (shares required to recover)'**
  String get emergencyThreshold;

  /// No description provided for @emergencySharesExplanation.
  ///
  /// In en, this message translates to:
  /// **'Collect {threshold} of {total} shares to recover access.'**
  String emergencySharesExplanation(int threshold, int total);

  /// No description provided for @emergencyGenerateAction.
  ///
  /// In en, this message translates to:
  /// **'Configure and Generate'**
  String get emergencyGenerateAction;

  /// No description provided for @emergencyGenerateFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to generate emergency shares'**
  String get emergencyGenerateFailed;

  /// No description provided for @sharesWarning.
  ///
  /// In en, this message translates to:
  /// **'Collect {threshold} of {total} shares to recover.'**
  String sharesWarning(int threshold, int total);

  /// No description provided for @sharesShareAll.
  ///
  /// In en, this message translates to:
  /// **'Share All'**
  String get sharesShareAll;

  /// No description provided for @sharesShareAllText.
  ///
  /// In en, this message translates to:
  /// **'SafeBox emergency shares ({count} total, {threshold} required). Store each in a separate secure location.'**
  String sharesShareAllText(int count, int threshold);

  /// No description provided for @emergencyRecoveryTitle.
  ///
  /// In en, this message translates to:
  /// **'Emergency Recovery'**
  String get emergencyRecoveryTitle;

  /// No description provided for @emergencyConfigLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load emergency configuration'**
  String get emergencyConfigLoadFailed;

  /// No description provided for @emergencyNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Emergency access is not configured'**
  String get emergencyNotConfigured;

  /// No description provided for @emergencyShareIndex.
  ///
  /// In en, this message translates to:
  /// **'Share #{index}'**
  String emergencyShareIndex(int index);

  /// No description provided for @emergencyShareHint.
  ///
  /// In en, this message translates to:
  /// **'Paste or scan share'**
  String get emergencyShareHint;

  /// No description provided for @emergencyAddShare.
  ///
  /// In en, this message translates to:
  /// **'Add Share'**
  String get emergencyAddShare;

  /// No description provided for @emergencyRestoreAction.
  ///
  /// In en, this message translates to:
  /// **'Restore Access'**
  String get emergencyRestoreAction;

  /// No description provided for @qrScannerNotImplemented.
  ///
  /// In en, this message translates to:
  /// **'QR scanner not implemented yet'**
  String get qrScannerNotImplemented;

  /// No description provided for @scanQrCode.
  ///
  /// In en, this message translates to:
  /// **'Scan QR Code'**
  String get scanQrCode;

  /// No description provided for @settingsRecoverySection.
  ///
  /// In en, this message translates to:
  /// **'Recovery'**
  String get settingsRecoverySection;

  /// No description provided for @settingsBackup.
  ///
  /// In en, this message translates to:
  /// **'Backup Recovery Phrase'**
  String get settingsBackup;

  /// No description provided for @settingsBackupHint.
  ///
  /// In en, this message translates to:
  /// **'Generate and save a 12-word backup phrase'**
  String get settingsBackupHint;

  /// No description provided for @settingsEmergencyAccess.
  ///
  /// In en, this message translates to:
  /// **'Digital Emergency Access'**
  String get settingsEmergencyAccess;

  /// No description provided for @settingsEmergencyAccessHint.
  ///
  /// In en, this message translates to:
  /// **'Configure Shamir shares for trusted contacts'**
  String get settingsEmergencyAccessHint;

  /// No description provided for @settingsResetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset Master Password'**
  String get settingsResetPassword;

  /// No description provided for @settingsResetPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Restore access using recovery phrase'**
  String get settingsResetPasswordHint;

  /// No description provided for @createMasterTitle.
  ///
  /// In en, this message translates to:
  /// **'Create a vault'**
  String get createMasterTitle;

  /// No description provided for @createMasterDescription.
  ///
  /// In en, this message translates to:
  /// **'Come up with a master password. It will encrypt your vault.'**
  String get createMasterDescription;

  /// No description provided for @createMasterAction.
  ///
  /// In en, this message translates to:
  /// **'Create the vault'**
  String get createMasterAction;

  /// No description provided for @createMasterFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to create the vault'**
  String get createMasterFailed;

  /// No description provided for @changingMasterPassword.
  ///
  /// In en, this message translates to:
  /// **'Updating key protection…'**
  String get changingMasterPassword;

  /// No description provided for @splashInitializing.
  ///
  /// In en, this message translates to:
  /// **'Initializing…'**
  String get splashInitializing;

  /// No description provided for @splashSecuring.
  ///
  /// In en, this message translates to:
  /// **'Securing vault…'**
  String get splashSecuring;

  /// No description provided for @splashAlmostReady.
  ///
  /// In en, this message translates to:
  /// **'Almost ready…'**
  String get splashAlmostReady;

  /// No description provided for @skipBackupForNow.
  ///
  /// In en, this message translates to:
  /// **'Skip (remind me later)'**
  String get skipBackupForNow;

  /// No description provided for @settingsBackupDoneHint.
  ///
  /// In en, this message translates to:
  /// **'Recovery phrase saved'**
  String get settingsBackupDoneHint;

  /// No description provided for @settingsBackupPendingHint.
  ///
  /// In en, this message translates to:
  /// **'Recovery phrase not confirmed'**
  String get settingsBackupPendingHint;

  /// No description provided for @recoveryNewMnemonicWarning.
  ///
  /// In en, this message translates to:
  /// **'Access restored. Write down the NEW recovery phrase — the old one no longer works.'**
  String get recoveryNewMnemonicWarning;

  /// No description provided for @recoveryNewMnemonicConfirm.
  ///
  /// In en, this message translates to:
  /// **'I saved the new phrase. Old phrase and shares are destroyed.'**
  String get recoveryNewMnemonicConfirm;

  /// No description provided for @selectShareFileHint.
  ///
  /// In en, this message translates to:
  /// **'Select .txt files with access shares'**
  String get selectShareFileHint;

  /// No description provided for @failedToLoadFile.
  ///
  /// In en, this message translates to:
  /// **'Failed to read file'**
  String get failedToLoadFile;

  /// No description provided for @shareQrs.
  ///
  /// In en, this message translates to:
  /// **'Share QR codes'**
  String get shareQrs;

  /// No description provided for @qrGenerated.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} share generated} other{{count} shares generated}}'**
  String qrGenerated(int count);

  /// No description provided for @shareFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to share'**
  String get shareFailed;

  /// No description provided for @manualShare.
  ///
  /// In en, this message translates to:
  /// **'Manual share'**
  String get manualShare;

  /// No description provided for @manualShareHint.
  ///
  /// In en, this message translates to:
  /// **'Format: index:value'**
  String get manualShareHint;

  /// No description provided for @addShare.
  ///
  /// In en, this message translates to:
  /// **'Add share'**
  String get addShare;

  /// No description provided for @duplicateShareIndex.
  ///
  /// In en, this message translates to:
  /// **'Share with this index is already added'**
  String get duplicateShareIndex;

  /// No description provided for @shareText.
  ///
  /// In en, this message translates to:
  /// **'Share text'**
  String get shareText;

  /// No description provided for @sharePng.
  ///
  /// In en, this message translates to:
  /// **'Share PNG'**
  String get sharePng;

  /// No description provided for @savePng.
  ///
  /// In en, this message translates to:
  /// **'Save PNG'**
  String get savePng;

  /// No description provided for @saveTxt.
  ///
  /// In en, this message translates to:
  /// **'Save as txt'**
  String get saveTxt;

  /// No description provided for @saveFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to save file'**
  String get saveFailed;

  /// No description provided for @emergencyStatusNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Not configured'**
  String get emergencyStatusNotConfigured;

  /// No description provided for @emergencyStatusDisabled.
  ///
  /// In en, this message translates to:
  /// **'Disabled (re-setup required after recovery)'**
  String get emergencyStatusDisabled;

  /// No description provided for @emergencyStatusActive.
  ///
  /// In en, this message translates to:
  /// **'Active: {days} days inactivity, {threshold} of {total} shares'**
  String emergencyStatusActive(int days, int threshold, int total);

  /// No description provided for @emergencyStatusError.
  ///
  /// In en, this message translates to:
  /// **'Failed to read configuration'**
  String get emergencyStatusError;

  /// No description provided for @emergencyRecoveryHelp.
  ///
  /// In en, this message translates to:
  /// **'Enter a new master password and collect the required shares (scan QR, load .txt, or type manually). After recovery you\'ll be asked to save a NEW recovery phrase — the old one stops working.'**
  String get emergencyRecoveryHelp;

  /// No description provided for @resetPasswordHelp.
  ///
  /// In en, this message translates to:
  /// **'Enter your recovery phrase (12 or 24 words) and a new master password. Access will be restored and the old phrase replaced with a new one.'**
  String get resetPasswordHelp;

  /// No description provided for @settingsAppearanceSection.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearanceSection;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get languageSystem;

  /// No description provided for @languageRussian.
  ///
  /// In en, this message translates to:
  /// **'Русский'**
  String get languageRussian;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @settingsBiometrics.
  ///
  /// In en, this message translates to:
  /// **'Biometric unlock'**
  String get settingsBiometrics;

  /// No description provided for @settingsBiometricsHint.
  ///
  /// In en, this message translates to:
  /// **'Face ID or fingerprint instead of the master password'**
  String get settingsBiometricsHint;

  /// No description provided for @biometricsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Not available on this device'**
  String get biometricsUnavailable;

  /// No description provided for @biometricsConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm master password'**
  String get biometricsConfirmTitle;

  /// No description provided for @biometricsConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'The master password will be kept in the device secure storage and protected by biometrics.'**
  String get biometricsConfirmMessage;

  /// No description provided for @biometricsPromptEnable.
  ///
  /// In en, this message translates to:
  /// **'Authenticate to enable biometric unlock'**
  String get biometricsPromptEnable;

  /// No description provided for @biometricSignInHint.
  ///
  /// In en, this message translates to:
  /// **'Confirm your identity to access SafeBox'**
  String get biometricSignInHint;

  /// No description provided for @biometricCancelButton.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get biometricCancelButton;

  /// No description provided for @biometricSignInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to SafeBox'**
  String get biometricSignInTitle;

  /// No description provided for @biometricsEnabledMsg.
  ///
  /// In en, this message translates to:
  /// **'Biometric unlock enabled'**
  String get biometricsEnabledMsg;

  /// No description provided for @biometricsDisabledMsg.
  ///
  /// In en, this message translates to:
  /// **'Biometric unlock disabled'**
  String get biometricsDisabledMsg;

  /// No description provided for @biometricsWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'Wrong master password'**
  String get biometricsWrongPassword;

  /// No description provided for @biometricsCancelled.
  ///
  /// In en, this message translates to:
  /// **'Authentication cancelled'**
  String get biometricsCancelled;

  /// No description provided for @biometricsFailed.
  ///
  /// In en, this message translates to:
  /// **'Authentication failed'**
  String get biometricsFailed;

  /// No description provided for @biometricsLocked.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again later'**
  String get biometricsLocked;

  /// No description provided for @biometricsNotEnabled.
  ///
  /// In en, this message translates to:
  /// **'Biometric unlock is not set up'**
  String get biometricsNotEnabled;

  /// No description provided for @biometricsStale.
  ///
  /// In en, this message translates to:
  /// **'Stored password no longer matches. Biometrics disabled — sign in with the master password'**
  String get biometricsStale;

  /// No description provided for @biometricsStorageFailed.
  ///
  /// In en, this message translates to:
  /// **'Secure storage error'**
  String get biometricsStorageFailed;

  /// No description provided for @masterPasswordChangedBiometricsOff.
  ///
  /// In en, this message translates to:
  /// **'Master password changed. Enable biometrics again'**
  String get masterPasswordChangedBiometricsOff;

  /// No description provided for @loginWithBiometrics.
  ///
  /// In en, this message translates to:
  /// **'Unlock with Face ID / fingerprint'**
  String get loginWithBiometrics;

  /// No description provided for @settingsSecureKeyboard.
  ///
  /// In en, this message translates to:
  /// **'Secure keyboard'**
  String get settingsSecureKeyboard;

  /// No description provided for @settingsImportPasswords.
  ///
  /// In en, this message translates to:
  /// **'Import CSV'**
  String get settingsImportPasswords;

  /// No description provided for @settingsImportPasswordsHint.
  ///
  /// In en, this message translates to:
  /// **'Add entries from a CSV file'**
  String get settingsImportPasswordsHint;

  /// No description provided for @settingsClearData.
  ///
  /// In en, this message translates to:
  /// **'Clear all data'**
  String get settingsClearData;

  /// No description provided for @featureComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get featureComingSoon;

  /// No description provided for @commonConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get commonConfirm;

  /// No description provided for @settingsDeveloper.
  ///
  /// In en, this message translates to:
  /// **'Developer'**
  String get settingsDeveloper;

  /// No description provided for @settingsDeveloperValue.
  ///
  /// In en, this message translates to:
  /// **'AES'**
  String get settingsDeveloperValue;

  /// No description provided for @settingsLicense.
  ///
  /// In en, this message translates to:
  /// **'License'**
  String get settingsLicense;

  /// No description provided for @settingsLicenseValue.
  ///
  /// In en, this message translates to:
  /// **'MIT 2026'**
  String get settingsLicenseValue;

  /// No description provided for @emergencyDisableAction.
  ///
  /// In en, this message translates to:
  /// **'Disable emergency access'**
  String get emergencyDisableAction;

  /// No description provided for @emergencyDisableConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Disable emergency access?'**
  String get emergencyDisableConfirmTitle;

  /// No description provided for @emergencyDisableConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Emergency unlock will be turned off even if the inactivity period has already passed. Shares you already handed out stay with their holders — to make them useless, reset the master password with a new recovery phrase.'**
  String get emergencyDisableConfirmMessage;

  /// No description provided for @emergencyDisabledMsg.
  ///
  /// In en, this message translates to:
  /// **'Emergency access disabled'**
  String get emergencyDisabledMsg;

  /// No description provided for @emergencyDisableFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to disable emergency access'**
  String get emergencyDisableFailed;

  /// No description provided for @import_done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get import_done;

  /// No description provided for @import_more.
  ///
  /// In en, this message translates to:
  /// **'Import another file'**
  String get import_more;

  /// No description provided for @import_pick_hint.
  ///
  /// In en, this message translates to:
  /// **'Pick a CSV file. Columns are detected automatically: title, login, password, url, notes, tags.'**
  String get import_pick_hint;

  /// No description provided for @settingsClipboardClear.
  ///
  /// In en, this message translates to:
  /// **'Clear clipboard'**
  String get settingsClipboardClear;

  /// No description provided for @clipboardClearNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get clipboardClearNever;

  /// No description provided for @clipboardClear10Sec.
  ///
  /// In en, this message translates to:
  /// **'After 10 seconds'**
  String get clipboardClear10Sec;

  /// No description provided for @clipboardClear30Sec.
  ///
  /// In en, this message translates to:
  /// **'After 30 seconds'**
  String get clipboardClear30Sec;

  /// No description provided for @clipboardClear1Min.
  ///
  /// In en, this message translates to:
  /// **'After 1 minute'**
  String get clipboardClear1Min;

  /// No description provided for @clipboardClear2Min.
  ///
  /// In en, this message translates to:
  /// **'After 2 minutes'**
  String get clipboardClear2Min;

  /// No description provided for @otpScanTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan QR code'**
  String get otpScanTitle;

  /// No description provided for @otpScanHint.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at the account QR code'**
  String get otpScanHint;

  /// No description provided for @otpScanTorch.
  ///
  /// In en, this message translates to:
  /// **'Flashlight'**
  String get otpScanTorch;

  /// No description provided for @otpScanTorchUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Flashlight is not available'**
  String get otpScanTorchUnavailable;

  /// No description provided for @otpScanSwitchCamera.
  ///
  /// In en, this message translates to:
  /// **'Switch camera'**
  String get otpScanSwitchCamera;

  /// No description provided for @otpScanPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Camera access denied. Allow it in system settings and try again.'**
  String get otpScanPermissionDenied;

  /// No description provided for @otpScanCameraError.
  ///
  /// In en, this message translates to:
  /// **'Could not start the camera'**
  String get otpScanCameraError;

  /// No description provided for @otpScanUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Scanning is not supported on this device'**
  String get otpScanUnsupported;

  /// No description provided for @otpScanDesktopUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Scanning is available only on mobile'**
  String get otpScanDesktopUnavailable;

  /// No description provided for @otpQrConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Add this account?'**
  String get otpQrConfirmTitle;

  /// No description provided for @otpQrNoSecret.
  ///
  /// In en, this message translates to:
  /// **'The QR code has no secret'**
  String get otpQrNoSecret;

  /// No description provided for @otpQrInvalidSecret.
  ///
  /// In en, this message translates to:
  /// **'The secret in the QR code is invalid'**
  String get otpQrInvalidSecret;

  /// No description provided for @otpQrAdded.
  ///
  /// In en, this message translates to:
  /// **'Account added'**
  String get otpQrAdded;

  /// No description provided for @settingsAccentColor.
  ///
  /// In en, this message translates to:
  /// **'Accent color'**
  String get settingsAccentColor;

  /// No description provided for @accentPurple.
  ///
  /// In en, this message translates to:
  /// **'Purple'**
  String get accentPurple;

  /// No description provided for @accentIndigo.
  ///
  /// In en, this message translates to:
  /// **'Indigo'**
  String get accentIndigo;

  /// No description provided for @accentBlue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get accentBlue;

  /// No description provided for @accentTeal.
  ///
  /// In en, this message translates to:
  /// **'Teal'**
  String get accentTeal;

  /// No description provided for @accentGreen.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get accentGreen;

  /// No description provided for @accentOrange.
  ///
  /// In en, this message translates to:
  /// **'Orange'**
  String get accentOrange;

  /// No description provided for @accentRed.
  ///
  /// In en, this message translates to:
  /// **'Red'**
  String get accentRed;

  /// No description provided for @accentPink.
  ///
  /// In en, this message translates to:
  /// **'Pink'**
  String get accentPink;

  /// No description provided for @syncErrorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Device is unreachable. Check that both devices are on the same network.'**
  String get syncErrorNetwork;

  /// No description provided for @syncErrorTimeout.
  ///
  /// In en, this message translates to:
  /// **'The device did not respond in time. Try again.'**
  String get syncErrorTimeout;

  /// No description provided for @syncErrorProtocol.
  ///
  /// In en, this message translates to:
  /// **'The device sent an invalid response. Update SafeBox on both devices.'**
  String get syncErrorProtocol;

  /// No description provided for @syncErrorCrypto.
  ///
  /// In en, this message translates to:
  /// **'Could not establish a secure channel. Pair the devices again.'**
  String get syncErrorCrypto;

  /// No description provided for @syncErrorStorage.
  ///
  /// In en, this message translates to:
  /// **'Could not save the paired device list.'**
  String get syncErrorStorage;

  /// No description provided for @syncErrorNotRunning.
  ///
  /// In en, this message translates to:
  /// **'Sync is unavailable while the vault is locked.'**
  String get syncErrorNotRunning;

  /// No description provided for @syncErrorNotTrusted.
  ///
  /// In en, this message translates to:
  /// **'This device is not paired yet. Compare the security codes first.'**
  String get syncErrorNotTrusted;

  /// No description provided for @syncErrorPairingExpired.
  ///
  /// In en, this message translates to:
  /// **'Pairing timed out. Start pairing again.'**
  String get syncErrorPairingExpired;

  /// No description provided for @syncErrorPairingRejected.
  ///
  /// In en, this message translates to:
  /// **'Pairing was declined on the other device.'**
  String get syncErrorPairingRejected;

  /// No description provided for @syncErrorPairingBusy.
  ///
  /// In en, this message translates to:
  /// **'Too many pending pairing requests. Wait a minute and try again.'**
  String get syncErrorPairingBusy;

  /// No description provided for @syncErrorSasMismatch.
  ///
  /// In en, this message translates to:
  /// **'Security codes do not match. Pairing was cancelled to prevent an attack.'**
  String get syncErrorSasMismatch;

  /// No description provided for @syncErrorNoSession.
  ///
  /// In en, this message translates to:
  /// **'The secure session was closed on the other device. Reconnecting.'**
  String get syncErrorNoSession;

  /// No description provided for @syncErrorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Sync failed. Try again.'**
  String get syncErrorUnknown;

  /// No description provided for @syncResultStubOk.
  ///
  /// In en, this message translates to:
  /// **'Secure connection established. Data exchange comes in the next update.'**
  String get syncResultStubOk;

  /// No description provided for @syncResultCancelled.
  ///
  /// In en, this message translates to:
  /// **'Sync cancelled.'**
  String get syncResultCancelled;

  /// No description provided for @syncResultNoPairedDevices.
  ///
  /// In en, this message translates to:
  /// **'No paired devices found on this network.'**
  String get syncResultNoPairedDevices;

  /// No description provided for @syncResultOk.
  ///
  /// In en, this message translates to:
  /// **'Sync completed.'**
  String get syncResultOk;

  /// No description provided for @syncResultConflicts.
  ///
  /// In en, this message translates to:
  /// **'Sync completed. Some items were edited on both devices — the newer version won, the other one is saved in History.'**
  String get syncResultConflicts;

  /// No description provided for @syncErrorBusy.
  ///
  /// In en, this message translates to:
  /// **'Another sync is already running. Wait for it to finish.'**
  String get syncErrorBusy;

  /// No description provided for @syncErrorTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The data batch is too large. Try syncing again.'**
  String get syncErrorTooLarge;

  /// No description provided for @syncErrorInterrupted.
  ///
  /// In en, this message translates to:
  /// **'Connection lost during sync. Your changes are saved — sync again later.'**
  String get syncErrorInterrupted;

  /// No description provided for @historyActionConflict.
  ///
  /// In en, this message translates to:
  /// **'Sync conflict'**
  String get historyActionConflict;

  /// No description provided for @syncConflictWinner.
  ///
  /// In en, this message translates to:
  /// **'Kept the version from {device}'**
  String syncConflictWinner(String device);

  /// No description provided for @historyActionUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated'**
  String get historyActionUpdated;

  /// No description provided for @historyActionDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get historyActionDeleted;

  /// No description provided for @syncPeersEmpty.
  ///
  /// In en, this message translates to:
  /// **'No devices found. Both devices must be unlocked and on the same network.'**
  String get syncPeersEmpty;

  /// No description provided for @syncPair.
  ///
  /// In en, this message translates to:
  /// **'Pair'**
  String get syncPair;

  /// No description provided for @syncSync.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get syncSync;

  /// No description provided for @syncSendOnly.
  ///
  /// In en, this message translates to:
  /// **'Send only'**
  String get syncSendOnly;

  /// No description provided for @syncForget.
  ///
  /// In en, this message translates to:
  /// **'Forget device'**
  String get syncForget;

  /// No description provided for @syncPaired.
  ///
  /// In en, this message translates to:
  /// **'paired'**
  String get syncPaired;

  /// No description provided for @syncNotPaired.
  ///
  /// In en, this message translates to:
  /// **'not paired'**
  String get syncNotPaired;

  /// No description provided for @syncPairingTitle.
  ///
  /// In en, this message translates to:
  /// **'Pairing'**
  String get syncPairingTitle;

  /// No description provided for @syncPairingIncoming.
  ///
  /// In en, this message translates to:
  /// **'Incoming pairing request'**
  String get syncPairingIncoming;

  /// No description provided for @syncPairingOutgoing.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the other device'**
  String get syncPairingOutgoing;

  /// No description provided for @syncPairingCode.
  ///
  /// In en, this message translates to:
  /// **'Security code'**
  String get syncPairingCode;

  /// No description provided for @syncPairingCompare.
  ///
  /// In en, this message translates to:
  /// **'Confirm only if the same code is shown on both devices.'**
  String get syncPairingCompare;

  /// No description provided for @syncPairingApprove.
  ///
  /// In en, this message translates to:
  /// **'Codes match'**
  String get syncPairingApprove;

  /// No description provided for @syncPairingReject.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get syncPairingReject;

  /// No description provided for @syncPairedOk.
  ///
  /// In en, this message translates to:
  /// **'Device paired.'**
  String get syncPairedOk;

  /// No description provided for @syncDeviceForgotten.
  ///
  /// In en, this message translates to:
  /// **'Device removed from trusted list.'**
  String get syncDeviceForgotten;

  /// No description provided for @syncRestarted.
  ///
  /// In en, this message translates to:
  /// **'Sync service restarted.'**
  String get syncRestarted;

  /// No description provided for @syncReportApplied.
  ///
  /// In en, this message translates to:
  /// **'Applied'**
  String get syncReportApplied;

  /// No description provided for @syncReportSkipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get syncReportSkipped;

  /// No description provided for @syncReportPurged.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get syncReportPurged;

  /// No description provided for @syncRestart.
  ///
  /// In en, this message translates to:
  /// **'Restart'**
  String get syncRestart;

  /// No description provided for @syncLogs.
  ///
  /// In en, this message translates to:
  /// **'Logs'**
  String get syncLogs;

  /// No description provided for @debugLogsTitle.
  ///
  /// In en, this message translates to:
  /// **'Logs'**
  String get debugLogsTitle;

  /// No description provided for @debugLogsClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get debugLogsClear;

  /// No description provided for @debugLogsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No log entries'**
  String get debugLogsEmpty;

  /// No description provided for @syncPairingTimeLeft.
  ///
  /// In en, this message translates to:
  /// **'{seconds}s left'**
  String syncPairingTimeLeft(int seconds);

  /// No description provided for @syncErrorTrustRevoked.
  ///
  /// In en, this message translates to:
  /// **'The other device cancelled the pairing. Pair the devices again to sync.'**
  String get syncErrorTrustRevoked;

  /// No description provided for @syncPairingCancelled.
  ///
  /// In en, this message translates to:
  /// **'Pairing cancelled.'**
  String get syncPairingCancelled;

  /// No description provided for @syncPairingAutoEstablished.
  ///
  /// In en, this message translates to:
  /// **'The device already trusts us — pairing established immediately.'**
  String get syncPairingAutoEstablished;

  /// No description provided for @historyActionAddedBySync.
  ///
  /// In en, this message translates to:
  /// **'Added by sync'**
  String get historyActionAddedBySync;

  /// No description provided for @historyActionUpdatedBySync.
  ///
  /// In en, this message translates to:
  /// **'Updated by sync'**
  String get historyActionUpdatedBySync;

  /// No description provided for @historyActionDeletedBySync.
  ///
  /// In en, this message translates to:
  /// **'Deleted by sync'**
  String get historyActionDeletedBySync;

  /// No description provided for @syncReportImported.
  ///
  /// In en, this message translates to:
  /// **'Added: {count}'**
  String syncReportImported(int count);

  /// No description provided for @syncReportUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated: {count}'**
  String syncReportUpdated(int count);

  /// No description provided for @syncReportDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted: {count}'**
  String syncReportDeleted(int count);

  /// No description provided for @syncReportSkippedSelf.
  ///
  /// In en, this message translates to:
  /// **'Own (echo): {count}'**
  String syncReportSkippedSelf(int count);

  /// No description provided for @syncReportSkippedDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicates: {count}'**
  String syncReportSkippedDuplicate(int count);

  /// No description provided for @syncReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync report'**
  String get syncReportTitle;

  /// No description provided for @syncReportConflicts.
  ///
  /// In en, this message translates to:
  /// **'Conflicts'**
  String get syncReportConflicts;

  /// No description provided for @syncReportPushed.
  ///
  /// In en, this message translates to:
  /// **'Sent: {count}'**
  String syncReportPushed(int count);

  /// No description provided for @trayOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get trayOpen;

  /// No description provided for @trayLock.
  ///
  /// In en, this message translates to:
  /// **'Lock'**
  String get trayLock;

  /// No description provided for @trayExit.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get trayExit;

  /// No description provided for @settingsCloseToTray.
  ///
  /// In en, this message translates to:
  /// **'Minimize to tray on close'**
  String get settingsCloseToTray;

  /// No description provided for @settingsCloseToTrayHint.
  ///
  /// In en, this message translates to:
  /// **'The close button hides the window; exit via the tray menu'**
  String get settingsCloseToTrayHint;

  /// No description provided for @syncNotificationCompleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync complete'**
  String get syncNotificationCompleteTitle;

  /// No description provided for @syncNotificationCompleteTitlePeer.
  ///
  /// In en, this message translates to:
  /// **'Sync with {peer} complete'**
  String syncNotificationCompleteTitlePeer(String peer);

  /// No description provided for @syncNotificationCompleteBody.
  ///
  /// In en, this message translates to:
  /// **'Imported: {imported} · Updated: {updated} · Deleted: {deleted}'**
  String syncNotificationCompleteBody(int imported, int updated, int deleted);

  /// No description provided for @syncNotificationErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync failed'**
  String get syncNotificationErrorTitle;

  /// No description provided for @settingsScreenshotProtection.
  ///
  /// In en, this message translates to:
  /// **'Screenshot protection'**
  String get settingsScreenshotProtection;

  /// No description provided for @settingsScreenshotProtectionHint.
  ///
  /// In en, this message translates to:
  /// **'Screenshots and screen recording are blocked; content is hidden in the recent apps view'**
  String get settingsScreenshotProtectionHint;

  /// No description provided for @securityAnalysisTitle.
  ///
  /// In en, this message translates to:
  /// **'Security Analysis'**
  String get securityAnalysisTitle;

  /// No description provided for @securityTotalItems.
  ///
  /// In en, this message translates to:
  /// **'Checked {count} items'**
  String securityTotalItems(int count);

  /// No description provided for @securitySectionWeak.
  ///
  /// In en, this message translates to:
  /// **'Weak passwords'**
  String get securitySectionWeak;

  /// No description provided for @securitySectionReused.
  ///
  /// In en, this message translates to:
  /// **'Reused passwords'**
  String get securitySectionReused;

  /// No description provided for @securitySectionCompromised.
  ///
  /// In en, this message translates to:
  /// **'Found in known leaks'**
  String get securitySectionCompromised;

  /// No description provided for @securitySectionOld.
  ///
  /// In en, this message translates to:
  /// **'Older than 180 days'**
  String get securitySectionOld;

  /// No description provided for @securityGoToEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get securityGoToEdit;

  /// No description provided for @securityRecommendationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Recommendations'**
  String get securityRecommendationsTitle;

  /// No description provided for @securityRecWeak.
  ///
  /// In en, this message translates to:
  /// **'Use a longer password with mixed case, digits and symbols.'**
  String get securityRecWeak;

  /// No description provided for @securityRecReused.
  ///
  /// In en, this message translates to:
  /// **'Never reuse the same password on different sites.'**
  String get securityRecReused;

  /// No description provided for @securityRecCompromised.
  ///
  /// In en, this message translates to:
  /// **'Change passwords that appear in public leak databases immediately.'**
  String get securityRecCompromised;

  /// No description provided for @securityRecOld.
  ///
  /// In en, this message translates to:
  /// **'Rotate passwords for critical accounts at least every 6 months.'**
  String get securityRecOld;

  /// No description provided for @settingsSecurityAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Security analysis'**
  String get settingsSecurityAnalysis;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @securityGoodPasswords.
  ///
  /// In en, this message translates to:
  /// **'{good} of {total} secure'**
  String securityGoodPasswords(int good, int total);

  /// No description provided for @loginWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'Wrong password'**
  String get loginWrongPassword;

  /// No description provided for @loginLockedOut.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again in {time}'**
  String loginLockedOut(String time);

  /// No description provided for @loginRetrySeconds.
  ///
  /// In en, this message translates to:
  /// **'{seconds, plural, one{{seconds} second} other{{seconds} seconds}}'**
  String loginRetrySeconds(int seconds);

  /// No description provided for @loginRetryClock.
  ///
  /// In en, this message translates to:
  /// **'{minutes}:{seconds}'**
  String loginRetryClock(String minutes, String seconds);

  /// No description provided for @loginAttemptsLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} attempt left before lockout} other{{count} attempts left before lockout}}'**
  String loginAttemptsLeft(int count);

  /// No description provided for @masterPasswordStrengthWeak.
  ///
  /// In en, this message translates to:
  /// **'Weak'**
  String get masterPasswordStrengthWeak;

  /// No description provided for @masterPasswordStrengthMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get masterPasswordStrengthMedium;

  /// No description provided for @masterPasswordStrengthStrong.
  ///
  /// In en, this message translates to:
  /// **'Strong'**
  String get masterPasswordStrengthStrong;

  /// No description provided for @masterPasswordWeakWarning.
  ///
  /// In en, this message translates to:
  /// **'Your password is too simple. We recommend 12+ characters with digits and special characters'**
  String get masterPasswordWeakWarning;

  /// No description provided for @settingsMasterPasswordWeak.
  ///
  /// In en, this message translates to:
  /// **'Master password is too simple'**
  String get settingsMasterPasswordWeak;

  /// No description provided for @settingsMasterPasswordWeakHint.
  ///
  /// In en, this message translates to:
  /// **'We recommend 12+ characters with digits and special characters'**
  String get settingsMasterPasswordWeakHint;

  /// No description provided for @settingsMasterPasswordWeakAction.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get settingsMasterPasswordWeakAction;

  /// No description provided for @vaultAddEntry.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get vaultAddEntry;

  /// No description provided for @searchAction.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchAction;

  /// No description provided for @commandPaletteHint.
  ///
  /// In en, this message translates to:
  /// **'Search all entries…'**
  String get commandPaletteHint;

  /// No description provided for @commandPaletteEmptyQueryTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick search'**
  String get commandPaletteEmptyQueryTitle;

  /// No description provided for @commandPaletteEmptyQueryDescription.
  ///
  /// In en, this message translates to:
  /// **'Type a title, login, URL or tag. Secrets are not indexed.'**
  String get commandPaletteEmptyQueryDescription;

  /// No description provided for @commandPaletteNoResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'No results'**
  String get commandPaletteNoResultsTitle;

  /// No description provided for @commandPaletteNoResultsDescription.
  ///
  /// In en, this message translates to:
  /// **'Try a different query.'**
  String get commandPaletteNoResultsDescription;

  /// No description provided for @commandPaletteLoadError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load entries'**
  String get commandPaletteLoadError;

  /// No description provided for @commandPaletteCloseHint.
  ///
  /// In en, this message translates to:
  /// **'Esc to close'**
  String get commandPaletteCloseHint;

  /// No description provided for @vaultTypePassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get vaultTypePassword;

  /// No description provided for @vaultTypeCard.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get vaultTypeCard;

  /// No description provided for @vaultTypeNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get vaultTypeNote;

  /// No description provided for @vaultTypeIdentity.
  ///
  /// In en, this message translates to:
  /// **'Identity'**
  String get vaultTypeIdentity;

  /// No description provided for @vaultTypeOtp.
  ///
  /// In en, this message translates to:
  /// **'OTP'**
  String get vaultTypeOtp;

  /// No description provided for @integrityCheckTitle.
  ///
  /// In en, this message translates to:
  /// **'Integrity check'**
  String get integrityCheckTitle;

  /// No description provided for @integrityCheckSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Vault file diagnostics'**
  String get integrityCheckSubtitle;

  /// No description provided for @integrityRerun.
  ///
  /// In en, this message translates to:
  /// **'Run again'**
  String get integrityRerun;

  /// No description provided for @integritySummary.
  ///
  /// In en, this message translates to:
  /// **'Passed: {ok} of {total}'**
  String integritySummary(int ok, int total);

  /// No description provided for @integrityFailedCount.
  ///
  /// In en, this message translates to:
  /// **'Failed: {count}'**
  String integrityFailedCount(int count);

  /// No description provided for @integrityWarningCount.
  ///
  /// In en, this message translates to:
  /// **'Warnings: {count}'**
  String integrityWarningCount(int count);

  /// No description provided for @integrityLoadError.
  ///
  /// In en, this message translates to:
  /// **'Check failed'**
  String get integrityLoadError;

  /// No description provided for @integrityStatusOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get integrityStatusOk;

  /// No description provided for @integrityStatusWarning.
  ///
  /// In en, this message translates to:
  /// **'Warning'**
  String get integrityStatusWarning;

  /// No description provided for @integrityStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get integrityStatusFailed;

  /// No description provided for @integrityStatusSkipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get integrityStatusSkipped;

  /// No description provided for @integrityReasonLocked.
  ///
  /// In en, this message translates to:
  /// **'Vault is locked'**
  String get integrityReasonLocked;

  /// No description provided for @integrityReasonMissing.
  ///
  /// In en, this message translates to:
  /// **'File is missing'**
  String get integrityReasonMissing;

  /// No description provided for @integrityReasonUnused.
  ///
  /// In en, this message translates to:
  /// **'Not used'**
  String get integrityReasonUnused;

  /// No description provided for @integrityReasonEmpty.
  ///
  /// In en, this message translates to:
  /// **'File is empty'**
  String get integrityReasonEmpty;

  /// No description provided for @integrityReasonReadFailed.
  ///
  /// In en, this message translates to:
  /// **'Read failed'**
  String get integrityReasonReadFailed;

  /// No description provided for @integrityReasonDecryptFailed.
  ///
  /// In en, this message translates to:
  /// **'Decryption failed'**
  String get integrityReasonDecryptFailed;

  /// No description provided for @integrityReasonJsonInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid JSON'**
  String get integrityReasonJsonInvalid;

  /// No description provided for @integrityReasonBackupUsed.
  ///
  /// In en, this message translates to:
  /// **'Primary file is damaged, backup is readable'**
  String get integrityReasonBackupUsed;

  /// No description provided for @integrityReasonMetaInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid vault metadata'**
  String get integrityReasonMetaInvalid;

  /// No description provided for @integrityReasonMacInvalid.
  ///
  /// In en, this message translates to:
  /// **'File signature mismatch'**
  String get integrityReasonMacInvalid;

  /// No description provided for @integrityReasonKeystoreUnavailable.
  ///
  /// In en, this message translates to:
  /// **'System keystore unavailable'**
  String get integrityReasonKeystoreUnavailable;

  /// No description provided for @integrityReasonNotInitialized.
  ///
  /// In en, this message translates to:
  /// **'Not initialized yet'**
  String get integrityReasonNotInitialized;

  /// No description provided for @integrityReasonTampered.
  ///
  /// In en, this message translates to:
  /// **'File removed while signing key exists'**
  String get integrityReasonTampered;

  /// No description provided for @integrityReasonOrphanTemp.
  ///
  /// In en, this message translates to:
  /// **'Leftover temporary file'**
  String get integrityReasonOrphanTemp;

  /// No description provided for @integrityReasonBackupPresent.
  ///
  /// In en, this message translates to:
  /// **'.bak backup present'**
  String get integrityReasonBackupPresent;

  /// No description provided for @masterPasswordReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Time to change your master password'**
  String get masterPasswordReminderTitle;

  /// No description provided for @masterPasswordReminderMessage.
  ///
  /// In en, this message translates to:
  /// **'The master password has not been changed for {days} days. Regular rotation reduces risk.'**
  String masterPasswordReminderMessage(int days);

  /// No description provided for @masterPasswordReminderWeakMessage.
  ///
  /// In en, this message translates to:
  /// **'The master password is weak and has not been changed for {days} days. Change it as soon as possible.'**
  String masterPasswordReminderWeakMessage(int days);

  /// No description provided for @masterPasswordReminderChange.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get masterPasswordReminderChange;

  /// No description provided for @masterPasswordReminderLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get masterPasswordReminderLater;

  /// No description provided for @settingsExportArchive.
  ///
  /// In en, this message translates to:
  /// **'Export to archive'**
  String get settingsExportArchive;

  /// No description provided for @exportArchiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Export to encrypted archive'**
  String get exportArchiveTitle;

  /// No description provided for @exportArchivePassword.
  ///
  /// In en, this message translates to:
  /// **'Archive password'**
  String get exportArchivePassword;

  /// No description provided for @exportArchivePasswordRepeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat archive password'**
  String get exportArchivePasswordRepeat;

  /// No description provided for @exportArchivePasswordHint.
  ///
  /// In en, this message translates to:
  /// **'The archive password is unrelated to the master password. Remember it — there is no recovery.'**
  String get exportArchivePasswordHint;

  /// No description provided for @exportArchiveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get exportArchiveConfirm;

  /// No description provided for @exportArchiveDone.
  ///
  /// In en, this message translates to:
  /// **'Exported {count} entries to {fileName}'**
  String exportArchiveDone(int count, String fileName);

  /// No description provided for @settingsClearDataHint.
  ///
  /// In en, this message translates to:
  /// **'Delete all entries, settings and keys'**
  String get settingsClearDataHint;

  /// No description provided for @resetDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear data'**
  String get resetDataTitle;

  /// No description provided for @resetDataWarning.
  ///
  /// In en, this message translates to:
  /// **'All entries and history, the master password and mnemonic, settings, paired devices and sync state will be permanently deleted. This cannot be undone.'**
  String get resetDataWarning;

  /// No description provided for @resetDataBackupHint.
  ///
  /// In en, this message translates to:
  /// **'Make sure you have a recovery kit or an export: there will be nothing to restore from.'**
  String get resetDataBackupHint;

  /// No description provided for @resetDataPhrase.
  ///
  /// In en, this message translates to:
  /// **'DELETE'**
  String get resetDataPhrase;

  /// No description provided for @resetDataConfirmLabel.
  ///
  /// In en, this message translates to:
  /// **'Type {phrase} to confirm'**
  String resetDataConfirmLabel(String phrase);

  /// No description provided for @resetDataPhraseMismatch.
  ///
  /// In en, this message translates to:
  /// **'Phrase does not match'**
  String get resetDataPhraseMismatch;

  /// No description provided for @resetDataAction.
  ///
  /// In en, this message translates to:
  /// **'Delete everything'**
  String get resetDataAction;

  /// No description provided for @resetDataFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to clear data'**
  String get resetDataFailed;

  /// No description provided for @secureFieldHint.
  ///
  /// In en, this message translates to:
  /// **'Secure input: suggestions and learning disabled'**
  String get secureFieldHint;

  /// No description provided for @detailSelectTitle.
  ///
  /// In en, this message translates to:
  /// **'Select an item to view and edit it here'**
  String get detailSelectTitle;

  /// No description provided for @generatorModePassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get generatorModePassword;

  /// No description provided for @generatorModePassphrase.
  ///
  /// In en, this message translates to:
  /// **'Passphrase'**
  String get generatorModePassphrase;

  /// No description provided for @passphraseWordCount.
  ///
  /// In en, this message translates to:
  /// **'Words: {count}'**
  String passphraseWordCount(int count);

  /// No description provided for @passphraseEntropy.
  ///
  /// In en, this message translates to:
  /// **'Entropy ≈ {bits} bits'**
  String passphraseEntropy(int bits);

  /// No description provided for @passphraseSeparator.
  ///
  /// In en, this message translates to:
  /// **'Separator'**
  String get passphraseSeparator;

  /// No description provided for @passphraseSeparatorDash.
  ///
  /// In en, this message translates to:
  /// **'Hyphen (-)'**
  String get passphraseSeparatorDash;

  /// No description provided for @passphraseSeparatorSpace.
  ///
  /// In en, this message translates to:
  /// **'Space'**
  String get passphraseSeparatorSpace;

  /// No description provided for @passphraseSeparatorDot.
  ///
  /// In en, this message translates to:
  /// **'Dot (.)'**
  String get passphraseSeparatorDot;

  /// No description provided for @passphraseSeparatorComma.
  ///
  /// In en, this message translates to:
  /// **'Comma (,)'**
  String get passphraseSeparatorComma;

  /// No description provided for @passphraseCapitalize.
  ///
  /// In en, this message translates to:
  /// **'Capitalize words'**
  String get passphraseCapitalize;

  /// No description provided for @passphraseAddNumber.
  ///
  /// In en, this message translates to:
  /// **'Append a digit'**
  String get passphraseAddNumber;

  /// No description provided for @syncQrShow.
  ///
  /// In en, this message translates to:
  /// **'Show QR'**
  String get syncQrShow;

  /// No description provided for @syncQrScan.
  ///
  /// In en, this message translates to:
  /// **'Scan QR'**
  String get syncQrScan;

  /// No description provided for @syncQrImport.
  ///
  /// In en, this message translates to:
  /// **'Import QR image'**
  String get syncQrImport;

  /// No description provided for @syncQrShowTitle.
  ///
  /// In en, this message translates to:
  /// **'Pairing QR code'**
  String get syncQrShowTitle;

  /// No description provided for @syncQrShowHint.
  ///
  /// In en, this message translates to:
  /// **'Scan this code on the other device'**
  String get syncQrShowHint;

  /// No description provided for @syncQrRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh code'**
  String get syncQrRefresh;

  /// No description provided for @syncQrScanTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan QR code'**
  String get syncQrScanTitle;

  /// No description provided for @syncQrScanHint.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at a SafeBox pairing QR code'**
  String get syncQrScanHint;

  /// No description provided for @syncQrImportTitle.
  ///
  /// In en, this message translates to:
  /// **'Import QR code'**
  String get syncQrImportTitle;

  /// No description provided for @syncQrImportHint.
  ///
  /// In en, this message translates to:
  /// **'Choose an image with a SafeBox pairing QR code'**
  String get syncQrImportHint;

  /// No description provided for @syncQrImportPick.
  ///
  /// In en, this message translates to:
  /// **'Choose image'**
  String get syncQrImportPick;

  /// No description provided for @syncQrInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid QR code'**
  String get syncQrInvalid;

  /// Snackbar after scanning a trusted device; action button offers Sync
  ///
  /// In en, this message translates to:
  /// **'Already paired with {alias}'**
  String syncQrAlreadyPaired(String alias);

  /// No description provided for @syncQrKeyMismatch.
  ///
  /// In en, this message translates to:
  /// **'The device key does not match the trusted key'**
  String get syncQrKeyMismatch;

  /// No description provided for @syncQrFingerprintMismatch.
  ///
  /// In en, this message translates to:
  /// **'The device at this address does not match the QR code'**
  String get syncQrFingerprintMismatch;

  /// No description provided for @syncQrTorch.
  ///
  /// In en, this message translates to:
  /// **'Toggle flashlight'**
  String get syncQrTorch;

  /// No description provided for @syncQrTorchUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Flashlight is not available'**
  String get syncQrTorchUnavailable;

  /// No description provided for @syncQrSwitchCamera.
  ///
  /// In en, this message translates to:
  /// **'Switch camera'**
  String get syncQrSwitchCamera;

  /// No description provided for @syncQrCameraError.
  ///
  /// In en, this message translates to:
  /// **'Camera error'**
  String get syncQrCameraError;

  /// No description provided for @syncQrPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Camera permission denied'**
  String get syncQrPermissionDenied;

  /// No description provided for @syncQrUnsupported.
  ///
  /// In en, this message translates to:
  /// **'QR scanning is not supported on this device'**
  String get syncQrUnsupported;

  /// No description provided for @shareAction.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shareAction;

  /// No description provided for @shareTitle.
  ///
  /// In en, this message translates to:
  /// **'Share the post'**
  String get shareTitle;

  /// No description provided for @shareKeyLabel.
  ///
  /// In en, this message translates to:
  /// **'Decryption key'**
  String get shareKeyLabel;

  /// No description provided for @shareCopyKey.
  ///
  /// In en, this message translates to:
  /// **'Copy the key'**
  String get shareCopyKey;

  /// No description provided for @shareKeyCopied.
  ///
  /// In en, this message translates to:
  /// **'The key has been copied'**
  String get shareKeyCopied;

  /// No description provided for @shareWarning.
  ///
  /// In en, this message translates to:
  /// **'Please share the key separately from the QR code. The code is valid for {minutes} minutes.'**
  String shareWarning(int minutes);

  /// No description provided for @shareExpiresIn.
  ///
  /// In en, this message translates to:
  /// **'Expires in {time}'**
  String shareExpiresIn(String time);

  /// No description provided for @shareClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get shareClose;

  /// No description provided for @shareRetry.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get shareRetry;

  /// No description provided for @shareGenerateFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to create QR code'**
  String get shareGenerateFailed;

  /// No description provided for @shareTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Entry is too large for QR code'**
  String get shareTooLarge;

  /// No description provided for @shareReceiveEntry.
  ///
  /// In en, this message translates to:
  /// **'Get QR record'**
  String get shareReceiveEntry;

  /// No description provided for @shareReceiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Get QR record'**
  String get shareReceiveTitle;

  /// No description provided for @shareKeyField.
  ///
  /// In en, this message translates to:
  /// **'Decryption key'**
  String get shareKeyField;

  /// No description provided for @shareScanQr.
  ///
  /// In en, this message translates to:
  /// **'Scan QR'**
  String get shareScanQr;

  /// No description provided for @shareScanTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan QR'**
  String get shareScanTitle;

  /// No description provided for @shareQrCaptured.
  ///
  /// In en, this message translates to:
  /// **'QR code received'**
  String get shareQrCaptured;

  /// No description provided for @shareQrDataField.
  ///
  /// In en, this message translates to:
  /// **'QR Code data (base64)'**
  String get shareQrDataField;

  /// No description provided for @shareUseQrData.
  ///
  /// In en, this message translates to:
  /// **'Use data'**
  String get shareUseQrData;

  /// No description provided for @shareDecrypt.
  ///
  /// In en, this message translates to:
  /// **'Decrypt'**
  String get shareDecrypt;

  /// No description provided for @sharePreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get sharePreviewTitle;

  /// No description provided for @shareSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get shareSave;

  /// No description provided for @shareSaved.
  ///
  /// In en, this message translates to:
  /// **'Record saved'**
  String get shareSaved;

  /// No description provided for @shareSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Not the record could be saved'**
  String get shareSaveFailed;

  /// No description provided for @shareExpired.
  ///
  /// In en, this message translates to:
  /// **'QR code expired'**
  String get shareExpired;

  /// No description provided for @shareWrongKey.
  ///
  /// In en, this message translates to:
  /// **'Invalid key or corrupted QR code'**
  String get shareWrongKey;

  /// No description provided for @shareInvalidQr.
  ///
  /// In en, this message translates to:
  /// **'Incorrect QR code'**
  String get shareInvalidQr;

  /// No description provided for @shareQrCameraError.
  ///
  /// In en, this message translates to:
  /// **'Camera unavailable'**
  String get shareQrCameraError;

  /// No description provided for @shareTypePassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get shareTypePassword;

  /// No description provided for @shareTypeCard.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get shareTypeCard;

  /// No description provided for @shareTypeNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get shareTypeNote;

  /// No description provided for @shareTypeIdentity.
  ///
  /// In en, this message translates to:
  /// **'Personal data'**
  String get shareTypeIdentity;

  /// No description provided for @shareTypeOtp.
  ///
  /// In en, this message translates to:
  /// **'OTP account'**
  String get shareTypeOtp;

  /// No description provided for @settingsExportCsv.
  ///
  /// In en, this message translates to:
  /// **'Export to CSV'**
  String get settingsExportCsv;

  /// No description provided for @settingsExportCsvHint.
  ///
  /// In en, this message translates to:
  /// **'Passwords, cards, notes, identities or OTP'**
  String get settingsExportCsvHint;

  /// No description provided for @settingsImportCsv.
  ///
  /// In en, this message translates to:
  /// **'Import from CSV'**
  String get settingsImportCsv;

  /// No description provided for @settingsImportCsvHint.
  ///
  /// In en, this message translates to:
  /// **'Add records of the selected type from a file'**
  String get settingsImportCsvHint;

  /// No description provided for @exportEntityType.
  ///
  /// In en, this message translates to:
  /// **'Record type'**
  String get exportEntityType;

  /// No description provided for @importEntityType.
  ///
  /// In en, this message translates to:
  /// **'Record type'**
  String get importEntityType;

  /// No description provided for @entityTypePassword.
  ///
  /// In en, this message translates to:
  /// **'Passwords'**
  String get entityTypePassword;

  /// No description provided for @entityTypeCard.
  ///
  /// In en, this message translates to:
  /// **'Cards'**
  String get entityTypeCard;

  /// No description provided for @entityTypeNote.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get entityTypeNote;

  /// No description provided for @entityTypeIdentity.
  ///
  /// In en, this message translates to:
  /// **'Identities'**
  String get entityTypeIdentity;

  /// No description provided for @entityTypeOtp.
  ///
  /// In en, this message translates to:
  /// **'OTP'**
  String get entityTypeOtp;

  /// No description provided for @exportFieldSeparator.
  ///
  /// In en, this message translates to:
  /// **'CSV field separator'**
  String get exportFieldSeparator;

  /// No description provided for @exportSeparatorInvalid.
  ///
  /// In en, this message translates to:
  /// **'Quotes and line breaks are not allowed'**
  String get exportSeparatorInvalid;

  /// No description provided for @importArchiveTypeMismatch.
  ///
  /// In en, this message translates to:
  /// **'The archive contains a different record type. Select the correct type and retry.'**
  String get importArchiveTypeMismatch;

  /// No description provided for @settingsExportArchiveHint.
  ///
  /// In en, this message translates to:
  /// **'Selected record type into an encrypted ZIP'**
  String get settingsExportArchiveHint;

  /// No description provided for @exportArchiveWarning.
  ///
  /// In en, this message translates to:
  /// **'The archive contains records of the selected type. The archive password cannot be recovered — keep it separately.'**
  String get exportArchiveWarning;

  /// No description provided for @settingsImportArchive.
  ///
  /// In en, this message translates to:
  /// **'Import from archive'**
  String get settingsImportArchive;

  /// No description provided for @settingsImportArchiveHint.
  ///
  /// In en, this message translates to:
  /// **'Restore records from an encrypted archive'**
  String get settingsImportArchiveHint;

  /// No description provided for @importArchiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Import from archive'**
  String get importArchiveTitle;

  /// No description provided for @importArchiveAnotherFile.
  ///
  /// In en, this message translates to:
  /// **'Another file'**
  String get importArchiveAnotherFile;

  /// No description provided for @importArchiveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get importArchiveConfirm;

  /// No description provided for @importArchiveWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'Wrong archive password'**
  String get importArchiveWrongPassword;

  /// No description provided for @importArchivePassword.
  ///
  /// In en, this message translates to:
  /// **'Archive password'**
  String get importArchivePassword;

  /// No description provided for @importArchivePasswordHint.
  ///
  /// In en, this message translates to:
  /// **'The password set when the archive was exported'**
  String get importArchivePasswordHint;

  /// No description provided for @importArchiveCorrupt.
  ///
  /// In en, this message translates to:
  /// **'The archive is corrupt or has an unknown format'**
  String get importArchiveCorrupt;

  /// No description provided for @importArchiveDragDrop.
  ///
  /// In en, this message translates to:
  /// **'Drag and drop a ZIP archive here or pick a file'**
  String get importArchiveDragDrop;

  /// No description provided for @importArchivePickHint.
  ///
  /// In en, this message translates to:
  /// **'Pick a ZIP archive to import'**
  String get importArchivePickHint;

  /// No description provided for @sharePickQrImage.
  ///
  /// In en, this message translates to:
  /// **'Pick QR code image'**
  String get sharePickQrImage;

  /// No description provided for @sharePickQrImageHint.
  ///
  /// In en, this message translates to:
  /// **'Upload a screenshot or photo of the QR code'**
  String get sharePickQrImageHint;

  /// No description provided for @shareQrDecodeFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to decode QR code from the image'**
  String get shareQrDecodeFailed;

  /// No description provided for @shareImagePickFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load the image'**
  String get shareImagePickFailed;

  /// No description provided for @securitySectionHibp.
  ///
  /// In en, this message translates to:
  /// **'Found in data breaches'**
  String get securitySectionHibp;

  /// No description provided for @securityHibpTitle.
  ///
  /// In en, this message translates to:
  /// **'Check for data breaches'**
  String get securityHibpTitle;

  /// No description provided for @securityHibpDescription.
  ///
  /// In en, this message translates to:
  /// **'Check if your passwords have been exposed in known data breaches. Your passwords are never sent to the server.'**
  String get securityHibpDescription;

  /// No description provided for @securityHibpCheckButton.
  ///
  /// In en, this message translates to:
  /// **'Check for breaches'**
  String get securityHibpCheckButton;

  /// No description provided for @securityHibpChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking for breaches...'**
  String get securityHibpChecking;

  /// Progress indicator text
  ///
  /// In en, this message translates to:
  /// **'Checked {checked} of {total}'**
  String securityHibpProgress(int checked, int total);

  /// Message showing how many passwords were found
  ///
  /// In en, this message translates to:
  /// **'Found {count} password(s) in breaches'**
  String securityHibpFound(int count);

  /// No description provided for @securityHibpNetworkError.
  ///
  /// In en, this message translates to:
  /// **'Network error. Unable to check for breaches.'**
  String get securityHibpNetworkError;

  /// No description provided for @settingsHibpCheck.
  ///
  /// In en, this message translates to:
  /// **'Check passwords for breaches'**
  String get settingsHibpCheck;

  /// No description provided for @settingsHibpCheckDescription.
  ///
  /// In en, this message translates to:
  /// **'Automatically check if your passwords have been exposed in data breaches using Have I Been Pwned'**
  String get settingsHibpCheckDescription;

  /// No description provided for @securityRecHibp.
  ///
  /// In en, this message translates to:
  /// **'Change passwords found in data breaches immediately'**
  String get securityRecHibp;

  /// No description provided for @securityHibpCheckAgain.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get securityHibpCheckAgain;

  /// No description provided for @securityHibpAllClear.
  ///
  /// In en, this message translates to:
  /// **'No passwords were found in known breaches.'**
  String get securityHibpAllClear;

  /// No description provided for @securityChangePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get securityChangePassword;

  /// No description provided for @auditLogTitle.
  ///
  /// In en, this message translates to:
  /// **'Security Log'**
  String get auditLogTitle;

  /// No description provided for @auditLogSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Login events, changes, and synchronization'**
  String get auditLogSubtitle;

  /// No description provided for @auditLogEmpty.
  ///
  /// In en, this message translates to:
  /// **'No events yet'**
  String get auditLogEmpty;

  /// No description provided for @auditLogLoadError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load the log'**
  String get auditLogLoadError;

  /// No description provided for @auditLogLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get auditLogLoadMore;

  /// No description provided for @auditLogLoadMoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load the following events'**
  String get auditLogLoadMoreFailed;

  /// No description provided for @auditLogClear.
  ///
  /// In en, this message translates to:
  /// **'Clear log'**
  String get auditLogClear;

  /// No description provided for @auditLogClearConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear security log?'**
  String get auditLogClearConfirmTitle;

  /// No description provided for @auditLogClearConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'All events will be deleted without the possibility of recovery.'**
  String get auditLogClearConfirmMessage;

  /// No description provided for @auditLogClearConfirm.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get auditLogClearConfirm;

  /// No description provided for @auditLogCleared.
  ///
  /// In en, this message translates to:
  /// **'The log has been cleared'**
  String get auditLogCleared;

  /// No description provided for @auditLogClearFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to clear the log'**
  String get auditLogClearFailed;

  /// No description provided for @auditLogFilterLabel.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get auditLogFilterLabel;

  /// No description provided for @auditLogFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get auditLogFilterAll;

  /// No description provided for @auditLogFilterLogins.
  ///
  /// In en, this message translates to:
  /// **'Logins'**
  String get auditLogFilterLogins;

  /// No description provided for @auditLogFilterErrors.
  ///
  /// In en, this message translates to:
  /// **'Errors'**
  String get auditLogFilterErrors;

  /// No description provided for @auditLogFilterChanges.
  ///
  /// In en, this message translates to:
  /// **'Changes'**
  String get auditLogFilterChanges;

  /// No description provided for @auditEventUnlockSuccess.
  ///
  /// In en, this message translates to:
  /// **'Successful login'**
  String get auditEventUnlockSuccess;

  /// No description provided for @auditEventUnlockFailure.
  ///
  /// In en, this message translates to:
  /// **'Failed login'**
  String get auditEventUnlockFailure;

  /// No description provided for @auditEventLockoutTriggered.
  ///
  /// In en, this message translates to:
  /// **'Lockout activated'**
  String get auditEventLockoutTriggered;

  /// No description provided for @auditEventMasterPasswordCreated.
  ///
  /// In en, this message translates to:
  /// **'Master password created'**
  String get auditEventMasterPasswordCreated;

  /// No description provided for @auditEventMasterPasswordChanged.
  ///
  /// In en, this message translates to:
  /// **'Master password changed'**
  String get auditEventMasterPasswordChanged;

  /// No description provided for @auditEventBiometricsEnabled.
  ///
  /// In en, this message translates to:
  /// **'Biometrics enabled'**
  String get auditEventBiometricsEnabled;

  /// No description provided for @auditEventBiometricsDisabled.
  ///
  /// In en, this message translates to:
  /// **'Biometrics disabled'**
  String get auditEventBiometricsDisabled;

  /// No description provided for @auditEventVaultCleared.
  ///
  /// In en, this message translates to:
  /// **'Vault cleared'**
  String get auditEventVaultCleared;

  /// No description provided for @auditEventBackupCreated.
  ///
  /// In en, this message translates to:
  /// **'Backup created'**
  String get auditEventBackupCreated;

  /// No description provided for @auditEventBackupRestored.
  ///
  /// In en, this message translates to:
  /// **'Restoration completed'**
  String get auditEventBackupRestored;

  /// No description provided for @auditEventEmergencyAccessActivated.
  ///
  /// In en, this message translates to:
  /// **'Emergency access activated'**
  String get auditEventEmergencyAccessActivated;

  /// No description provided for @auditEventSyncCompleted.
  ///
  /// In en, this message translates to:
  /// **'Synchronization completed'**
  String get auditEventSyncCompleted;

  /// No description provided for @auditEventSyncFailed.
  ///
  /// In en, this message translates to:
  /// **'Synchronization error'**
  String get auditEventSyncFailed;

  /// No description provided for @auditEventCloudBackupCreated.
  ///
  /// In en, this message translates to:
  /// **'Cloud backup created'**
  String get auditEventCloudBackupCreated;

  /// No description provided for @auditEventCloudBackupRestored.
  ///
  /// In en, this message translates to:
  /// **'Restoration from cloud backup completed'**
  String get auditEventCloudBackupRestored;

  /// No description provided for @auditEventCrossDeviceAutofillRequest.
  ///
  /// In en, this message translates to:
  /// **'Autofill request to other devices'**
  String get auditEventCrossDeviceAutofillRequest;

  /// No description provided for @auditEventCrossDeviceAutofillResult.
  ///
  /// In en, this message translates to:
  /// **'Autofill search result'**
  String get auditEventCrossDeviceAutofillResult;

  /// No description provided for @auditEventCrossDeviceAutofillServed.
  ///
  /// In en, this message translates to:
  /// **'Password shared with another device'**
  String get auditEventCrossDeviceAutofillServed;

  /// No description provided for @auditEventUsbKeyCreated.
  ///
  /// In en, this message translates to:
  /// **'USB key created'**
  String get auditEventUsbKeyCreated;

  /// No description provided for @auditEventUsbKeyDeleted.
  ///
  /// In en, this message translates to:
  /// **'USB key deleted'**
  String get auditEventUsbKeyDeleted;

  /// No description provided for @auditEventUsbUnlockSuccess.
  ///
  /// In en, this message translates to:
  /// **'Signed in with USB key'**
  String get auditEventUsbUnlockSuccess;

  /// No description provided for @auditEventUsbUnlockFailure.
  ///
  /// In en, this message translates to:
  /// **'Wrong USB key PIN'**
  String get auditEventUsbUnlockFailure;

  /// No description provided for @passwordsFilterAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get passwordsFilterAdvanced;

  /// No description provided for @passwordsFilterDateRange.
  ///
  /// In en, this message translates to:
  /// **'Date range'**
  String get passwordsFilterDateRange;

  /// No description provided for @passwordsFilterCreated.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get passwordsFilterCreated;

  /// No description provided for @passwordsFilterUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated'**
  String get passwordsFilterUpdated;

  /// No description provided for @passwordsFilterHasTotp.
  ///
  /// In en, this message translates to:
  /// **'With TOTP only'**
  String get passwordsFilterHasTotp;

  /// No description provided for @passwordsFilterStrength.
  ///
  /// In en, this message translates to:
  /// **'Password strength'**
  String get passwordsFilterStrength;

  /// No description provided for @passwordsFilterStrengthAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get passwordsFilterStrengthAll;

  /// No description provided for @passwordsFilterStrengthWeak.
  ///
  /// In en, this message translates to:
  /// **'Weak'**
  String get passwordsFilterStrengthWeak;

  /// No description provided for @passwordsFilterStrengthMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get passwordsFilterStrengthMedium;

  /// No description provided for @passwordsFilterStrengthStrong.
  ///
  /// In en, this message translates to:
  /// **'Strong'**
  String get passwordsFilterStrengthStrong;

  /// No description provided for @cardsFilterExpiring.
  ///
  /// In en, this message translates to:
  /// **'Expiring'**
  String get cardsFilterExpiring;

  /// No description provided for @cardsFilterAllBanks.
  ///
  /// In en, this message translates to:
  /// **'All banks'**
  String get cardsFilterAllBanks;

  /// No description provided for @notesFilterNonEmpty.
  ///
  /// In en, this message translates to:
  /// **'Non-empty'**
  String get notesFilterNonEmpty;

  /// No description provided for @notesFilterLengthAll.
  ///
  /// In en, this message translates to:
  /// **'All lengths'**
  String get notesFilterLengthAll;

  /// No description provided for @notesFilterLengthShort.
  ///
  /// In en, this message translates to:
  /// **'Short'**
  String get notesFilterLengthShort;

  /// No description provided for @notesFilterLengthLong.
  ///
  /// In en, this message translates to:
  /// **'Long'**
  String get notesFilterLengthLong;

  /// No description provided for @identitiesFilterHasEmail.
  ///
  /// In en, this message translates to:
  /// **'With email'**
  String get identitiesFilterHasEmail;

  /// No description provided for @identitiesFilterHasPhone.
  ///
  /// In en, this message translates to:
  /// **'With phone'**
  String get identitiesFilterHasPhone;

  /// No description provided for @identitiesFilterHasPassport.
  ///
  /// In en, this message translates to:
  /// **'With passport'**
  String get identitiesFilterHasPassport;

  /// No description provided for @otpFilterAllIssuers.
  ///
  /// In en, this message translates to:
  /// **'All issuers'**
  String get otpFilterAllIssuers;

  /// No description provided for @otpFilterAlgorithmAll.
  ///
  /// In en, this message translates to:
  /// **'All algorithms'**
  String get otpFilterAlgorithmAll;

  /// No description provided for @passwordsTotpOverwriteTitle.
  ///
  /// In en, this message translates to:
  /// **'Overwrite TOTP secret?'**
  String get passwordsTotpOverwriteTitle;

  /// No description provided for @passwordsTotpOverwriteMessage.
  ///
  /// In en, this message translates to:
  /// **'A TOTP secret is already set. Do you want to replace it with the scanned value?'**
  String get passwordsTotpOverwriteMessage;

  /// No description provided for @passwordsTotpOverwriteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Overwrite'**
  String get passwordsTotpOverwriteConfirm;

  /// No description provided for @qrScanDesktopUnavailable.
  ///
  /// In en, this message translates to:
  /// **'QR scanning is only available on mobile devices'**
  String get qrScanDesktopUnavailable;

  /// No description provided for @otpQrInvalidUri.
  ///
  /// In en, this message translates to:
  /// **'Invalid QR code. Expected otpauth://'**
  String get otpQrInvalidUri;

  /// No description provided for @otpQrUnsupportedType.
  ///
  /// In en, this message translates to:
  /// **'Unsupported OTP type. Only TOTP is supported'**
  String get otpQrUnsupportedType;

  /// No description provided for @otpQrInvalidParams.
  ///
  /// In en, this message translates to:
  /// **'Invalid OTP parameters'**
  String get otpQrInvalidParams;

  /// No description provided for @settingsBackupExport.
  ///
  /// In en, this message translates to:
  /// **'Export settings'**
  String get settingsBackupExport;

  /// No description provided for @settingsBackupExportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Theme, timeouts, generator defaults — no secrets included'**
  String get settingsBackupExportSubtitle;

  /// No description provided for @settingsBackupImport.
  ///
  /// In en, this message translates to:
  /// **'Import settings'**
  String get settingsBackupImport;

  /// No description provided for @settingsBackupImportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Restore from a settings backup file'**
  String get settingsBackupImportSubtitle;

  /// No description provided for @settingsBackupExportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Settings exported'**
  String get settingsBackupExportSuccess;

  /// No description provided for @settingsBackupExportFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not export settings'**
  String get settingsBackupExportFailed;

  /// No description provided for @settingsBackupImportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Settings restored. Biometrics and sync state were reset for this device.'**
  String get settingsBackupImportSuccess;

  /// No description provided for @settingsBackupImportSuccessOlder.
  ///
  /// In en, this message translates to:
  /// **'Settings restored from an older backup format. Missing values were set to defaults.'**
  String get settingsBackupImportSuccessOlder;

  /// No description provided for @settingsBackupImportUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This file was created by a newer version of SafeBox. Update the app to import it.'**
  String get settingsBackupImportUnsupported;

  /// No description provided for @settingsBackupImportInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid settings backup file'**
  String get settingsBackupImportInvalid;

  /// No description provided for @settingsBackupImportIoError.
  ///
  /// In en, this message translates to:
  /// **'Could not read or write the file'**
  String get settingsBackupImportIoError;

  /// No description provided for @settingsBackupImportConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace current settings?'**
  String get settingsBackupImportConfirmTitle;

  /// No description provided for @settingsBackupImportConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Current theme, timeouts and generator defaults will be overwritten. Biometrics and sync state are not transferred.'**
  String get settingsBackupImportConfirmMessage;

  /// No description provided for @settingsBackupImportConfirmAction.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get settingsBackupImportConfirmAction;

  /// No description provided for @settingsBackupSaveDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Save settings backup'**
  String get settingsBackupSaveDialogTitle;

  /// No description provided for @settingsBackupPickDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Select settings backup file'**
  String get settingsBackupPickDialogTitle;

  /// No description provided for @settingsSecureKeyboardHint.
  ///
  /// In en, this message translates to:
  /// **'Use the in-app keyboard for secret fields instead of the system keyboard. The system keyboard never sees your input.'**
  String get settingsSecureKeyboardHint;

  /// No description provided for @scanTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan QR'**
  String get scanTitle;

  /// No description provided for @scanImportImage.
  ///
  /// In en, this message translates to:
  /// **'Select image with QR'**
  String get scanImportImage;

  /// No description provided for @scanTorch.
  ///
  /// In en, this message translates to:
  /// **'Flash'**
  String get scanTorch;

  /// No description provided for @scanSwitchCamera.
  ///
  /// In en, this message translates to:
  /// **'Switch camera'**
  String get scanSwitchCamera;

  /// No description provided for @scanTorchUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Flash is unavailable'**
  String get scanTorchUnavailable;

  /// No description provided for @scanCameraError.
  ///
  /// In en, this message translates to:
  /// **'Failed to open camera'**
  String get scanCameraError;

  /// No description provided for @scanUnrecognized.
  ///
  /// In en, this message translates to:
  /// **'QR is not recognized as SafeBox data'**
  String get scanUnrecognized;

  /// No description provided for @scanConfirmSyncTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync request'**
  String get scanConfirmSyncTitle;

  /// No description provided for @scanConfirmSyncBody.
  ///
  /// In en, this message translates to:
  /// **'QR contains a pairing request with another device. Start pairing?'**
  String get scanConfirmSyncBody;

  /// No description provided for @scanConfirmShareTitle.
  ///
  /// In en, this message translates to:
  /// **'Receiving a record'**
  String get scanConfirmShareTitle;

  /// No description provided for @scanConfirmShareBody.
  ///
  /// In en, this message translates to:
  /// **'The QR contains a record from another storage. Accept it?'**
  String get scanConfirmShareBody;

  /// No description provided for @autofillSection.
  ///
  /// In en, this message translates to:
  /// **'Autofill'**
  String get autofillSection;

  /// No description provided for @autofillEnable.
  ///
  /// In en, this message translates to:
  /// **'Enable autofill server'**
  String get autofillEnable;

  /// No description provided for @autofillEnableHint.
  ///
  /// In en, this message translates to:
  /// **'Allow the browser extension to request passwords while the vault is unlocked'**
  String get autofillEnableHint;

  /// No description provided for @autofillStatusTitle.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get autofillStatusTitle;

  /// No description provided for @autofillStatusRunning.
  ///
  /// In en, this message translates to:
  /// **'Autofill server is running'**
  String get autofillStatusRunning;

  /// No description provided for @autofillStatusLocked.
  ///
  /// In en, this message translates to:
  /// **'Vault is locked — autofill is paused'**
  String get autofillStatusLocked;

  /// No description provided for @autofillStatusDisabled.
  ///
  /// In en, this message translates to:
  /// **'Autofill is off'**
  String get autofillStatusDisabled;

  /// No description provided for @autofillStatusError.
  ///
  /// In en, this message translates to:
  /// **'Autofill server failed to start'**
  String get autofillStatusError;

  /// No description provided for @autofillInstructions.
  ///
  /// In en, this message translates to:
  /// **'Install the SafeBox extension for Chrome, download safebox_bridge and run the registration script (register_host.ps1 on Windows, register_host.sh on Linux). Replace <EXTENSION_ID> with the ID shown in chrome://extensions.'**
  String get autofillInstructions;

  /// No description provided for @autofillOpenFolder.
  ///
  /// In en, this message translates to:
  /// **'Open bridge folder'**
  String get autofillOpenFolder;

  /// No description provided for @autofillFolderError.
  ///
  /// In en, this message translates to:
  /// **'Could not open the folder'**
  String get autofillFolderError;

  /// No description provided for @autofillCopyCommand.
  ///
  /// In en, this message translates to:
  /// **'Copy registration command'**
  String get autofillCopyCommand;

  /// No description provided for @autofillCommandCopied.
  ///
  /// In en, this message translates to:
  /// **'Command copied'**
  String get autofillCommandCopied;

  /// No description provided for @autostartEnable.
  ///
  /// In en, this message translates to:
  /// **'Launch SafeBox at system startup'**
  String get autostartEnable;

  /// No description provided for @autostartEnableHint.
  ///
  /// In en, this message translates to:
  /// **'Starts in tray, so autofill works without opening the app'**
  String get autostartEnableHint;

  /// No description provided for @legacyDisabledWarningTitle.
  ///
  /// In en, this message translates to:
  /// **'No recovery'**
  String get legacyDisabledWarningTitle;

  /// No description provided for @legacyWarningOk.
  ///
  /// In en, this message translates to:
  /// **'Understood'**
  String get legacyWarningOk;

  /// No description provided for @legacyKitNewSharesTitle.
  ///
  /// In en, this message translates to:
  /// **'New Digital Legacy kit'**
  String get legacyKitNewSharesTitle;

  /// No description provided for @legacyKitNewSharesHint.
  ///
  /// In en, this message translates to:
  /// **'Save the new shares and distribute them to trusted contacts. Old shares no longer work.'**
  String get legacyKitNewSharesHint;

  /// No description provided for @legacyKitDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get legacyKitDone;

  /// No description provided for @emergencyNotActive.
  ///
  /// In en, this message translates to:
  /// **'Emergency recovery is unavailable: the inactivity period has not expired.'**
  String get emergencyNotActive;

  /// No description provided for @legacyDecisionTitle.
  ///
  /// In en, this message translates to:
  /// **'Update Digital Legacy?'**
  String get legacyDecisionTitle;

  /// No description provided for @legacyDecisionMessage.
  ///
  /// In en, this message translates to:
  /// **'Master password changed; old shares no longer work. Generate a new kit or disable Digital Legacy?'**
  String get legacyDecisionMessage;

  /// No description provided for @legacyRegenerateKit.
  ///
  /// In en, this message translates to:
  /// **'New kit'**
  String get legacyRegenerateKit;

  /// No description provided for @legacyDisableKit.
  ///
  /// In en, this message translates to:
  /// **'Disable'**
  String get legacyDisableKit;

  /// No description provided for @legacyDisabledNoRecovery.
  ///
  /// In en, this message translates to:
  /// **'Digital Legacy disabled. You are left without emergency recovery.'**
  String get legacyDisabledNoRecovery;

  /// No description provided for @kitRegenerationFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to generate a new kit. Try again.'**
  String get kitRegenerationFailed;

  /// No description provided for @kitDisableFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to disable Digital Legacy. Try again.'**
  String get kitDisableFailed;

  /// No description provided for @undoPasswordsDeleted.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Deleted {count} password} other{Deleted {count} passwords}}'**
  String undoPasswordsDeleted(int count);

  /// No description provided for @undoCardsDeleted.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Deleted {count} card} other{Deleted {count} cards}}'**
  String undoCardsDeleted(int count);

  /// No description provided for @undoNotesDeleted.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Deleted {count} note} other{Deleted {count} notes}}'**
  String undoNotesDeleted(int count);

  /// No description provided for @undoIdentitiesDeleted.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Deleted {count} identity} other{Deleted {count} identities}}'**
  String undoIdentitiesDeleted(int count);

  /// No description provided for @undoOtpsDeleted.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Deleted {count} OTP account} other{Deleted {count} OTP accounts}}'**
  String undoOtpsDeleted(int count);

  /// No description provided for @historyRestoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Restoring'**
  String get historyRestoreTitle;

  /// No description provided for @historyRestoreProgress.
  ///
  /// In en, this message translates to:
  /// **'Restoring {current} of {total}…'**
  String historyRestoreProgress(int current, int total);

  /// No description provided for @historyRestoreCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get historyRestoreCancel;

  /// No description provided for @historyRestoreCancelling.
  ///
  /// In en, this message translates to:
  /// **'Cancelling…'**
  String get historyRestoreCancelling;

  /// No description provided for @historyRestoredCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Restored {count} entry} other{Restored {count} entries}}'**
  String historyRestoredCount(int count);

  /// No description provided for @historyRestoreCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled. Restored {restored} of {total}'**
  String historyRestoreCancelled(int restored, int total);

  /// No description provided for @settingsDeviceAlias.
  ///
  /// In en, this message translates to:
  /// **'Device name'**
  String get settingsDeviceAlias;

  /// No description provided for @settingsDeviceAliasHint.
  ///
  /// In en, this message translates to:
  /// **'Visible to other devices'**
  String get settingsDeviceAliasHint;

  /// No description provided for @moreActions.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get moreActions;

  /// No description provided for @settingsNavPanel.
  ///
  /// In en, this message translates to:
  /// **'Navigation bar'**
  String get settingsNavPanel;

  /// No description provided for @settingsNavPanelHint.
  ///
  /// In en, this message translates to:
  /// **'Choose which sections appear in the bottom bar'**
  String get settingsNavPanelHint;

  /// No description provided for @navPanelDialogHint.
  ///
  /// In en, this message translates to:
  /// **'Pick 2 to 5 sections. The rest go to the More menu.'**
  String get navPanelDialogHint;

  /// No description provided for @navPanelSelectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} of {max} selected'**
  String navPanelSelectedCount(int count, int max);

  /// No description provided for @settingsDeviceSection.
  ///
  /// In en, this message translates to:
  /// **'Device'**
  String get settingsDeviceSection;

  /// No description provided for @settingsDeviceIcon.
  ///
  /// In en, this message translates to:
  /// **'Device icon'**
  String get settingsDeviceIcon;

  /// No description provided for @settingsDeviceIconHint.
  ///
  /// In en, this message translates to:
  /// **'Shown in sharing and sync'**
  String get settingsDeviceIconHint;

  /// No description provided for @deviceIconAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get deviceIconAuto;

  /// No description provided for @deviceIconPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get deviceIconPhone;

  /// No description provided for @deviceIconTablet.
  ///
  /// In en, this message translates to:
  /// **'Tablet'**
  String get deviceIconTablet;

  /// No description provided for @deviceIconLaptop.
  ///
  /// In en, this message translates to:
  /// **'Laptop'**
  String get deviceIconLaptop;

  /// No description provided for @deviceIconDesktop.
  ///
  /// In en, this message translates to:
  /// **'Desktop'**
  String get deviceIconDesktop;

  /// No description provided for @deviceIconServer.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get deviceIconServer;

  /// No description provided for @deviceIconWatch.
  ///
  /// In en, this message translates to:
  /// **'Watch'**
  String get deviceIconWatch;

  /// No description provided for @deviceIconOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get deviceIconOther;

  /// No description provided for @settingsQrSharing.
  ///
  /// In en, this message translates to:
  /// **'QR sharing'**
  String get settingsQrSharing;

  /// No description provided for @settingsCsvTransfer.
  ///
  /// In en, this message translates to:
  /// **'CSV import / export'**
  String get settingsCsvTransfer;

  /// No description provided for @settingsCsvTransferHint.
  ///
  /// In en, this message translates to:
  /// **'Unencrypted format for transferring entries'**
  String get settingsCsvTransferHint;

  /// No description provided for @settingsArchives.
  ///
  /// In en, this message translates to:
  /// **'Encrypted archives'**
  String get settingsArchives;

  /// No description provided for @settingsArchivesHint.
  ///
  /// In en, this message translates to:
  /// **'Password-protected export and import'**
  String get settingsArchivesHint;

  /// No description provided for @settingsConfigBackup.
  ///
  /// In en, this message translates to:
  /// **'Settings backup'**
  String get settingsConfigBackup;

  /// No description provided for @settingsConfigBackupHint.
  ///
  /// In en, this message translates to:
  /// **'Export and restore app settings'**
  String get settingsConfigBackupHint;

  /// No description provided for @settingsRepository.
  ///
  /// In en, this message translates to:
  /// **'Repository'**
  String get settingsRepository;

  /// No description provided for @settingsRepositoryHint.
  ///
  /// In en, this message translates to:
  /// **'Source code on GitHub'**
  String get settingsRepositoryHint;

  /// No description provided for @settingsContacts.
  ///
  /// In en, this message translates to:
  /// **'Contacts'**
  String get settingsContacts;

  /// No description provided for @settingsContactsHint.
  ///
  /// In en, this message translates to:
  /// **'Contact the developer'**
  String get settingsContactsHint;

  /// No description provided for @settingsContactEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get settingsContactEmail;

  /// No description provided for @settingsContactTelegram.
  ///
  /// In en, this message translates to:
  /// **'Telegram'**
  String get settingsContactTelegram;

  /// No description provided for @settingsContactWebsite.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get settingsContactWebsite;

  /// No description provided for @settingsThirdPartyLicenses.
  ///
  /// In en, this message translates to:
  /// **'Third-party licenses'**
  String get settingsThirdPartyLicenses;

  /// No description provided for @settingsThirdPartyLicensesHint.
  ///
  /// In en, this message translates to:
  /// **'Licenses of the packages used'**
  String get settingsThirdPartyLicensesHint;

  /// No description provided for @settingsLinkError.
  ///
  /// In en, this message translates to:
  /// **'Could not open the link'**
  String get settingsLinkError;

  /// No description provided for @settingsLicenseLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the license text'**
  String get settingsLicenseLoadError;

  /// No description provided for @settingsHotkeysSection.
  ///
  /// In en, this message translates to:
  /// **'Hotkeys'**
  String get settingsHotkeysSection;

  /// No description provided for @hotkeysTitle.
  ///
  /// In en, this message translates to:
  /// **'Keyboard hotkeys'**
  String get hotkeysTitle;

  /// No description provided for @hotkeysSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Global and in-app key combinations'**
  String get hotkeysSubtitle;

  /// No description provided for @hotkeyActionNewEntry.
  ///
  /// In en, this message translates to:
  /// **'New entry'**
  String get hotkeyActionNewEntry;

  /// No description provided for @hotkeyActionFocusSearch.
  ///
  /// In en, this message translates to:
  /// **'Focus search'**
  String get hotkeyActionFocusSearch;

  /// No description provided for @hotkeyActionShowWindow.
  ///
  /// In en, this message translates to:
  /// **'Show window'**
  String get hotkeyActionShowWindow;

  /// No description provided for @hotkeyActionGoBack.
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get hotkeyActionGoBack;

  /// No description provided for @hotkeyChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get hotkeyChange;

  /// No description provided for @hotkeyCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get hotkeyCurrent;

  /// No description provided for @hotkeyNotAssigned.
  ///
  /// In en, this message translates to:
  /// **'Not assigned'**
  String get hotkeyNotAssigned;

  /// No description provided for @hotkeyReset.
  ///
  /// In en, this message translates to:
  /// **'Reset to defaults'**
  String get hotkeyReset;

  /// No description provided for @hotkeyResetConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset hotkeys?'**
  String get hotkeyResetConfirmTitle;

  /// No description provided for @hotkeyResetConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'All key combinations will be restored to their defaults.'**
  String get hotkeyResetConfirmMessage;

  /// No description provided for @hotkeyRecordTitle.
  ///
  /// In en, this message translates to:
  /// **'Press a key combination'**
  String get hotkeyRecordTitle;

  /// No description provided for @hotkeyRecordHint.
  ///
  /// In en, this message translates to:
  /// **'Hold Ctrl, Alt, Shift or Win and press a key. Esc — cancel.'**
  String get hotkeyRecordHint;

  /// No description provided for @hotkeyModifierRequired.
  ///
  /// In en, this message translates to:
  /// **'The combination must include Ctrl, Alt or Win'**
  String get hotkeyModifierRequired;

  /// No description provided for @hotkeyConflictTitle.
  ///
  /// In en, this message translates to:
  /// **'Combination already in use'**
  String get hotkeyConflictTitle;

  /// No description provided for @hotkeyConflictMessage.
  ///
  /// In en, this message translates to:
  /// **'This combination is already used for \"{action}\". Swap the combinations?'**
  String hotkeyConflictMessage(String action);

  /// No description provided for @hotkeySwap.
  ///
  /// In en, this message translates to:
  /// **'Swap'**
  String get hotkeySwap;

  /// No description provided for @hotkeyOsRejected.
  ///
  /// In en, this message translates to:
  /// **'The system rejected this combination. It is probably reserved by another app.'**
  String get hotkeyOsRejected;

  /// No description provided for @hotkeySaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to save hotkeys'**
  String get hotkeySaveFailed;

  /// No description provided for @hotkeyRegisterFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not register: {actions}. Assign a different combination.'**
  String hotkeyRegisterFailed(String actions);

  /// No description provided for @legacyKitDecisionTitle.
  ///
  /// In en, this message translates to:
  /// **'Digital Legacy requires update'**
  String get legacyKitDecisionTitle;

  /// No description provided for @legacyKitDecisionMessage.
  ///
  /// In en, this message translates to:
  /// **'You have changed your master password. Old recovery shares (SSS) no longer match the new key. You must regenerate the shares or explicitly disable emergency access.'**
  String get legacyKitDecisionMessage;

  /// No description provided for @legacyKitDecisionUpdate.
  ///
  /// In en, this message translates to:
  /// **'Regenerate shares'**
  String get legacyKitDecisionUpdate;

  /// No description provided for @legacyKitDecisionDisable.
  ///
  /// In en, this message translates to:
  /// **'Disable emergency access'**
  String get legacyKitDecisionDisable;

  /// No description provided for @legacyKitSharesTitle.
  ///
  /// In en, this message translates to:
  /// **'New Recovery Shares'**
  String get legacyKitSharesTitle;

  /// No description provided for @legacyKitSharesMessage.
  ///
  /// In en, this message translates to:
  /// **'Save these new shares in secure locations. Old shares are now invalid.'**
  String get legacyKitSharesMessage;

  /// No description provided for @shareExpiresInSeconds.
  ///
  /// In en, this message translates to:
  /// **'Expires in {seconds} s'**
  String shareExpiresInSeconds(int seconds);

  /// No description provided for @shareQrExpired.
  ///
  /// In en, this message translates to:
  /// **'Code expired'**
  String get shareQrExpired;

  /// No description provided for @shareRefreshQr.
  ///
  /// In en, this message translates to:
  /// **'Refresh QR'**
  String get shareRefreshQr;

  /// No description provided for @shareWarningSeconds.
  ///
  /// In en, this message translates to:
  /// **'Code is valid for {seconds} seconds. Do not show it to others.'**
  String shareWarningSeconds(int seconds);

  /// No description provided for @shareQrUsed.
  ///
  /// In en, this message translates to:
  /// **'This code has already been used'**
  String get shareQrUsed;

  /// No description provided for @cloudBackupTitle.
  ///
  /// In en, this message translates to:
  /// **'Cloud Backup'**
  String get cloudBackupTitle;

  /// No description provided for @cloudBackupFolder.
  ///
  /// In en, this message translates to:
  /// **'Backup Folder'**
  String get cloudBackupFolder;

  /// No description provided for @cloudBackupFolderNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not selected'**
  String get cloudBackupFolderNotSet;

  /// No description provided for @cloudBackupRun.
  ///
  /// In en, this message translates to:
  /// **'Backup Now'**
  String get cloudBackupRun;

  /// No description provided for @cloudBackupRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore from Backup'**
  String get cloudBackupRestore;

  /// No description provided for @cloudBackupLast.
  ///
  /// In en, this message translates to:
  /// **'Last Backup'**
  String get cloudBackupLast;

  /// No description provided for @cloudBackupNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get cloudBackupNever;

  /// No description provided for @cloudBackupPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup Password'**
  String get cloudBackupPasswordTitle;

  /// No description provided for @cloudBackupRestorePasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter Backup Password'**
  String get cloudBackupRestorePasswordTitle;

  /// No description provided for @cloudBackupPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'This password is separate from your master password. It is not stored anywhere. Remember it, or you won\'t be able to restore your backup.'**
  String get cloudBackupPasswordHint;

  /// No description provided for @cloudBackupPasswordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters'**
  String get cloudBackupPasswordTooShort;

  /// No description provided for @cloudBackupSuccess.
  ///
  /// In en, this message translates to:
  /// **'Backup saved successfully'**
  String get cloudBackupSuccess;

  /// No description provided for @cloudBackupRestoreConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore Backup?'**
  String get cloudBackupRestoreConfirmTitle;

  /// No description provided for @cloudBackupRestoreConfirmHint.
  ///
  /// In en, this message translates to:
  /// **'All current data will be permanently replaced by the backup data.'**
  String get cloudBackupRestoreConfirmHint;

  /// No description provided for @cloudBackupRestoreSuccess.
  ///
  /// In en, this message translates to:
  /// **'Backup restored successfully'**
  String get cloudBackupRestoreSuccess;

  /// No description provided for @cloudBackupPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Password is required'**
  String get cloudBackupPasswordRequired;

  /// No description provided for @cloudBackupSelectFile.
  ///
  /// In en, this message translates to:
  /// **'Select backup file'**
  String get cloudBackupSelectFile;

  /// No description provided for @historyDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Deleting entries'**
  String get historyDeleteTitle;

  /// No description provided for @historyDeleteProgress.
  ///
  /// In en, this message translates to:
  /// **'Deleting {processed} of {total}...'**
  String historyDeleteProgress(int processed, int total);

  /// No description provided for @historyDeleteCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get historyDeleteCancel;

  /// No description provided for @historyDeleteCancelling.
  ///
  /// In en, this message translates to:
  /// **'Cancelling...'**
  String get historyDeleteCancelling;

  /// No description provided for @historyDeletedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 entry deleted} other{{count} entries deleted}}'**
  String historyDeletedCount(int count);

  /// No description provided for @historyDeleteCancelled.
  ///
  /// In en, this message translates to:
  /// **'Deletion cancelled: {deleted} of {total} entries deleted'**
  String historyDeleteCancelled(int deleted, int total);

  /// No description provided for @historyTodayAt.
  ///
  /// In en, this message translates to:
  /// **'Today, {time}'**
  String historyTodayAt(String time);

  /// No description provided for @crossDeviceAutofillEnable.
  ///
  /// In en, this message translates to:
  /// **'Request passwords from other devices'**
  String get crossDeviceAutofillEnable;

  /// No description provided for @crossDeviceAutofillEnableHint.
  ///
  /// In en, this message translates to:
  /// **'If nothing is found locally, SafeBox asks your paired devices over the local network.'**
  String get crossDeviceAutofillEnableHint;

  /// No description provided for @crossDeviceAutofillRequireConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Require confirmation'**
  String get crossDeviceAutofillRequireConfirmation;

  /// No description provided for @crossDeviceAutofillRequireConfirmationHint.
  ///
  /// In en, this message translates to:
  /// **'This device asks you before sharing a password with a paired device.'**
  String get crossDeviceAutofillRequireConfirmationHint;

  /// No description provided for @crossDeviceAutofillTimeoutLabel.
  ///
  /// In en, this message translates to:
  /// **'Lookup timeout'**
  String get crossDeviceAutofillTimeoutLabel;

  /// No description provided for @crossDeviceAutofillTimeoutHint.
  ///
  /// In en, this message translates to:
  /// **'Fixed: 45 seconds for all devices. The confirmation window on this device is 40 seconds.'**
  String get crossDeviceAutofillTimeoutHint;

  /// No description provided for @crossDeviceAutofillConfirmationTitle.
  ///
  /// In en, this message translates to:
  /// **'Password request'**
  String get crossDeviceAutofillConfirmationTitle;

  /// No description provided for @crossDeviceAutofillConfirmationMessage.
  ///
  /// In en, this message translates to:
  /// **'{peer} asks for a password for {host}.'**
  String crossDeviceAutofillConfirmationMessage(String peer, String host);

  /// No description provided for @crossDeviceAutofillConfirmationAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get crossDeviceAutofillConfirmationAllow;

  /// No description provided for @crossDeviceAutofillConfirmationDeny.
  ///
  /// In en, this message translates to:
  /// **'Deny'**
  String get crossDeviceAutofillConfirmationDeny;

  /// No description provided for @crossDeviceAutofillConfirmationTimeLeft.
  ///
  /// In en, this message translates to:
  /// **'Auto-deny in {seconds} s'**
  String crossDeviceAutofillConfirmationTimeLeft(int seconds);

  /// No description provided for @crossDeviceAutofillHostBody.
  ///
  /// In en, this message translates to:
  /// **'Site: {host}'**
  String crossDeviceAutofillHostBody(String host);

  /// No description provided for @crossDeviceAutofillSearchingTitle.
  ///
  /// In en, this message translates to:
  /// **'Not found locally'**
  String get crossDeviceAutofillSearchingTitle;

  /// No description provided for @crossDeviceAutofillSearchingBody.
  ///
  /// In en, this message translates to:
  /// **'Searching on other devices…'**
  String get crossDeviceAutofillSearchingBody;

  /// No description provided for @crossDeviceAutofillAddedLocally.
  ///
  /// In en, this message translates to:
  /// **'Entry added locally'**
  String get crossDeviceAutofillAddedLocally;

  /// No description provided for @crossDeviceAutofillTapAgain.
  ///
  /// In en, this message translates to:
  /// **'Tap the input field again to autofill'**
  String get crossDeviceAutofillTapAgain;

  /// No description provided for @crossDeviceAutofillNotFound.
  ///
  /// In en, this message translates to:
  /// **'Not found on other devices'**
  String get crossDeviceAutofillNotFound;

  /// No description provided for @crossDeviceAutofillDenied.
  ///
  /// In en, this message translates to:
  /// **'Request denied on the other device'**
  String get crossDeviceAutofillDenied;

  /// No description provided for @crossDeviceAutofillNoAnswer.
  ///
  /// In en, this message translates to:
  /// **'No answer from other devices'**
  String get crossDeviceAutofillNoAnswer;

  /// No description provided for @crossDeviceAutofillFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not search on other devices'**
  String get crossDeviceAutofillFailed;

  /// No description provided for @crossDeviceAutofillUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Search on other devices is unavailable'**
  String get crossDeviceAutofillUnavailable;

  /// No description provided for @crossDeviceAutofillOpenApp.
  ///
  /// In en, this message translates to:
  /// **'Open SafeBox to search on other devices'**
  String get crossDeviceAutofillOpenApp;

  /// No description provided for @crossDeviceAutofillDisabled.
  ///
  /// In en, this message translates to:
  /// **'Search on other devices is turned off'**
  String get crossDeviceAutofillDisabled;

  /// No description provided for @syncErrorAutofillDenied.
  ///
  /// In en, this message translates to:
  /// **'The other device denied the password request'**
  String get syncErrorAutofillDenied;

  /// No description provided for @crossDeviceAutofillLastLookup.
  ///
  /// In en, this message translates to:
  /// **'Last lookup'**
  String get crossDeviceAutofillLastLookup;

  /// No description provided for @crossDeviceAutofillNever.
  ///
  /// In en, this message translates to:
  /// **'Not run yet'**
  String get crossDeviceAutofillNever;

  /// No description provided for @crossDeviceAutofillReasonFound.
  ///
  /// In en, this message translates to:
  /// **'found'**
  String get crossDeviceAutofillReasonFound;

  /// No description provided for @crossDeviceAutofillReasonDisabled.
  ///
  /// In en, this message translates to:
  /// **'turned off'**
  String get crossDeviceAutofillReasonDisabled;

  /// No description provided for @crossDeviceAutofillReasonLocked.
  ///
  /// In en, this message translates to:
  /// **'vault locked'**
  String get crossDeviceAutofillReasonLocked;

  /// No description provided for @crossDeviceAutofillReasonNoSession.
  ///
  /// In en, this message translates to:
  /// **'no session'**
  String get crossDeviceAutofillReasonNoSession;

  /// No description provided for @crossDeviceAutofillReasonNotFound.
  ///
  /// In en, this message translates to:
  /// **'not found'**
  String get crossDeviceAutofillReasonNotFound;

  /// No description provided for @crossDeviceAutofillReasonDenied.
  ///
  /// In en, this message translates to:
  /// **'denied'**
  String get crossDeviceAutofillReasonDenied;

  /// No description provided for @crossDeviceAutofillReasonTimeout.
  ///
  /// In en, this message translates to:
  /// **'timeout'**
  String get crossDeviceAutofillReasonTimeout;

  /// No description provided for @crossDeviceAutofillReasonNetwork.
  ///
  /// In en, this message translates to:
  /// **'network'**
  String get crossDeviceAutofillReasonNetwork;

  /// No description provided for @crossDeviceAutofillReasonProtocol.
  ///
  /// In en, this message translates to:
  /// **'protocol error'**
  String get crossDeviceAutofillReasonProtocol;

  /// No description provided for @crossDeviceAutofillReasonError.
  ///
  /// In en, this message translates to:
  /// **'error'**
  String get crossDeviceAutofillReasonError;

  /// No description provided for @crossDeviceAutofillBackgroundEnable.
  ///
  /// In en, this message translates to:
  /// **'Receive requests in background'**
  String get crossDeviceAutofillBackgroundEnable;

  /// No description provided for @crossDeviceAutofillBackgroundEnableHint.
  ///
  /// In en, this message translates to:
  /// **'Keeps SafeBox running with a permanent notification so requests reach this device while the app is minimized. Passwords are never shared while the vault is locked.'**
  String get crossDeviceAutofillBackgroundEnableHint;

  /// No description provided for @crossDeviceAutofillDesktopReceiverTitle.
  ///
  /// In en, this message translates to:
  /// **'Receiving requests'**
  String get crossDeviceAutofillDesktopReceiverTitle;

  /// No description provided for @crossDeviceAutofillDesktopReceiverHint.
  ///
  /// In en, this message translates to:
  /// **'SafeBox accepts requests while it is running — minimized to tray is enough.'**
  String get crossDeviceAutofillDesktopReceiverHint;

  /// No description provided for @crossDeviceAutofillIncomingLockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Password request denied'**
  String get crossDeviceAutofillIncomingLockedTitle;

  /// No description provided for @crossDeviceAutofillIncomingLockedMessage.
  ///
  /// In en, this message translates to:
  /// **'{peer} asked for a password for {host}. Unlock SafeBox to allow it.'**
  String crossDeviceAutofillIncomingLockedMessage(String peer, String host);

  /// No description provided for @loginWithUsbKey.
  ///
  /// In en, this message translates to:
  /// **'Sign in with USB key'**
  String get loginWithUsbKey;

  /// No description provided for @usbLoginTitle.
  ///
  /// In en, this message translates to:
  /// **'USB key sign-in'**
  String get usbLoginTitle;

  /// No description provided for @usbLoginAction.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get usbLoginAction;

  /// No description provided for @usbLoginWrongPin.
  ///
  /// In en, this message translates to:
  /// **'Wrong PIN'**
  String get usbLoginWrongPin;

  /// No description provided for @usbLoginMismatch.
  ///
  /// In en, this message translates to:
  /// **'This USB key does not match the current vault. Rewrite it in Settings.'**
  String get usbLoginMismatch;

  /// No description provided for @usbLoginNotFound.
  ///
  /// In en, this message translates to:
  /// **'USB key not found. Reconnect the drive.'**
  String get usbLoginNotFound;

  /// No description provided for @usbLoginInvalid.
  ///
  /// In en, this message translates to:
  /// **'USB key file is corrupted'**
  String get usbLoginInvalid;

  /// No description provided for @usbLoginFailed.
  ///
  /// In en, this message translates to:
  /// **'USB sign-in failed'**
  String get usbLoginFailed;

  /// No description provided for @usbPinLabel.
  ///
  /// In en, this message translates to:
  /// **'PIN'**
  String get usbPinLabel;

  /// No description provided for @usbPinRepeatLabel.
  ///
  /// In en, this message translates to:
  /// **'Repeat PIN'**
  String get usbPinRepeatLabel;

  /// No description provided for @usbPinInvalid.
  ///
  /// In en, this message translates to:
  /// **'PIN must be 6–64 digits'**
  String get usbPinInvalid;

  /// No description provided for @usbPinsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'PINs do not match'**
  String get usbPinsDoNotMatch;

  /// No description provided for @usbKeySelectDrive.
  ///
  /// In en, this message translates to:
  /// **'USB drive'**
  String get usbKeySelectDrive;

  /// No description provided for @usbKeyTitle.
  ///
  /// In en, this message translates to:
  /// **'USB key'**
  String get usbKeyTitle;

  /// No description provided for @usbKeyHint.
  ///
  /// In en, this message translates to:
  /// **'Unlock the vault with a flash drive and PIN'**
  String get usbKeyHint;

  /// No description provided for @usbKeyInProgress.
  ///
  /// In en, this message translates to:
  /// **'In development'**
  String get usbKeyInProgress;

  /// No description provided for @usbKeyCreate.
  ///
  /// In en, this message translates to:
  /// **'Create USB key'**
  String get usbKeyCreate;

  /// No description provided for @usbKeyCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'Create USB key'**
  String get usbKeyCreateTitle;

  /// No description provided for @usbKeyCreateAction.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get usbKeyCreateAction;

  /// No description provided for @usbKeyRewrite.
  ///
  /// In en, this message translates to:
  /// **'Rewrite'**
  String get usbKeyRewrite;

  /// No description provided for @usbKeyRewriteTitle.
  ///
  /// In en, this message translates to:
  /// **'Rewrite USB key'**
  String get usbKeyRewriteTitle;

  /// No description provided for @usbKeyRewriteWarning.
  ///
  /// In en, this message translates to:
  /// **'The existing key file on this drive will be overwritten.'**
  String get usbKeyRewriteWarning;

  /// No description provided for @usbKeyDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get usbKeyDelete;

  /// No description provided for @usbKeyUnnamed.
  ///
  /// In en, this message translates to:
  /// **'USB key'**
  String get usbKeyUnnamed;

  /// No description provided for @usbKeyCreatedAt.
  ///
  /// In en, this message translates to:
  /// **'Created {date}'**
  String usbKeyCreatedAt(String date);

  /// No description provided for @usbKeyLabelLabel.
  ///
  /// In en, this message translates to:
  /// **'Drive label'**
  String get usbKeyLabelLabel;

  /// No description provided for @usbKeyPickFolder.
  ///
  /// In en, this message translates to:
  /// **'Choose folder'**
  String get usbKeyPickFolder;

  /// No description provided for @usbKeyNoDrives.
  ///
  /// In en, this message translates to:
  /// **'No removable drives found. Insert a flash drive or choose a folder.'**
  String get usbKeyNoDrives;

  /// No description provided for @usbKeyCreatedMsg.
  ///
  /// In en, this message translates to:
  /// **'USB key created'**
  String get usbKeyCreatedMsg;

  /// No description provided for @usbKeyRewrittenMsg.
  ///
  /// In en, this message translates to:
  /// **'USB key rewritten'**
  String get usbKeyRewrittenMsg;

  /// No description provided for @usbKeyDeletedMsg.
  ///
  /// In en, this message translates to:
  /// **'USB key deleted'**
  String get usbKeyDeletedMsg;

  /// No description provided for @usbKeyDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete USB key?'**
  String get usbKeyDeleteConfirmTitle;

  /// No description provided for @usbKeyDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'The key file will be deleted from \"{label}\". You will no longer be able to sign in with this drive.'**
  String usbKeyDeleteConfirm(String label);

  /// No description provided for @usbKeyWriteFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to write the USB key. Check the drive.'**
  String get usbKeyWriteFailed;

  /// No description provided for @usbKeyDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete the USB key'**
  String get usbKeyDeleteFailed;

  /// No description provided for @usbKeySessionLocked.
  ///
  /// In en, this message translates to:
  /// **'Vault is locked'**
  String get usbKeySessionLocked;

  /// No description provided for @usbKeyRotationWarning.
  ///
  /// In en, this message translates to:
  /// **'After a recovery reset with a new mnemonic (key rotation), the USB key becomes invalid and must be rewritten.'**
  String get usbKeyRotationWarning;

  /// No description provided for @resetPasswordUsbKeyWarning.
  ///
  /// In en, this message translates to:
  /// **'If you sign in with a USB key: after this reset it becomes invalid. Rewrite it in Settings → Security.'**
  String get resetPasswordUsbKeyWarning;

  /// No description provided for @usbKeyGrantDrive.
  ///
  /// In en, this message translates to:
  /// **'Select USB drive'**
  String get usbKeyGrantDrive;

  /// No description provided for @securityAnalysisLoadError.
  ///
  /// In en, this message translates to:
  /// **'Security analysis failed'**
  String get securityAnalysisLoadError;

  /// No description provided for @cloudBackupErrorStorage.
  ///
  /// In en, this message translates to:
  /// **'File system error. Check the backup folder.'**
  String get cloudBackupErrorStorage;

  /// No description provided for @cloudBackupErrorDecrypt.
  ///
  /// In en, this message translates to:
  /// **'Failed to decrypt backup: wrong password or corrupted file.'**
  String get cloudBackupErrorDecrypt;

  /// No description provided for @cloudBackupErrorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Backup operation failed.'**
  String get cloudBackupErrorGeneric;

  /// No description provided for @notificationChannelSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get notificationChannelSecurity;

  /// No description provided for @notificationChannelSecurityDescription.
  ///
  /// In en, this message translates to:
  /// **'Breaches and weak passwords'**
  String get notificationChannelSecurityDescription;

  /// No description provided for @notificationChannelSync.
  ///
  /// In en, this message translates to:
  /// **'Synchronization'**
  String get notificationChannelSync;

  /// No description provided for @notificationChannelSyncDescription.
  ///
  /// In en, this message translates to:
  /// **'Sync results and pairing requests'**
  String get notificationChannelSyncDescription;

  /// No description provided for @notificationChannelReminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get notificationChannelReminders;

  /// No description provided for @notificationChannelRemindersDescription.
  ///
  /// In en, this message translates to:
  /// **'Master password, backup and emergency access'**
  String get notificationChannelRemindersDescription;

  /// No description provided for @autofillChannelConfirmDescription.
  ///
  /// In en, this message translates to:
  /// **'Incoming password requests from paired devices'**
  String get autofillChannelConfirmDescription;

  /// No description provided for @notificationHibpTitle.
  ///
  /// In en, this message translates to:
  /// **'Breaches found'**
  String get notificationHibpTitle;

  /// No description provided for @notificationHibpBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Breaches found for {count} password} other{Breaches found for {count} passwords}}'**
  String notificationHibpBody(int count);

  /// No description provided for @notificationWeakReusedTitle.
  ///
  /// In en, this message translates to:
  /// **'Password check'**
  String get notificationWeakReusedTitle;

  /// No description provided for @notificationWeakOnlyBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Found {count} weak password} other{Found {count} weak passwords}}'**
  String notificationWeakOnlyBody(int count);

  /// No description provided for @notificationReusedOnlyBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Found {count} reused password} other{Found {count} reused passwords}}'**
  String notificationReusedOnlyBody(int count);

  /// No description provided for @notificationWeakReusedBody.
  ///
  /// In en, this message translates to:
  /// **'Weak passwords: {weak}, reused: {reused}'**
  String notificationWeakReusedBody(int weak, int reused);

  /// No description provided for @notificationMasterPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Master password'**
  String get notificationMasterPasswordTitle;

  /// No description provided for @notificationMasterPasswordAgeBody.
  ///
  /// In en, this message translates to:
  /// **'Master password has been in use for {days} days. Changing it is recommended'**
  String notificationMasterPasswordAgeBody(int days);

  /// No description provided for @notificationMasterPasswordWeakBody.
  ///
  /// In en, this message translates to:
  /// **'Master password is too weak. Changing it is recommended'**
  String get notificationMasterPasswordWeakBody;

  /// No description provided for @notificationPairingTitle.
  ///
  /// In en, this message translates to:
  /// **'Pairing request'**
  String get notificationPairingTitle;

  /// No description provided for @notificationPairingBody.
  ///
  /// In en, this message translates to:
  /// **'Device {device} requested pairing'**
  String notificationPairingBody(String device);

  /// No description provided for @notificationLegacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Emergency access'**
  String get notificationLegacyTitle;

  /// No description provided for @notificationLegacyInactivePart.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, one{You have not signed in for {days} day} other{You have not signed in for {days} days}}'**
  String notificationLegacyInactivePart(int days);

  /// No description provided for @notificationLegacyWarningPart.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, one{Emergency access activates in {days} day} other{Emergency access activates in {days} days}}'**
  String notificationLegacyWarningPart(int days);

  /// No description provided for @notificationLegacyActivatedPart.
  ///
  /// In en, this message translates to:
  /// **'Emergency access mode is activated'**
  String get notificationLegacyActivatedPart;

  /// No description provided for @notificationSyncPushed.
  ///
  /// In en, this message translates to:
  /// **'sent {count}'**
  String notificationSyncPushed(int count);

  /// No description provided for @notificationSyncImported.
  ///
  /// In en, this message translates to:
  /// **'imported {count}'**
  String notificationSyncImported(int count);

  /// No description provided for @notificationSyncUpdated.
  ///
  /// In en, this message translates to:
  /// **'updated {count}'**
  String notificationSyncUpdated(int count);

  /// No description provided for @notificationSyncDeleted.
  ///
  /// In en, this message translates to:
  /// **'deleted {count}'**
  String notificationSyncDeleted(int count);

  /// No description provided for @notificationSyncConflicts.
  ///
  /// In en, this message translates to:
  /// **'conflicts {count}'**
  String notificationSyncConflicts(int count);

  /// No description provided for @notificationCloudBackupTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get notificationCloudBackupTitle;

  /// No description provided for @notificationCloudBackupBody.
  ///
  /// In en, this message translates to:
  /// **'Cloud backup has not been created for {days} days. Creating a backup is recommended'**
  String notificationCloudBackupBody(int days);

  /// No description provided for @notificationsOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get notificationsOpenSettings;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @notificationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Categories, types, intervals and quiet hours'**
  String get notificationsSubtitle;

  /// No description provided for @notificationsGeneralSection.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get notificationsGeneralSection;

  /// No description provided for @notificationsEnabled.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsEnabled;

  /// No description provided for @notificationsCategorySecurity.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get notificationsCategorySecurity;

  /// No description provided for @notificationsCategorySecurityHint.
  ///
  /// In en, this message translates to:
  /// **'Breached and weak passwords'**
  String get notificationsCategorySecurityHint;

  /// No description provided for @notificationsCategorySync.
  ///
  /// In en, this message translates to:
  /// **'Synchronization'**
  String get notificationsCategorySync;

  /// No description provided for @notificationsCategorySyncHint.
  ///
  /// In en, this message translates to:
  /// **'Pairing requests and sync results'**
  String get notificationsCategorySyncHint;

  /// No description provided for @notificationsCategoryReminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get notificationsCategoryReminders;

  /// No description provided for @notificationsCategoryRemindersHint.
  ///
  /// In en, this message translates to:
  /// **'Master password, backup, emergency access'**
  String get notificationsCategoryRemindersHint;

  /// No description provided for @notificationsTypesSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security — types'**
  String get notificationsTypesSecurity;

  /// No description provided for @notificationsTypesSync.
  ///
  /// In en, this message translates to:
  /// **'Synchronization — types'**
  String get notificationsTypesSync;

  /// No description provided for @notificationsTypesReminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders — types'**
  String get notificationsTypesReminders;

  /// No description provided for @notificationTypeHibp.
  ///
  /// In en, this message translates to:
  /// **'Breaches found (HIBP)'**
  String get notificationTypeHibp;

  /// No description provided for @notificationTypeHibpHint.
  ///
  /// In en, this message translates to:
  /// **'Also marks affected entries in the list'**
  String get notificationTypeHibpHint;

  /// No description provided for @notificationTypeWeakReused.
  ///
  /// In en, this message translates to:
  /// **'Weak and reused passwords'**
  String get notificationTypeWeakReused;

  /// No description provided for @notificationTypeWeakReusedHint.
  ///
  /// In en, this message translates to:
  /// **'Summary of the scheduled check'**
  String get notificationTypeWeakReusedHint;

  /// No description provided for @notificationTypeMasterPassword.
  ///
  /// In en, this message translates to:
  /// **'Master password change reminder'**
  String get notificationTypeMasterPassword;

  /// No description provided for @notificationTypeMasterPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Age takes priority over weakness'**
  String get notificationTypeMasterPasswordHint;

  /// No description provided for @notificationTypePairing.
  ///
  /// In en, this message translates to:
  /// **'Pairing request'**
  String get notificationTypePairing;

  /// No description provided for @notificationTypePairingHint.
  ///
  /// In en, this message translates to:
  /// **'Only when the app is in the background'**
  String get notificationTypePairingHint;

  /// No description provided for @notificationTypeLegacyWarning.
  ///
  /// In en, this message translates to:
  /// **'Emergency access is approaching'**
  String get notificationTypeLegacyWarning;

  /// No description provided for @notificationTypeLegacyWarningHint.
  ///
  /// In en, this message translates to:
  /// **'3 days before activation, ignores quiet hours'**
  String get notificationTypeLegacyWarningHint;

  /// No description provided for @notificationTypeLegacyActivation.
  ///
  /// In en, this message translates to:
  /// **'Emergency access activated'**
  String get notificationTypeLegacyActivation;

  /// No description provided for @notificationTypeLegacyActivationHint.
  ///
  /// In en, this message translates to:
  /// **'Critical, ignores quiet hours'**
  String get notificationTypeLegacyActivationHint;

  /// No description provided for @notificationTypeSyncCompleted.
  ///
  /// In en, this message translates to:
  /// **'Synchronization completed'**
  String get notificationTypeSyncCompleted;

  /// No description provided for @notificationTypeSyncCompletedHint.
  ///
  /// In en, this message translates to:
  /// **'Only real changes, only in the background'**
  String get notificationTypeSyncCompletedHint;

  /// No description provided for @notificationTypeCloudBackup.
  ///
  /// In en, this message translates to:
  /// **'Cloud backup reminder'**
  String get notificationTypeCloudBackup;

  /// No description provided for @notificationTypeCloudBackupHint.
  ///
  /// In en, this message translates to:
  /// **'Only when a backup folder is selected'**
  String get notificationTypeCloudBackupHint;

  /// No description provided for @notificationsPeriodsSection.
  ///
  /// In en, this message translates to:
  /// **'Check intervals'**
  String get notificationsPeriodsSection;

  /// No description provided for @notificationsHibpInterval.
  ///
  /// In en, this message translates to:
  /// **'Breach check (HIBP)'**
  String get notificationsHibpInterval;

  /// No description provided for @notificationsHibpIntervalHint.
  ///
  /// In en, this message translates to:
  /// **'Runs only while the vault is unlocked'**
  String get notificationsHibpIntervalHint;

  /// No description provided for @notificationsWeakReusedInterval.
  ///
  /// In en, this message translates to:
  /// **'Weak and reused passwords'**
  String get notificationsWeakReusedInterval;

  /// No description provided for @notificationsMasterReminderPeriod.
  ///
  /// In en, this message translates to:
  /// **'Master password reminder'**
  String get notificationsMasterReminderPeriod;

  /// No description provided for @notificationsCloudBackupPeriod.
  ///
  /// In en, this message translates to:
  /// **'Cloud backup reminder'**
  String get notificationsCloudBackupPeriod;

  /// No description provided for @notificationsIntervalOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get notificationsIntervalOff;

  /// No description provided for @notificationsEveryHours.
  ///
  /// In en, this message translates to:
  /// **'{hours, plural, one{Every hour} other{Every {hours} hours}}'**
  String notificationsEveryHours(int hours);

  /// No description provided for @notificationsEveryDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, one{Every day} other{Every {days} days}}'**
  String notificationsEveryDays(int days);

  /// No description provided for @notificationsQuietHoursSection.
  ///
  /// In en, this message translates to:
  /// **'Quiet hours'**
  String get notificationsQuietHoursSection;

  /// No description provided for @notificationsQuietHours.
  ///
  /// In en, this message translates to:
  /// **'Quiet hours'**
  String get notificationsQuietHours;

  /// No description provided for @notificationsQuietHoursHint.
  ///
  /// In en, this message translates to:
  /// **'Regular notifications are suppressed in this interval'**
  String get notificationsQuietHoursHint;

  /// No description provided for @notificationsQuietHoursStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get notificationsQuietHoursStart;

  /// No description provided for @notificationsQuietHoursEnd.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get notificationsQuietHoursEnd;

  /// No description provided for @notificationsQuietHoursCriticalHint.
  ///
  /// In en, this message translates to:
  /// **'Does not affect critical notifications: emergency access warning and activation'**
  String get notificationsQuietHoursCriticalHint;

  /// No description provided for @notificationsChecksSection.
  ///
  /// In en, this message translates to:
  /// **'Manual checks'**
  String get notificationsChecksSection;

  /// No description provided for @notificationsRunHibp.
  ///
  /// In en, this message translates to:
  /// **'Check for breaches'**
  String get notificationsRunHibp;

  /// No description provided for @notificationsRunWeakReused.
  ///
  /// In en, this message translates to:
  /// **'Check weak and reused passwords'**
  String get notificationsRunWeakReused;

  /// No description provided for @notificationsRunReminders.
  ///
  /// In en, this message translates to:
  /// **'Check reminders'**
  String get notificationsRunReminders;

  /// No description provided for @notificationsChecksHint.
  ///
  /// In en, this message translates to:
  /// **'Breach and password checks require an unlocked vault'**
  String get notificationsChecksHint;

  /// No description provided for @notificationsCheckDone.
  ///
  /// In en, this message translates to:
  /// **'Check completed'**
  String get notificationsCheckDone;

  /// No description provided for @notificationsCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'Check failed'**
  String get notificationsCheckFailed;

  /// No description provided for @notificationsUnlockRequired.
  ///
  /// In en, this message translates to:
  /// **'Unlock the vault first'**
  String get notificationsUnlockRequired;

  /// No description provided for @passwordLeakedBadge.
  ///
  /// In en, this message translates to:
  /// **'Found in a breach'**
  String get passwordLeakedBadge;

  /// No description provided for @passwordLeakedWarningTitle.
  ///
  /// In en, this message translates to:
  /// **'Password found in breaches'**
  String get passwordLeakedWarningTitle;

  /// No description provided for @passwordLeakedWarningMessage.
  ///
  /// In en, this message translates to:
  /// **'This password appears in known breach databases. Changing it is recommended.'**
  String get passwordLeakedWarningMessage;

  /// No description provided for @passwordLeakedWarningAction.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get passwordLeakedWarningAction;

  /// No description provided for @vaultSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search entries'**
  String get vaultSearchHint;

  /// No description provided for @vaultSearchClear.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get vaultSearchClear;

  /// No description provided for @vaultFiltersTitle.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get vaultFiltersTitle;

  /// No description provided for @vaultFiltersApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get vaultFiltersApply;

  /// No description provided for @vaultFiltersReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get vaultFiltersReset;

  /// No description provided for @vaultFilterSort.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get vaultFilterSort;

  /// No description provided for @vaultFilterSortName.
  ///
  /// In en, this message translates to:
  /// **'By name'**
  String get vaultFilterSortName;

  /// No description provided for @vaultFilterSortUpdated.
  ///
  /// In en, this message translates to:
  /// **'By last modified'**
  String get vaultFilterSortUpdated;

  /// No description provided for @vaultFilterSortStrength.
  ///
  /// In en, this message translates to:
  /// **'By strength'**
  String get vaultFilterSortStrength;

  /// No description provided for @vaultFilterTags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get vaultFilterTags;

  /// No description provided for @vaultFilterFavorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites only'**
  String get vaultFilterFavorites;

  /// No description provided for @vaultFilterStrength.
  ///
  /// In en, this message translates to:
  /// **'Password strength'**
  String get vaultFilterStrength;

  /// No description provided for @vaultFilterStrengthAll.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get vaultFilterStrengthAll;

  /// No description provided for @vaultFilterStrengthWeak.
  ///
  /// In en, this message translates to:
  /// **'Weak'**
  String get vaultFilterStrengthWeak;

  /// No description provided for @vaultFilterStrengthMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get vaultFilterStrengthMedium;

  /// No description provided for @vaultFilterStrengthStrong.
  ///
  /// In en, this message translates to:
  /// **'Strong'**
  String get vaultFilterStrengthStrong;

  /// No description provided for @vaultFilterTotp.
  ///
  /// In en, this message translates to:
  /// **'Two-factor code'**
  String get vaultFilterTotp;

  /// No description provided for @vaultFilterTotpAny.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get vaultFilterTotpAny;

  /// No description provided for @vaultFilterTotpWith.
  ///
  /// In en, this message translates to:
  /// **'With code'**
  String get vaultFilterTotpWith;

  /// No description provided for @vaultFilterTotpWithout.
  ///
  /// In en, this message translates to:
  /// **'Without code'**
  String get vaultFilterTotpWithout;

  /// No description provided for @vaultFilterDate.
  ///
  /// In en, this message translates to:
  /// **'Date range'**
  String get vaultFilterDate;

  /// No description provided for @vaultFilterDateCreated.
  ///
  /// In en, this message translates to:
  /// **'Created date'**
  String get vaultFilterDateCreated;

  /// No description provided for @vaultFilterDateUpdated.
  ///
  /// In en, this message translates to:
  /// **'Modified date'**
  String get vaultFilterDateUpdated;

  /// No description provided for @vaultFilterDateAny.
  ///
  /// In en, this message translates to:
  /// **'No range set'**
  String get vaultFilterDateAny;

  /// No description provided for @vaultFilterDatePick.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get vaultFilterDatePick;

  /// No description provided for @vaultFilterDateClear.
  ///
  /// In en, this message translates to:
  /// **'Clear range'**
  String get vaultFilterDateClear;

  /// No description provided for @vaultFilterDateRangeTitle.
  ///
  /// In en, this message translates to:
  /// **'Select date range'**
  String get vaultFilterDateRangeTitle;

  /// No description provided for @vaultFilterDateRangeSave.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get vaultFilterDateRangeSave;

  /// No description provided for @vaultFilterDateFrom.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get vaultFilterDateFrom;

  /// No description provided for @vaultFilterDateTo.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get vaultFilterDateTo;

  /// No description provided for @vaultFilterBank.
  ///
  /// In en, this message translates to:
  /// **'Bank'**
  String get vaultFilterBank;

  /// No description provided for @vaultFilterIssuer.
  ///
  /// In en, this message translates to:
  /// **'Issuer'**
  String get vaultFilterIssuer;

  /// No description provided for @vaultFilterAlgorithm.
  ///
  /// In en, this message translates to:
  /// **'Algorithm'**
  String get vaultFilterAlgorithm;

  /// No description provided for @vaultFilterLength.
  ///
  /// In en, this message translates to:
  /// **'Note length'**
  String get vaultFilterLength;

  /// No description provided for @vaultFilterContacts.
  ///
  /// In en, this message translates to:
  /// **'Contacts'**
  String get vaultFilterContacts;

  /// No description provided for @vaultFilterOptions.
  ///
  /// In en, this message translates to:
  /// **'Options'**
  String get vaultFilterOptions;

  /// No description provided for @recoveryKitDownloadButton.
  ///
  /// In en, this message translates to:
  /// **'Download Recovery Kit (PDF)'**
  String get recoveryKitDownloadButton;

  /// No description provided for @recoveryKitWarningTitle.
  ///
  /// In en, this message translates to:
  /// **'File contains secrets'**
  String get recoveryKitWarningTitle;

  /// No description provided for @recoveryKitWarningMessage.
  ///
  /// In en, this message translates to:
  /// **'The PDF will contain your recovery phrase and secret shares in plain text. Store it separately from this device and never share it with anyone. Safer: print it and keep it in a safe.'**
  String get recoveryKitWarningMessage;

  /// No description provided for @recoveryKitSaved.
  ///
  /// In en, this message translates to:
  /// **'Recovery Kit saved'**
  String get recoveryKitSaved;

  /// No description provided for @recoveryKitFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to create Recovery Kit'**
  String get recoveryKitFailed;

  /// No description provided for @recoveryKitPdfTitle.
  ///
  /// In en, this message translates to:
  /// **'SafeBox — Recovery Kit'**
  String get recoveryKitPdfTitle;

  /// No description provided for @recoveryKitPdfVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String recoveryKitPdfVersion(String version);

  /// No description provided for @recoveryKitPdfDevice.
  ///
  /// In en, this message translates to:
  /// **'Device: {device}'**
  String recoveryKitPdfDevice(String device);

  /// No description provided for @recoveryKitPdfDate.
  ///
  /// In en, this message translates to:
  /// **'Created: {date}'**
  String recoveryKitPdfDate(String date);

  /// No description provided for @recoveryKitPdfInstructionsTitle.
  ///
  /// In en, this message translates to:
  /// **'How to restore access'**
  String get recoveryKitPdfInstructionsTitle;

  /// No description provided for @recoveryKitPdfMnemonicInstruction.
  ///
  /// In en, this message translates to:
  /// **'Option 1 — recovery phrase: on the login screen choose \"Forgot password\", enter all words in order and set a new master password.'**
  String get recoveryKitPdfMnemonicInstruction;

  /// No description provided for @recoveryKitPdfSssInstruction.
  ///
  /// In en, this message translates to:
  /// **'Option 2 — secret shares (Digital Legacy): collect at least {threshold} of {total} shares, open Emergency recovery, scan or enter them and set a new master password.'**
  String recoveryKitPdfSssInstruction(int threshold, int total);

  /// No description provided for @recoveryKitPdfMnemonicTitle.
  ///
  /// In en, this message translates to:
  /// **'Recovery phrase ({count} words)'**
  String recoveryKitPdfMnemonicTitle(int count);

  /// No description provided for @recoveryKitPdfSharesTitle.
  ///
  /// In en, this message translates to:
  /// **'Secret shares: {total} total, {threshold} required'**
  String recoveryKitPdfSharesTitle(int threshold, int total);

  /// No description provided for @recoveryKitPdfShareLabel.
  ///
  /// In en, this message translates to:
  /// **'Share {index} of {total}'**
  String recoveryKitPdfShareLabel(int index, int total);

  /// No description provided for @recoveryKitPdfScanHint.
  ///
  /// In en, this message translates to:
  /// **'Scan the QR code or enter the value below manually.'**
  String get recoveryKitPdfScanHint;

  /// No description provided for @recoveryKitPdfWarning.
  ///
  /// In en, this message translates to:
  /// **'Store this file separately from your device. Do not give it to third parties. Safer: print it and keep it in a safe.'**
  String get recoveryKitPdfWarning;

  /// No description provided for @settingsWindowsHello.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Windows Hello'**
  String get settingsWindowsHello;

  /// No description provided for @settingsWindowsHelloHint.
  ///
  /// In en, this message translates to:
  /// **'Unlock SafeBox via Windows Hello (PIN or biometrics)'**
  String get settingsWindowsHelloHint;

  /// No description provided for @loginWithWindowsHello.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Windows Hello'**
  String get loginWithWindowsHello;

  /// No description provided for @windowsHelloPromptEnable.
  ///
  /// In en, this message translates to:
  /// **'Confirm Windows Hello to enable sign-in'**
  String get windowsHelloPromptEnable;

  /// No description provided for @windowsHelloPromptUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock SafeBox with Windows Hello'**
  String get windowsHelloPromptUnlock;

  /// No description provided for @notificationsPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Permission not granted. Enable notifications in system settings: Apps → SafeBox → Notifications.'**
  String get notificationsPermissionDenied;

  /// No description provided for @notificationsEnabledHint.
  ///
  /// In en, this message translates to:
  /// **'Breaches, sync and reminders.'**
  String get notificationsEnabledHint;

  /// No description provided for @navPanelOrderHint.
  ///
  /// In en, this message translates to:
  /// **'Drag sections by the handle to reorder them.'**
  String get navPanelOrderHint;

  /// No description provided for @navPanelAvailableSections.
  ///
  /// In en, this message translates to:
  /// **'Available sections'**
  String get navPanelAvailableSections;

  /// No description provided for @navPanelDragHandle.
  ///
  /// In en, this message translates to:
  /// **'Reorder section'**
  String get navPanelDragHandle;

  /// No description provided for @accessibilityAutofillEnable.
  ///
  /// In en, this message translates to:
  /// **'Accessibility autofill'**
  String get accessibilityAutofillEnable;

  /// No description provided for @accessibilityAutofillEnableHint.
  ///
  /// In en, this message translates to:
  /// **'Floating SafeBox icon over password fields in other apps. Works where system autofill is not available.'**
  String get accessibilityAutofillEnableHint;

  /// No description provided for @accessibilityAutofillStatusTitle.
  ///
  /// In en, this message translates to:
  /// **'Service status'**
  String get accessibilityAutofillStatusTitle;

  /// No description provided for @accessibilityAutofillStatusEnabled.
  ///
  /// In en, this message translates to:
  /// **'Enabled in system settings'**
  String get accessibilityAutofillStatusEnabled;

  /// No description provided for @accessibilityAutofillStatusDisabled.
  ///
  /// In en, this message translates to:
  /// **'Disabled. Turn on SafeBox in accessibility settings.'**
  String get accessibilityAutofillStatusDisabled;

  /// No description provided for @accessibilityAutofillStatusError.
  ///
  /// In en, this message translates to:
  /// **'Could not read service status. Tap to retry.'**
  String get accessibilityAutofillStatusError;

  /// No description provided for @accessibilityAutofillOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open accessibility settings'**
  String get accessibilityAutofillOpenSettings;

  /// No description provided for @accessibilityAutofillDescription.
  ///
  /// In en, this message translates to:
  /// **'Android requires the accessibility permission for the floating icon. SafeBox only detects focused input fields and fills credentials after you pick an entry. It never records your input.'**
  String get accessibilityAutofillDescription;

  /// No description provided for @accessibilityAutofillToggleError.
  ///
  /// In en, this message translates to:
  /// **'Could not save the setting'**
  String get accessibilityAutofillToggleError;

  /// No description provided for @settingsClipboardSection.
  ///
  /// In en, this message translates to:
  /// **'Clipboard'**
  String get settingsClipboardSection;

  /// No description provided for @clipboardClearEnabled.
  ///
  /// In en, this message translates to:
  /// **'Clear clipboard after copy'**
  String get clipboardClearEnabled;

  /// No description provided for @clipboardClearEnabledHint.
  ///
  /// In en, this message translates to:
  /// **'Automatically wipe sensitive values'**
  String get clipboardClearEnabledHint;

  /// No description provided for @clipboardClearSeconds.
  ///
  /// In en, this message translates to:
  /// **'Clear after'**
  String get clipboardClearSeconds;

  /// No description provided for @clipboardSecondsFmt.
  ///
  /// In en, this message translates to:
  /// **'{seconds, plural, one{1 second} other{{seconds} seconds}}'**
  String clipboardSecondsFmt(int seconds);

  /// No description provided for @clipboardClearMode.
  ///
  /// In en, this message translates to:
  /// **'Clear mode'**
  String get clipboardClearMode;

  /// No description provided for @clipboardModeSafe.
  ///
  /// In en, this message translates to:
  /// **'Safe'**
  String get clipboardModeSafe;

  /// No description provided for @clipboardModeAggressive.
  ///
  /// In en, this message translates to:
  /// **'Aggressive'**
  String get clipboardModeAggressive;

  /// No description provided for @clipboardModeSafeDesc.
  ///
  /// In en, this message translates to:
  /// **'Verify the copied value hasn\'t changed before clearing (skipped in background on Android 10+ and on Wayland)'**
  String get clipboardModeSafeDesc;

  /// No description provided for @clipboardModeAggressiveDesc.
  ///
  /// In en, this message translates to:
  /// **'Always clear the clipboard after the timer (may erase values copied by other apps)'**
  String get clipboardModeAggressiveDesc;

  /// No description provided for @clipboardWaylandWarning.
  ///
  /// In en, this message translates to:
  /// **'Wayland session detected'**
  String get clipboardWaylandWarning;

  /// No description provided for @clipboardWaylandWarningHint.
  ///
  /// In en, this message translates to:
  /// **'Only values copied by this app will be cleared; new copies from other apps cannot be detected'**
  String get clipboardWaylandWarningHint;

  /// No description provided for @clipboardCopiedSensitive.
  ///
  /// In en, this message translates to:
  /// **'Copied. Clipboard will be cleared in {seconds}s'**
  String clipboardCopiedSensitive(int seconds);

  /// No description provided for @loginWithFace.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Face Unlock'**
  String get loginWithFace;

  /// No description provided for @loginWithFingerprint.
  ///
  /// In en, this message translates to:
  /// **'Sign in with fingerprint'**
  String get loginWithFingerprint;

  /// No description provided for @loginWithBiometricsGeneric.
  ///
  /// In en, this message translates to:
  /// **'Sign in with biometrics'**
  String get loginWithBiometricsGeneric;

  /// No description provided for @settingsFaceUnlock.
  ///
  /// In en, this message translates to:
  /// **'Face Unlock'**
  String get settingsFaceUnlock;

  /// No description provided for @settingsFingerprint.
  ///
  /// In en, this message translates to:
  /// **'Fingerprint unlock'**
  String get settingsFingerprint;

  /// No description provided for @settingsBiometricsGeneric.
  ///
  /// In en, this message translates to:
  /// **'Biometric unlock'**
  String get settingsBiometricsGeneric;

  /// No description provided for @otpLinkConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Add OTP account from link?'**
  String get otpLinkConfirmTitle;

  /// No description provided for @otpLinkAlreadyExists.
  ///
  /// In en, this message translates to:
  /// **'This OTP account already exists'**
  String get otpLinkAlreadyExists;

  /// No description provided for @otpFieldType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get otpFieldType;

  /// No description provided for @otpTypeTotp.
  ///
  /// In en, this message translates to:
  /// **'Time-based (TOTP)'**
  String get otpTypeTotp;

  /// No description provided for @otpTypeHotp.
  ///
  /// In en, this message translates to:
  /// **'Counter-based (HOTP)'**
  String get otpTypeHotp;

  /// No description provided for @otpFieldCounter.
  ///
  /// In en, this message translates to:
  /// **'Counter'**
  String get otpFieldCounter;

  /// No description provided for @otpNextCode.
  ///
  /// In en, this message translates to:
  /// **'Next code'**
  String get otpNextCode;

  /// No description provided for @settingsPrivacyCover.
  ///
  /// In en, this message translates to:
  /// **'Hide content when switching apps'**
  String get settingsPrivacyCover;

  /// No description provided for @settingsPrivacyCoverHint.
  ///
  /// In en, this message translates to:
  /// **'Show a privacy screen instead of your data in the app switcher and when the window loses focus'**
  String get settingsPrivacyCoverHint;

  /// No description provided for @privacyCoverHidden.
  ///
  /// In en, this message translates to:
  /// **'Content hidden'**
  String get privacyCoverHidden;

  /// No description provided for @securityPresetSection.
  ///
  /// In en, this message translates to:
  /// **'Quick security setup'**
  String get securityPresetSection;

  /// No description provided for @securityPresetSectionHint.
  ///
  /// In en, this message translates to:
  /// **'Ready-made protection profiles. Changing individual settings manually switches the level to Custom.'**
  String get securityPresetSectionHint;

  /// No description provided for @securityPresetWeak.
  ///
  /// In en, this message translates to:
  /// **'Weak'**
  String get securityPresetWeak;

  /// No description provided for @securityPresetMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get securityPresetMedium;

  /// No description provided for @securityPresetStrong.
  ///
  /// In en, this message translates to:
  /// **'Strong'**
  String get securityPresetStrong;

  /// No description provided for @securityPresetCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get securityPresetCustom;

  /// No description provided for @securityPresetWeakHint.
  ///
  /// In en, this message translates to:
  /// **'Minimal restrictions'**
  String get securityPresetWeakHint;

  /// No description provided for @securityPresetMediumHint.
  ///
  /// In en, this message translates to:
  /// **'Balance of security and convenience'**
  String get securityPresetMediumHint;

  /// No description provided for @securityPresetStrongHint.
  ///
  /// In en, this message translates to:
  /// **'Maximum protection'**
  String get securityPresetStrongHint;

  /// No description provided for @securityPresetCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current level: {preset}'**
  String securityPresetCurrent(String preset);

  /// No description provided for @securityPresetConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Apply the \"{preset}\" preset?'**
  String securityPresetConfirmTitle(String preset);

  /// No description provided for @securityPresetConfirmHint.
  ///
  /// In en, this message translates to:
  /// **'The following settings will change:'**
  String get securityPresetConfirmHint;

  /// No description provided for @securityPresetNoChanges.
  ///
  /// In en, this message translates to:
  /// **'Settings already match this preset.'**
  String get securityPresetNoChanges;

  /// No description provided for @securityPresetApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get securityPresetApply;

  /// No description provided for @securityPresetApplied.
  ///
  /// In en, this message translates to:
  /// **'Preset \"{preset}\" applied'**
  String securityPresetApplied(String preset);

  /// No description provided for @securityPresetApplyError.
  ///
  /// In en, this message translates to:
  /// **'Failed to apply the preset'**
  String get securityPresetApplyError;

  /// No description provided for @securityPresetBiometricsOffer.
  ///
  /// In en, this message translates to:
  /// **'You will be offered to enable biometrics after applying.'**
  String get securityPresetBiometricsOffer;

  /// No description provided for @securityPresetBiometricsRemoveHint.
  ///
  /// In en, this message translates to:
  /// **'The stored biometric password will be removed.'**
  String get securityPresetBiometricsRemoveHint;

  /// No description provided for @securityPresetFieldAutoLock.
  ///
  /// In en, this message translates to:
  /// **'Auto-lock'**
  String get securityPresetFieldAutoLock;

  /// No description provided for @securityPresetFieldBiometrics.
  ///
  /// In en, this message translates to:
  /// **'Biometrics'**
  String get securityPresetFieldBiometrics;

  /// No description provided for @securityPresetFieldScreenshot.
  ///
  /// In en, this message translates to:
  /// **'Screenshot protection'**
  String get securityPresetFieldScreenshot;

  /// No description provided for @securityPresetFieldPrivacyCover.
  ///
  /// In en, this message translates to:
  /// **'Privacy cover'**
  String get securityPresetFieldPrivacyCover;

  /// No description provided for @securityPresetFieldClipboard.
  ///
  /// In en, this message translates to:
  /// **'Clipboard clearing'**
  String get securityPresetFieldClipboard;

  /// No description provided for @securityPresetFieldCrossDevice.
  ///
  /// In en, this message translates to:
  /// **'Cross-device autofill'**
  String get securityPresetFieldCrossDevice;

  /// No description provided for @securityPresetFieldCrossDeviceConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Autofill confirmation'**
  String get securityPresetFieldCrossDeviceConfirmation;

  /// No description provided for @securityPresetFieldCrossDeviceBackground.
  ///
  /// In en, this message translates to:
  /// **'Background autofill receiver'**
  String get securityPresetFieldCrossDeviceBackground;

  /// No description provided for @securityPresetFieldNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get securityPresetFieldNotifications;

  /// No description provided for @securityPresetFieldWeakReused.
  ///
  /// In en, this message translates to:
  /// **'Weak password reminders'**
  String get securityPresetFieldWeakReused;

  /// No description provided for @securityPresetOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get securityPresetOn;

  /// No description provided for @securityPresetOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get securityPresetOff;

  /// No description provided for @securityPresetNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get securityPresetNever;

  /// No description provided for @securityPresetMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String securityPresetMinutes(int minutes);

  /// No description provided for @securityPresetSeconds.
  ///
  /// In en, this message translates to:
  /// **'{seconds} s'**
  String securityPresetSeconds(int seconds);

  /// No description provided for @securityPresetNotificationsAll.
  ///
  /// In en, this message translates to:
  /// **'On (all categories)'**
  String get securityPresetNotificationsAll;

  /// No description provided for @settingsAdvancedSection.
  ///
  /// In en, this message translates to:
  /// **'Advanced settings'**
  String get settingsAdvancedSection;

  /// No description provided for @settingsShowAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Show advanced settings'**
  String get settingsShowAdvanced;

  /// No description provided for @settingsShowAdvancedHint.
  ///
  /// In en, this message translates to:
  /// **'Notifications, clipboard, autofill, hotkeys, device and more'**
  String get settingsShowAdvancedHint;

  /// No description provided for @screenshotProtectionRestartTitle.
  ///
  /// In en, this message translates to:
  /// **'Restart required'**
  String get screenshotProtectionRestartTitle;

  /// No description provided for @screenshotProtectionRestartMessage.
  ///
  /// In en, this message translates to:
  /// **'The screenshot protection change will take effect after the app restarts.'**
  String get screenshotProtectionRestartMessage;

  /// No description provided for @screenshotProtectionRestartNow.
  ///
  /// In en, this message translates to:
  /// **'Restart'**
  String get screenshotProtectionRestartNow;

  /// No description provided for @screenshotProtectionRestartLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get screenshotProtectionRestartLater;

  /// No description provided for @screenshotProtectionUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Screenshot protection is not supported on this platform.'**
  String get screenshotProtectionUnsupported;

  /// No description provided for @screenshotProtectionApplyError.
  ///
  /// In en, this message translates to:
  /// **'Failed to apply screenshot protection.'**
  String get screenshotProtectionApplyError;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ru':
      return AppLocalizationsRu();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
