// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get language => 'English';

  @override
  String get appName => 'SafeBox';

  @override
  String get unknown => 'Unknown';

  @override
  String get login => 'Login';

  @override
  String get password => 'Password';

  @override
  String get description => 'Description';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get apply => 'Apply';

  @override
  String get error => 'Error';

  @override
  String get delete => 'Delete';

  @override
  String get deleted => 'Deleted';

  @override
  String get close => 'Close';

  @override
  String get search => 'Search';

  @override
  String get copy => 'Copy';

  @override
  String get clear => 'Clear';

  @override
  String get add => 'Add';

  @override
  String get edit => 'Edit';

  @override
  String get discover => 'Discover';

  @override
  String get stop => 'Stop';

  @override
  String get checkAll => 'Check all';

  @override
  String get uncheckAll => 'Uncheck all';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get refresh => 'Refresh';

  @override
  String get restore => 'Restore';

  @override
  String get rollback => 'Rollback';

  @override
  String get share => 'Share';

  @override
  String get disable => 'Disable';

  @override
  String get confirm => 'Confirm';

  @override
  String get commonContinue => 'Continue';

  @override
  String get commonDone => 'Done';

  @override
  String get selection => 'Selection';

  @override
  String selectedCount(int count) {
    return 'Selected: $count';
  }

  @override
  String get minutesPrefix => 'min.';

  @override
  String get secondsPrefix => 'sec.';

  @override
  String get piecesPrefix => 'pcs.';

  @override
  String errorMsg(String message) {
    return 'Error: $message';
  }

  @override
  String get enterValue => 'Enter value';

  @override
  String notInCaseError(String state) {
    return 'State \"$state\" not supported';
  }

  @override
  String get loginTitle => 'Enter master-password';

  @override
  String get loginLabel => 'Master-password';

  @override
  String get signIn => 'Sign In';

  @override
  String get authReasonText => 'Enter to SafeBox';

  @override
  String get appInfo =>
      'SafeBox is a secure storage for your confidential data: passwords, bank details, personal notes and other sensitive information. The application uses strong encryption, ensuring that your data remains inaccessible to outsiders. All information is stored locally on your device, without being transferred to external servers. Access to the content is protected by a master password or biometric authentication (fingerprint or face recognition). SafeBox provides maximum privacy: You are in full control of your data, and its security is backed by modern cryptographic technologies.';

  @override
  String get privacyPolicy =>
      'SafeBox does not collect or transfer your personal or confidential data to third parties. All information is stored exclusively on your device and encrypted using modern cryptographic algorithms. Access to the data is possible only after entering the master password or passing biometric verification. Deleting an application permanently deletes all the data stored in it. We will notify you of any changes to the privacy policy directly in the app.';

  @override
  String get cannotCheckAuthException =>
      'Device does not support biometrics verification';

  @override
  String get biometricsNotSupportedInDeviceException =>
      'Device does not support credential switching';

  @override
  String get chekcBiometricsNotSetsException =>
      'Biometrics verification is not configured on the device';

  @override
  String get attempsErrorMessage => 'Too many failed attempts';

  @override
  String get notAuthenticatedMessage => 'Couldn\'t confirm identity';

  @override
  String lockoutMessage(String message) {
    return 'Access is blocked for $message';
  }

  @override
  String get invalidPasswordError => 'Invalid master password';

  @override
  String get enterPasswordMsg => 'Enter the master password to access the data';

  @override
  String get createPasswordMsg =>
      'Create a master password. Don\'t forget him!';

  @override
  String get biometricsPluginNotSupportedWarning =>
      'Biometrics are unavailable';

  @override
  String get disabledWidgetBiometricsText => 'Not supported';

  @override
  String get disabledWidgetBiometricsInfo =>
      'In-app biometric authentication is not supported by the operating system.';

  @override
  String get loadingMsg => 'Loading...';

  @override
  String get initMsg => 'Initialization...';

  @override
  String get initError => 'Initialization error';

  @override
  String get passwordsTab => 'Passwords';

  @override
  String get bankCardsTab => 'Bank cards';

  @override
  String get generatorTab => 'Generator';

  @override
  String get settingsTab => 'Settings';

  @override
  String get othersCategory => 'Others';

  @override
  String get removeQuestion => 'Delete?';

  @override
  String removePasswordQuestion(String url) {
    return 'Delete password for $url?';
  }

  @override
  String removeBankCardQuestion(String number) {
    return 'Delete card $number?';
  }

  @override
  String get cardNumber => 'Card number';

  @override
  String get expirationDate => 'Expiration date';

  @override
  String get ownerName => 'Owner\'s name';

  @override
  String get cardName => 'Name';

  @override
  String get cardDescription => 'Description';

  @override
  String get filters => 'Filters';

  @override
  String get showAll => 'Show all';

  @override
  String get enterSearchQuery => 'Enter search query';

  @override
  String get passwordCopied => 'Password has been copied';

  @override
  String get generatorTabTitle => 'Passwords generator';

  @override
  String get passwordLength => 'Password length:';

  @override
  String get uppercase => 'Uppercase';

  @override
  String get lowercase => 'Lowercase';

  @override
  String get numbers => 'Numbers';

  @override
  String get symbols => 'Sybmols';

  @override
  String get excludeAmbigious => 'Exclude ambigious (0,O,l,1)';

  @override
  String get generate => 'Generate';

  @override
  String get generatedPassword => 'Generated password:';

  @override
  String get passphraseGenTitle => 'Password phrase generator';

  @override
  String get passphraseCopied => 'Password phrase has been copied';

  @override
  String get wordsCount => 'Words count:';

  @override
  String get addYourWord => 'Add your word';

  @override
  String get yourWords => 'Your words:';

  @override
  String get passphraseDelimiter => 'Delimiter';

  @override
  String get generatedPassphrase => 'Generated password phrase:';

  @override
  String get appSettingsTitle => 'App settings';

  @override
  String get safety => 'Safety';

  @override
  String get biometrics => 'Biometrics';

  @override
  String get biometricsUnlock => 'Face or fingerprint unlock';

  @override
  String get autolock => 'Autolock';

  @override
  String get idleBlock => 'Block application when idle';

  @override
  String get timeBeforeBlocking => 'Time before blocking';

  @override
  String get lockSession => 'Lock session';

  @override
  String get lockSessionDescription =>
      'Lock session immediately when app is minimized';

  @override
  String get storage => 'Storage';

  @override
  String get synchronization => 'Synchronization';

  @override
  String get forceSync => 'Force synchronization of passwords';

  @override
  String get exportImport => 'Export/Import';

  @override
  String get clearData => 'Clear data';

  @override
  String get aboutApp => 'About app';

  @override
  String get version => 'Version';

  @override
  String get developer => 'Developer';

  @override
  String get license => 'License';

  @override
  String get clearAllQuestion => 'Clear all?';

  @override
  String get clearAllQuestionDescription =>
      'All saved data will be permanently deleted. Are you sure?';

  @override
  String get allDataCleared => 'All data cleared';

  @override
  String get enterPassword => 'Enter password';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get emptyFieldError => 'Empty field';

  @override
  String get addTag => 'Add tag';

  @override
  String get loginIsRequiredError => 'Login is required';

  @override
  String get fileSaved => 'The file was saved successfully';

  @override
  String get selectFileForImport => 'Select file for import';

  @override
  String get dataImported => 'Data was successfully imported';

  @override
  String get exportPasswords => 'Export passwords';

  @override
  String get importPasswords => 'Import passwords';

  @override
  String selectedFileMessage(String file) {
    return 'File is selected: $file';
  }

  @override
  String get securityStatsTitle => 'Password Security Statistics';

  @override
  String get noDataError => 'No data';

  @override
  String statsSummaryMessage(int totalCount, int weakCount) {
    return 'Passwords analyzed $totalCount\nNon-secure passwords: $weakCount';
  }

  @override
  String get tipsLength =>
      'Increase your password length (at least 8-12 characters)';

  @override
  String get tipsUppercase => 'Add uppercase letters (A-Z)';

  @override
  String get tipsLowercase => 'Add lowercase letters (a-z)';

  @override
  String get tipsNumbers => 'Use at least one digit (0-9)';

  @override
  String get tipsSpecialSymbols => 'Add special characters (e.g., !, #, \$, %)';

  @override
  String get tipsCommonPatterns =>
      'Avoid simple combinations (12345, qwerty, password)';

  @override
  String get tipsNotVeryStrong =>
      'A password is good, but the longer it is, the harder it is to crack';

  @override
  String get veryWeakLevelText =>
      'Extremely unreliable password.\nYou need to increase the length and add special characters';

  @override
  String get weakLevelText =>
      'Weak password.\nAdd special characters and letters in different registers';

  @override
  String get moderateLevelText =>
      'Average reliability.\nIt is recommended to increase the length to 16+ characters';

  @override
  String get strongLevelText =>
      'A strong password.\nContains all types of characters';

  @override
  String get veryStrongLevelText =>
      'Great password!\nMeets all safety requirements';

  @override
  String get discoverDevices => 'Discover devices';

  @override
  String get searchMsg => 'Discover...';

  @override
  String discoveredCountMessage(int count) {
    return 'Devices found: $count';
  }

  @override
  String get devicesNotFoundMsg => 'Devices not found';

  @override
  String startSyncWith(String device) {
    return 'Start synchronization with $device';
  }

  @override
  String get passwordsSynchronized => 'Passwords was synchronized';

  @override
  String get selectLeastOneCharError => 'Select at least one character type';

  @override
  String get personalizationSettings => 'Personalization';

  @override
  String get languageSettings => 'App language';

  @override
  String get themeSettings => 'App theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String savedToMessage(String path) {
    return 'File saved to $path';
  }

  @override
  String get syncConfirmDialogTitle => 'Synchronization request';

  @override
  String get syncConfirmDialogQuestion => 'Perform two-way synchronization?';

  @override
  String syncConfirmDialogTimer(int time, String prefix) {
    return 'Time left: $time $prefix';
  }

  @override
  String get syncConfirmDialogCancel => 'Only send';

  @override
  String get syncConfirmDialogAccept => 'Two-way sync';

  @override
  String get notificationsSettingsTitle => 'Notifications';

  @override
  String get notificationsSettingsEnable => 'Enable notifications';

  @override
  String get notificationTitle => 'Update passwords';

  @override
  String get notificationMessage => 'Check your passwords to update them';

  @override
  String get notificationChannelDescription => 'SafeBox notifications channel';

  @override
  String get inAppNotificationMessage => 'Passwords need to be updated';

  @override
  String get backgroundSyncSettingTitle => 'Background sync';

  @override
  String get backgroundSyncSettingSubtitle =>
      'On/Off background synchronization';

  @override
  String get syncPeriodSettingTitle => 'Period of synchronization';

  @override
  String get periodSettingLabel => 'Period';

  @override
  String get periodSettingEmptyValueError => 'Enter value';

  @override
  String periodSettingInvalidValueError(
    String type,
    int number,
    int min,
    int max,
  ) {
    return 'Period $type cannot be $number (must be from $min to $max)';
  }

  @override
  String get periodMs => 'ms.';

  @override
  String get periodSec => 'sec.';

  @override
  String get periodMin => 'min.';

  @override
  String get periodH => 'h.';

  @override
  String get periodD => 'd.';

  @override
  String get exportSuccess => 'Data exported successfully!';

  @override
  String get shareFile => 'Share file';

  @override
  String get selectDir => 'Select directory';

  @override
  String get exportData => 'Export data';

  @override
  String get importData => 'Import data';

  @override
  String get removeAfterImport => 'Remove file after import';

  @override
  String get removeTempFile => 'Remove temp file';

  @override
  String get conflictsSimilarError => 'Multiple conflicts for one record';

  @override
  String get conflictsResolutionTitle => 'Conflicts resolution';

  @override
  String get conflictsResolutionCurrent => 'Old';

  @override
  String get conflictsResolutionImported => 'New';

  @override
  String get importResultEmpty => 'Empty file';

  @override
  String get importResultNoPassword => 'Unable to find password';

  @override
  String get importResultSuccess => 'Data imported successfully!';

  @override
  String importResultError(String err) {
    return 'Error importing: $err';
  }

  @override
  String get resolutionRefuseBoth => 'Refuse both';

  @override
  String get resolutionKeepOld => 'Keep old';

  @override
  String get resolutionAcceptNew => 'Accept new';

  @override
  String syncRequestNotify(int seconds) {
    return 'Synchronization request ($seconds sec.)';
  }

  @override
  String updatePasswordError(String id) {
    return 'Update password error: item with id = \"$id\" not found in repository';
  }

  @override
  String get noItemsFound => 'No items found';

  @override
  String domainPasswordsEmptyError(String domain) {
    return 'No passwords found for $domain';
  }

  @override
  String get invalidDataError => 'Error: Invalid data';

  @override
  String get notAllowedMsg => 'Not allowed';

  @override
  String get selectFileToAllow => 'Select file to allow';

  @override
  String ivalidFileFormatError(String formats) {
    return 'Invalid file format. Allowed: $formats';
  }

  @override
  String get dragDropTooltip => 'Drag file or click to select';

  @override
  String get pickFileForImport => 'Select file to import';

  @override
  String get qrCode => 'QR code';

  @override
  String get qrSemantics => 'SafeBox QR code synchronization';

  @override
  String get scanSomeoneElseQr => 'Scan someone else\'s QR code';

  @override
  String get qrScanning => 'Scanning QR code';

  @override
  String get qrScanningNotSupported => 'Scanning QR code not supported';

  @override
  String get undoDeletionQuestion => 'Undo deletion?';

  @override
  String get selectDeleted => 'Select deleted';

  @override
  String myIP(String ip) {
    return 'My IP: $ip';
  }

  @override
  String lastIp(String ip) {
    return 'Last IP: $ip';
  }

  @override
  String get favoriteDevices => 'Favorite devices';

  @override
  String get removeFromFavQuestion => 'Remove from favorites?';

  @override
  String get updateStatuses => 'Update statuses';

  @override
  String get emptyList => 'List is empty';

  @override
  String get favDevTip =>
      'Find the device on your local network or scan its QR code to add it to your favorites for quick access.';

  @override
  String handleConnectingTitle(String device) {
    return 'Connecting to $device...';
  }

  @override
  String get discoverTargetDeviceTitle =>
      'The device address has changed. Searching the local network...';

  @override
  String get deviceNotFoundMsg => 'Device not found :с';

  @override
  String get authExAuthInProgress =>
      'Authentication is already in progress, please wait';

  @override
  String get authExUiUnavailable =>
      'Could not display the login window. Please try again';

  @override
  String get authExUserCanceled => 'Biometric login was canceled';

  @override
  String get authExTimeout => 'Authentication timed out. Please try again';

  @override
  String get authExSystemCanceled =>
      'Login interrupted by the system. Did you switch apps?';

  @override
  String get authExNoCredentialsSet =>
      'No PIN or passcode set up on this device';

  @override
  String get authExNoBiometricsEnrolled =>
      'No fingerprints or face data registered on this device';

  @override
  String get authExNoBiometricHardware =>
      'This device does not support biometric login';

  @override
  String get authExBiometricHardwareTemporarilyUnavailable =>
      'The sensor is temporarily unavailable. Please try again in a moment';

  @override
  String get authExTemporaryLockout =>
      'Too many failed attempts. Please wait a bit and try again';

  @override
  String get authExBiometricLockout =>
      'Biometrics locked due to too many failures. Unlock with your device PIN to re-enable';

  @override
  String get authExUserRequestedFallback =>
      'Switching to password entry as requested';

  @override
  String get authExDeviceError =>
      'A device error occurred. Please use your master password';

  @override
  String get authExUnknownError =>
      'Something went wrong. Please log in using your password';

  @override
  String get androidAuthMsgBiometricHint => 'Touch the sensor to log in';

  @override
  String get androidAuthMsgBiometricNotRecognized =>
      'Fingerprint not recognized. Please try again';

  @override
  String get androidAuthMsgBiometricRequiredTitle =>
      'Biometric authentication required';

  @override
  String get androidAuthMsgBiometricSuccess => 'Success';

  @override
  String get androidAuthMsgCancelButton => 'Cancel';

  @override
  String get androidAuthMsgDeviceCredentialsRequiredTitle =>
      'PIN or device password required';

  @override
  String get androidAuthMsgDeviceCredentialsSetupDescription =>
      'Please set up a screen lock in your device settings';

  @override
  String get androidAuthMsgGoToSettingsButton => 'Settings';

  @override
  String get androidAuthMsgGoToSettingsDescription =>
      'Biometrics are not set up on this device. Open settings to add them';

  @override
  String get androidAuthMsgSignInTitle => 'Complete biometrics';

  @override
  String get emptyListPasswordsTip =>
      'Create a new password, import your database, or sync with another device on the network to get started';

  @override
  String get emptyListBankCardsTip =>
      'Your wallet is currently empty — add your first bank card by clicking the create button';

  @override
  String get emptyListDevicesTip =>
      'Make sure your devices are connected to the same network, and click the discover button again to refresh the list';

  @override
  String get emptyListForExportTip => 'There is no password for export';

  @override
  String syncStartedMessage(String device) {
    return 'Synchronization with device $device has started';
  }

  @override
  String deviceEditorTitle(String device) {
    return 'Device Editor $device';
  }

  @override
  String get deviceEditorNameHint => 'Device name...';

  @override
  String get selectSyncType => 'Select sync type';

  @override
  String syncTimeLeftMessage(String sec) {
    return '$sec sec. left';
  }

  @override
  String get syncTypeCancel => 'Call off';

  @override
  String get syncTypeSend => 'Send';

  @override
  String get syncTypeTwoWay => 'Two-Way';

  @override
  String get twoFATitle => 'Two-factor authentication';

  @override
  String get twoFASubtitle => 'TOTP-codes (Time-based One-Time Password)';

  @override
  String get secureKeyboardTitle => 'Secure Keyboard';

  @override
  String get secureKeyboardSubtitle =>
      'Use secure keyboard instead of regular keyboard to enter master password';

  @override
  String get changingHistoryTitle => 'History of changes';

  @override
  String get noItemHistory => 'There is no history of changes to the item';

  @override
  String restoredToMessage(String time) {
    return 'Restored to $time';
  }

  @override
  String get syncErrorEmptyBody => 'Request body is empty!';

  @override
  String syncErrorCooldown(int time) {
    return 'Synchronization has a waiting period. Try after $time sec.';
  }

  @override
  String get noHistoryVersions => 'No change history records';

  @override
  String get filterByTime => 'Filter by change time';

  @override
  String get clearFilter => 'Clear filter';

  @override
  String get rollbackAll => 'Rollback everything';

  @override
  String get deleteCurrentHistory => 'Delete all current history';

  @override
  String get deleteAllHistory => 'Delete the entire history';

  @override
  String get deleteHistory => 'Delete history';

  @override
  String totalRecords(int count) {
    return 'Total: $count';
  }

  @override
  String get noChangeSessionsFound =>
      'No modification sessions found on the selected date';

  @override
  String versionDeviceInfo(String deviceInfo) {
    return 'Device: $deviceInfo';
  }

  @override
  String versionChangeType(String changeType) {
    String _temp0 = intl.Intl.selectLogic(changeType, {
      'manual': 'Manual',
      'sync': 'Synchronization',
      'rollback': 'Rollback',
      'other': 'Unknown',
    });
    return 'Change type: $_temp0';
  }

  @override
  String versionsOfItemTypeInfo(String type, String itemId) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'PasswordItem': 'Password: $itemId',
      'BankCardItem': 'Map: $itemId',
      'other': '$type: $itemId',
    });
    return '$_temp0';
  }

  @override
  String rollbackAllQuestion(int count, String dateTime) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elements',
      many: '${count}elements',
      one: '$count element',
    );
    return 'Are you sure? This will restore $count $_temp0 to the state before $dateTime';
  }

  @override
  String get rollbackSuccessfully => 'Changes were successfully canceled';

  @override
  String deleteVersionQuestion(String dateTime) {
    return 'You Are you sure? This will permanently remove the version from $dateTime';
  }

  @override
  String get versionDeleteSuccessfully => 'Version successfully deleted';

  @override
  String passwordsFilterMode(String mode) {
    String _temp0 = intl.Intl.selectLogic(mode, {
      'showAll': 'Display all',
      'showPinnedOnly': 'Pinned only',
      'showDuplicates': 'Display duplicates',
      'showWeakOnly': 'Only weak ones',
      'other': 'Unknown',
    });
    return '$_temp0';
  }

  @override
  String passwordsSortType(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'groupByDomain': 'Group by domain',
      'lastEdited': 'Sort by date of change',
      'byName': 'Sort by name',
      'byStrength': 'Sort by reliability',
      'other': 'Unknown',
    });
    return '$_temp0';
  }

  @override
  String get recoveryTitle => 'Emergency Recovery';

  @override
  String get loadFile => 'Upload file';

  @override
  String sharesLoadingProgress(int count, int total) {
    return 'Loaded $count of $total shares needed';
  }

  @override
  String get loadedShares => 'Loaded Shares:';

  @override
  String shareItemTitle(int index) {
    return 'Share $index';
  }

  @override
  String restoreWithShares(int count) {
    return 'Restore with $count shares';
  }

  @override
  String get loadShareFile => 'Load emergency share file';

  @override
  String get selectShareFile =>
      'Select .txt file containing data for emergency recovery';

  @override
  String get selectFiles => 'Select files';

  @override
  String totalLoadedShares(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'pcs.',
      many: 'shares',
      one: 'share',
    );
    return 'Total $count $_temp0 uploaded';
  }

  @override
  String get switchToScanner => 'Switch to scanner';

  @override
  String get selectShareFiles => 'Select file(s) for emergency recovery';

  @override
  String faildToLoadFileError(String error) {
    return 'Failed to load file $error';
  }

  @override
  String get invalidShareFormat => 'Invalid data format for emergency access';

  @override
  String get shareHasBeenLoaded => 'This share has already been uploaded';

  @override
  String get restoreFromSharesFailed =>
      'Failed to restore. Please check that the files for emergency access are correct';

  @override
  String shareLoaded(int index) {
    return 'Share $index has been uploaded!';
  }

  @override
  String get sharesTitle => 'Emergency Shares';

  @override
  String get shareQRs => 'Share all QR codes';

  @override
  String generatedQrCodes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      many: 'QR codes',
      one: 'QR code',
      other: 'unknown',
    );
    return '$count $_temp0 generated';
  }

  @override
  String neededSharesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count shares',
      one: '$count share',
    );
    return 'At least $_temp0 needed for recovery';
  }

  @override
  String emergencyShareItem(int index) {
    return 'Share $index';
  }

  @override
  String get shareSuggestions =>
      'Give to family member (home safe), Store with lawyer/notary, Bank safe deposit box, Give to close friend, Personal backup safe, Work colleague (HR), Digital vault backup, Relatives in other city, Accountant/advisor';

  @override
  String storeInSecureLocation(int index) {
    return 'Store share $index in a secure location';
  }

  @override
  String emergencyShareTitle(int index) {
    return 'SafeBox emergency share $index';
  }

  @override
  String emergencyShareDescription(int index) {
    return 'This is emergency share $index for SafeBox. Store it securely.';
  }

  @override
  String get emergencySharesTitle => 'SafeBox emergency shares';

  @override
  String emergencySharesDescription(int count, int needed) {
    return 'These are all $count emergency shares. Any $needed can restore access.';
  }

  @override
  String get qrSaved => 'QR code saved locally';

  @override
  String get useBiometricsTooltip => 'Use biometrics';

  @override
  String get recoverFromBackup => 'Restore from backup';

  @override
  String get emergencyRecovery => 'Emergency Recovery';

  @override
  String get clearAllData => 'Clear all data';

  @override
  String get restoreAccess => 'Restore access';

  @override
  String get enterRecoveryPhraseHint =>
      'Enter your 12-word recovery phrase to restore data access';

  @override
  String get recoveryPhraseHintAddition => 'Enter words separated by spaces...';

  @override
  String get invalidRecoveryPhrase => 'Invalid recovery phrase';

  @override
  String get backup => 'Backup';

  @override
  String get digitalLegacy => 'Digital Legacy';

  @override
  String get digitalLegacyDescription =>
      'Setup emergency access for trusted people';

  @override
  String get backupSavedInfo => 'Backup phrase is saved! Write it down!';

  @override
  String get writeDownDescription =>
      'Write down these 12 words in order. They can restore access if you forget your master password';

  @override
  String get backupOkButton => 'I wrote this phrase down';

  @override
  String get recoverySetttings => 'Recovery parameters';

  @override
  String get recoverySettingsQuestion =>
      'How many shares are needed for recovery?';

  @override
  String recoveryShareItem(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      many: 'shares',
      one: 'share',
      other: 'unknown',
    );
    return '$count $_temp0';
  }

  @override
  String get otpTitile => 'SafeBox 2FA';

  @override
  String get emptyOtpAccounts =>
      'List of account entries is empty. Add first code';

  @override
  String get emptyAccountError => 'Account code is empty!';

  @override
  String get copyOtpCodeSuccess => 'Code copied';

  @override
  String get deleteOtpAccountQuestion => 'Delete account?';

  @override
  String deleteOtpAccountDescription(String account) {
    return 'You lose access to $account if you don\'t have the key';
  }

  @override
  String get newOtpAccount => 'New account';

  @override
  String get otpAccountNameHint => 'Name: GitHub...';

  @override
  String get otpAccountKeyHint => 'Secret key...';

  @override
  String get generatingEmergencyShares => 'Generating emergency shares...';

  @override
  String emergencyAccessFirstInfo(int count) {
    return 'Split your master key into $count shares. ';
  }

  @override
  String emergencyAccessSecondInfo(int count) {
    return 'Any $count of them can restore access';
  }

  @override
  String get numberOfShares => 'Number of shares';

  @override
  String sharesCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      many: 'shares',
      one: 'share',
      other: 'unknown',
    );
    return '$count $_temp0';
  }

  @override
  String get sharesCountSetting =>
      'More shares = more places to store, but harder to manage';

  @override
  String get thresholdTitle => 'Minimum recovery shares (threshold value)';

  @override
  String get securityLevelHigh => 'High';

  @override
  String get securityLevelMedium => 'Medium';

  @override
  String securityLevelInfo(String level) {
    return 'Security level: $level';
  }

  @override
  String sharesCountExplanationFirst(int threshold, int total, int lost) {
    String _temp0 = intl.Intl.pluralLogic(
      lost,
      locale: localeName,
      many: 'shares',
      one: 'share',
      other: 'unknown',
    );
    return 'With $threshold-of-$total, you can lose up to $lost $_temp0 and still recover access. ';
  }

  @override
  String sharesCountExplanationSecond(int threshold) {
    String _temp0 = intl.Intl.pluralLogic(
      threshold,
      locale: localeName,
      many: 'shares',
      one: 'share',
      other: 'unknown',
    );
    return 'An attacker would need to steal at least $threshold $_temp0 to compromise data';
  }

  @override
  String get generateEmergencyQRs => 'Generate emergency QR codes';

  @override
  String emergencyQRsExplanation(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      many: 'codes',
      one: 'code',
      other: 'unknown',
    );
    return 'Keep QR codes secure! Anyone with $count $_temp0 can access all the data';
  }

  @override
  String qrSharesHints(int count) {
    return 'You have $count QR codes. Distribute them as follows:';
  }

  @override
  String qrSharesExplanationFirst(int count, int total) {
    return 'Any $count of these $total QR codes can recover the data. ';
  }

  @override
  String get qrSharesExplanationSecond =>
      'Store each QR code in different physical location!';

  @override
  String get openFolder => 'Open directory';

  @override
  String get versionComparison => 'Version comparison';

  @override
  String get beforeModifying => 'Before modifying';

  @override
  String get currentVersion => 'Current version';

  @override
  String get didNotExistsBefore => 'Item did not exist before';

  @override
  String get itemNotFound => 'Item not found';

  @override
  String whatWasValueBefore(String value) {
    return 'Was: $value';
  }

  @override
  String get deleteVersion => 'Delete version';

  @override
  String get resetPassword => 'Reset password';

  @override
  String get enterRecoveryCode =>
      'Enter a recovery phrase (12 words) and set a new master password';

  @override
  String get recoveryPhrase => 'Recovery phrase';

  @override
  String get newMasterPassword => 'New master password';

  @override
  String get confirmNewPassword => 'Confirm new password';

  @override
  String get resetBtnResettingState => 'Reset...';

  @override
  String get invalidRecovery => 'Invalid recovery phrase';

  @override
  String passwordAtLeastLength(int number) {
    return 'Password must contain at least $number characters';
  }

  @override
  String get passwordsNotMatch => 'Passwords don\'t match';

  @override
  String get successPasswordResetting =>
      'Password successfully reset! Log in with a new password';

  @override
  String get resettingPasswordError =>
      'Incorrect recovery phrase or reset failed';

  @override
  String get invalidPhraseError => 'Reset failed. Check recovery phrase';

  @override
  String get forgotPasswordBtnQuestion => 'Forgot password?';

  @override
  String get shamirSettings => 'Shamir Secret Sharing Settings';

  @override
  String get trustedPersonName => 'Trusted Person Name';

  @override
  String get trustedPersonNameHint => 'e.g., John Smith';

  @override
  String get emergencyCode => 'Emergency Code';

  @override
  String get emergencyCodeHint => '6-8 digit code';

  @override
  String get emergencyCodeHelper => 'Share this code with your trusted person';

  @override
  String get inactivityPeriod => 'Inactivity Period';

  @override
  String get days => 'days';

  @override
  String get inactivityPeriodDescription =>
      'After this many days without opening SafeBox, emergency mode activates';

  @override
  String get emergencyAccessDescription =>
      'Your trusted person can recover access using the emergency code and shares';

  @override
  String get emergencyAccess => 'Emergency Access';

  @override
  String get emergencyModeActive => 'Emergency Mode Active';

  @override
  String emergencyModeDescription(int inactivityDays) {
    return 'The owner has been inactive for $inactivityDays days';
  }

  @override
  String emergencyModeContact(String trustedPerson) {
    return 'Contact $trustedPerson for the emergency code';
  }

  @override
  String get enterTrustedPersonName => 'Enter trusted person name';

  @override
  String get emergencyModeDescriptionLong =>
      'Emergency mode activated due to prolonged inactivity.\nPlease use the emergency shares (QR codes or text files) that were distributed during setup to restore access.';

  @override
  String get restoreAccessWithShares => 'Restore Access with Shares';

  @override
  String fileNotFoundOrReadError(Object error) {
    return 'File not found or reading error: $error';
  }

  @override
  String get howManySharesNeeded =>
      'How many shares are needed to restore access?';

  @override
  String sharesValue(int value) {
    return '$value shares';
  }

  @override
  String get recoveryPhraseUsedOrInvalid =>
      'Recovery phrase has already been used or is invalid';

  @override
  String get disableEmergencyAccess => 'Disable Emergency Access';

  @override
  String get disableEmergencyAccessConfirm =>
      'This will remove all emergency access settings. Trusted persons will no longer be able to recover your data. Are you sure?';

  @override
  String get emergencyAccessDisabled => 'Emergency access disabled';

  @override
  String get twoFATab => '2FA';

  @override
  String countOfWords(int number) {
    String _temp0 = intl.Intl.pluralLogic(
      number,
      locale: localeName,
      many: 'words',
      one: 'word',
      other: 'unknown',
    );
    return '$number $_temp0';
  }

  @override
  String get enterWord => 'Enter word';

  @override
  String get totalPasswords => 'Total passwords';

  @override
  String get weakPasswordsCount => 'Weak passwords';

  @override
  String get backupCreated => 'Backup created';

  @override
  String get backupSuccessInfo =>
      'Now you can restore access to your data if necessary';

  @override
  String otpUpdateIn(int sec) {
    return 'Update in $sec sec.';
  }

  @override
  String genPasLength(int number) {
    String _temp0 = intl.Intl.pluralLogic(
      number,
      locale: localeName,
      many: 'characters',
      one: 'character',
      other: 'unknown',
    );
    return 'Length: $number $_temp0';
  }

  @override
  String get parameters => 'Parameters';

  @override
  String get sort => 'Sort';

  @override
  String get filter => 'Filter';

  @override
  String get sasVerifyInstruction =>
      'Compare this code with the one shown on the other device';

  @override
  String get syncInitiatorConfirmTitle => 'Sync with device';

  @override
  String get syncInitiatorConfirmBody =>
      'Make sure the codes match. Otherwise, cancel the sync';

  @override
  String get copied => 'Copied';

  @override
  String get allowScreenshots => 'Allow screenshots';

  @override
  String get allowScreenshotsDescription =>
      'Enable or disable screenshots in the app';

  @override
  String get autoclearClipboard => 'Autoclear clipboard';

  @override
  String get autoclearClipboardDescription =>
      'Automatically clear clipboard after copying';

  @override
  String get autoclearDelay => 'Autoclear delay';

  @override
  String get appLogs => 'App logs';

  @override
  String get openAppLogs => 'Open app logs';

  @override
  String get validityPeriod => 'Validity period';

  @override
  String get invalidMonth => 'Invalid month';

  @override
  String lastUpdate(String date) {
    return 'Last update: $date';
  }

  @override
  String get alreadyShared => 'I\'ve already shared';

  @override
  String get copyLogin => 'Copy Login';

  @override
  String get copyPassword => 'Copy Password';

  @override
  String get showHistory => 'Show History';

  @override
  String get pin => 'Pin';

  @override
  String get unpin => 'Unpin';

  @override
  String get remove => 'Remove';

  @override
  String get undoPasswordDeleted => 'Password deleted';

  @override
  String get undoCancel => 'Undo';

  @override
  String get undoDeleteNow => 'Delete now';

  @override
  String get undoApplyNow => 'Apply now';

  @override
  String get undoRetry => 'Retry';

  @override
  String undoMore(int n) {
    return '$n more';
  }

  @override
  String get undoCommitFailed => 'Failed to apply the operation';

  @override
  String get undoUndoFailed => 'Failed to undo the operation';

  @override
  String get undoGenericMessage => 'Change applied';

  @override
  String get passwordsTitle => 'Passwords';

  @override
  String get passwordsAdd => 'Add password';

  @override
  String get passwordsSearchHint => 'Search by title, login, tag…';

  @override
  String get passwordsEmptyTitle => 'No passwords yet';

  @override
  String get passwordsEmptyDescription =>
      'Tap the button below to add your first entry.';

  @override
  String get passwordsSearchEmptyTitle => 'Nothing found';

  @override
  String get passwordsSearchEmptyDescription =>
      'Try changing the query or reset the filters.';

  @override
  String get passwordsResetFilters => 'Reset filters';

  @override
  String get passwordsLoadError =>
      'Could not load passwords. Please try again.';

  @override
  String get passwordsCopyLogin => 'Copy login';

  @override
  String get passwordsCopyPassword => 'Copy password';

  @override
  String get passwordsDelete => 'Delete';

  @override
  String get passwordsFilterFavorites => 'Favorites';

  @override
  String get passwordsFilterAllTags => 'All tags';

  @override
  String get passwordsSortName => 'By name';

  @override
  String get passwordsSortUpdated => 'Recently updated';

  @override
  String get passwordsSortStrength => 'By strength';

  @override
  String get commonRetry => 'Retry';

  @override
  String get passwordsEditTitleNew => 'New password';

  @override
  String get passwordsEditTitleEdit => 'Edit password';

  @override
  String get passwordsFieldTitle => 'Title';

  @override
  String get passwordsFieldUsername => 'Username';

  @override
  String get passwordsFieldPassword => 'Password';

  @override
  String get passwordsFieldUrl => 'Website';

  @override
  String get passwordsFieldNotes => 'Notes';

  @override
  String get passwordsFieldTotpSeed => 'TOTP seed';

  @override
  String get passwordsFieldTag => 'Tag';

  @override
  String get passwordsFieldFavorite => 'Favorite';

  @override
  String get passwordsSave => 'Save';

  @override
  String get passwordsDeleteConfirmTitle => 'Delete password?';

  @override
  String get passwordsDeleteConfirmMessage =>
      'The entry will be moved to undo. You can restore it within a few seconds.';

  @override
  String get passwordsCopied => 'Copied to clipboard';

  @override
  String get passwordsUnsavedTitle => 'Unsaved changes';

  @override
  String get passwordsUnsavedMessage =>
      'There are unsaved changes. What do you want to do?';

  @override
  String get passwordsUnsavedSave => 'Save';

  @override
  String get passwordsUnsavedDiscard => 'Discard';

  @override
  String get passwordsUnsavedCancel => 'Cancel';

  @override
  String get passwordNotFound => 'Password not found';

  @override
  String get passwordLoadFailed => 'Failed to load password';

  @override
  String get passwordSaveFailed => 'Failed to save password';

  @override
  String get validationRequired => 'Required field';

  @override
  String get validationUrlSoft => 'URL looks invalid';

  @override
  String get generatorTitle => 'Password generator';

  @override
  String get generatorLength => 'Length';

  @override
  String get generatorLowercase => 'Lowercase (a-z)';

  @override
  String get generatorUppercase => 'Uppercase (A-Z)';

  @override
  String get generatorDigits => 'Digits (0-9)';

  @override
  String get generatorSymbols => 'Symbols (!@#...)';

  @override
  String get generatorExcludeSimilar => 'Exclude similar (0O1lI)';

  @override
  String get generatorExcludeAmbiguous => 'Exclude ambiguous';

  @override
  String get generatorRegenerate => 'Regenerate';

  @override
  String get generatorCopy => 'Copy';

  @override
  String get generatorUse => 'Use';

  @override
  String get masterPassword => 'Master-password';

  @override
  String get confirmPassword => 'Confirm password';

  @override
  String get create => 'Create';

  @override
  String get createMasterPassword => 'Creating a master-password';

  @override
  String get loginError => 'Incorrect master-password';

  @override
  String get createMasterError => 'Error during master-password creation';

  @override
  String get fieldRequired => 'Required field';

  @override
  String get passwordTooShort => 'Minimum of 8 characters';

  @override
  String get passwordsDoNotMatch => 'The passwords do not match.';

  @override
  String get settingsPlaceholder => 'Настройки — будут в сессии 4b';

  @override
  String get syncPlaceholder => 'Синхронизация — позже';

  @override
  String get lockVault => 'Lock';

  @override
  String get import_title => 'Import from CSV';

  @override
  String get import_drag_drop => 'Drag & drop a CSV file here';

  @override
  String get import_pick_file => 'Choose file';

  @override
  String get import_parsing => 'Importing…';

  @override
  String import_success(int count) {
    return 'Imported: $count';
  }

  @override
  String import_skipped(int count) {
    return 'Skipped: $count';
  }

  @override
  String import_errors_count(int count) {
    return 'Errors: $count';
  }

  @override
  String get import_failed => 'Import failed';

  @override
  String get import_empty => 'File is empty or has no data rows';

  @override
  String get import_retry => 'Try again';

  @override
  String get passwordsDeleteAllConfirmTitle => 'Delete all passwords?';

  @override
  String passwordsDeleteAllConfirmMessage(int count) {
    return 'Records to be deleted: $count. You can cancel within 5 seconds.';
  }

  @override
  String get historyTitle => 'History';

  @override
  String get historyLoadError => 'Failed to load history';

  @override
  String get historyEmptyTitle => 'The story is empty';

  @override
  String get historyEmptyDescription =>
      'Your recent activity with your storage will be shown here';

  @override
  String get historyTypePassword => 'Password';

  @override
  String get historyTypeCard => 'Card';

  @override
  String get historyTypeOtp => 'OTP-code';

  @override
  String get historyTypeNote => 'Note';

  @override
  String get historyTypeIdentity => 'Identity data';

  @override
  String historyBatchDeleted(int count) {
    return 'Deleted records: $count';
  }

  @override
  String historyBatchRestored(int count) {
    return 'Restored records: $count';
  }

  @override
  String historySingleDeleted(String type) {
    return 'Deleting: $type';
  }

  @override
  String historySingleCreated(String type) {
    return 'Creating: $type';
  }

  @override
  String historySingleRestored(String type) {
    return 'Restoring: $type';
  }

  @override
  String historySelectedCount(int count) {
    return 'Selected: $count';
  }

  @override
  String get historySelectAll => 'Select all';

  @override
  String get historyRestore => 'Restore';

  @override
  String get historyDelete => 'Delete';

  @override
  String get historySelect => 'Select';

  @override
  String historySingleUpdated(String type) {
    return 'Changing: $type';
  }

  @override
  String get commonClose => 'Close';

  @override
  String get syncTab => 'Sync';

  @override
  String get cardsTab => 'Cards';

  @override
  String get cardsSearchHint => 'Search cards';

  @override
  String get cardsEmptyTitle => 'No cards';

  @override
  String get cardsEmptyDescription => 'Add your first bank card';

  @override
  String get cardsSearchEmptyTitle => 'Nothing found';

  @override
  String get cardsSearchEmptyDescription =>
      'Try changing your search or filters';

  @override
  String get cardsResetFilters => 'Reset filters';

  @override
  String get cardsAdd => 'Add card';

  @override
  String get cardsDelete => 'Delete';

  @override
  String get cardsDeleteAllConfirmTitle => 'Delete all cards?';

  @override
  String cardsDeleteAllConfirmMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Delete $count cards?',
      one: 'Delete $count card?',
      zero: 'Delete all cards?',
    );
    return '$_temp0';
  }

  @override
  String get cardsLoadError => 'Failed to load cards';

  @override
  String get cardsFilterFavorites => 'Favorites';

  @override
  String get cardsFilterAllTags => 'All tags';

  @override
  String get cardsSortName => 'Name';

  @override
  String get cardsSortUpdated => 'Updated';

  @override
  String get cardsCopyNumber => 'Copy card number';

  @override
  String get cardsNumberCopied => 'Card number copied';

  @override
  String get cardsEditTitleNew => 'New card';

  @override
  String get cardsEditTitleEdit => 'Edit card';

  @override
  String get cardsSave => 'Save';

  @override
  String get cardsFieldNumber => 'Card number';

  @override
  String get cardsFieldExpiry => 'Expiry date (MM/YY)';

  @override
  String get cardsFieldCvv => 'CVV';

  @override
  String get cardsFieldHolder => 'Cardholder name';

  @override
  String get cardsFieldBank => 'Bank';

  @override
  String get cardsFieldNotes => 'Notes';

  @override
  String get cardsFieldTag => 'Tag';

  @override
  String get cardsFieldFavorite => 'Favorite';

  @override
  String get cardsValidationLuhn => 'Invalid card number';

  @override
  String get cardsValidationExpiry => 'Use MM/YY format';

  @override
  String get cardsValidationCvv => 'CVV must be 3 or 4 digits';

  @override
  String get cardNotFound => 'Card not found';

  @override
  String get cardLoadFailed => 'Failed to load card';

  @override
  String get cardSaveFailed => 'Failed to save card';

  @override
  String get cardsUnsavedTitle => 'Unsaved changes';

  @override
  String get cardsUnsavedMessage => 'Save changes before leaving?';

  @override
  String get cardsUnsavedSave => 'Save';

  @override
  String get cardsUnsavedDiscard => 'Discard';

  @override
  String get cardsUnsavedCancel => 'Cancel';

  @override
  String get undoCardDeleted => 'Card deleted';

  @override
  String get notesTab => 'Notes';

  @override
  String get notesSearchHint => 'Search notes';

  @override
  String get notesEmptyTitle => 'No notes';

  @override
  String get notesEmptyDescription => 'Add your first note';

  @override
  String get notesSearchEmptyTitle => 'Nothing found';

  @override
  String get notesSearchEmptyDescription =>
      'Try changing your search or filters';

  @override
  String get notesResetFilters => 'Reset filters';

  @override
  String get notesAdd => 'Add note';

  @override
  String get notesDelete => 'Delete';

  @override
  String get notesDeleteAllConfirmTitle => 'Delete all notes?';

  @override
  String notesDeleteAllConfirmMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Delete $count notes?',
      one: 'Delete $count note?',
      zero: 'Delete all notes?',
    );
    return '$_temp0';
  }

  @override
  String get notesLoadError => 'Failed to load notes';

  @override
  String get notesFilterFavorites => 'Favorites';

  @override
  String get notesFilterAllTags => 'All tags';

  @override
  String get notesSortName => 'Name';

  @override
  String get notesSortUpdated => 'Updated';

  @override
  String get notesEditTitleNew => 'New note';

  @override
  String get notesEditTitleEdit => 'Edit note';

  @override
  String get notesSave => 'Save';

  @override
  String get notesFieldTitle => 'Title';

  @override
  String get notesFieldContent => 'Note text';

  @override
  String get notesFieldTag => 'Tag';

  @override
  String get notesFieldFavorite => 'Favorite';

  @override
  String get noteNotFound => 'Note not found';

  @override
  String get noteLoadFailed => 'Failed to load note';

  @override
  String get noteSaveFailed => 'Failed to save note';

  @override
  String get notesUnsavedTitle => 'Unsaved changes';

  @override
  String get notesUnsavedMessage => 'Save changes before leaving?';

  @override
  String get notesUnsavedSave => 'Save';

  @override
  String get notesUnsavedDiscard => 'Discard';

  @override
  String get notesUnsavedCancel => 'Cancel';

  @override
  String get undoNoteDeleted => 'Note deleted';

  @override
  String get identitiesTab => 'Profiles';

  @override
  String get menu => 'Menu';

  @override
  String get lock => 'Lock';

  @override
  String get identitiesSearchHint => 'Search for profiles';

  @override
  String get identitiesEmptyTitle => 'No profiles';

  @override
  String get identitiesEmptyDescription => 'Add your first profile';

  @override
  String get identitiesSearchEmptyTitle => 'Nothing found';

  @override
  String get identitiesSearchEmptyDescription =>
      'Try changing the search or filters';

  @override
  String get identitiesResetFilters => 'Reset filters';

  @override
  String get identitiesAdd => 'Add profile';

  @override
  String get identitiesDelete => 'Delete';

  @override
  String get identitiesDeleteAllConfirmTitle => 'Delete all profiles?';

  @override
  String identitiesDeleteAllConfirmMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Delete $count of the profile?',
      many: 'Delete $count profiles?',
      few: 'Delete $count profile?',
      one: 'Delete $count profile?',
      zero: 'Delete all profiles?',
    );
    return '$_temp0';
  }

  @override
  String get identitiesLoadError => 'Failed to load profiles';

  @override
  String get identitiesFilterFavorites => 'Favorites';

  @override
  String get identitiesFilterAllTags => 'All tags';

  @override
  String get identitiesSortName => 'Name';

  @override
  String get identitiesSortUpdated => 'Updated';

  @override
  String get identitiesEditTitleNew => 'New profile';

  @override
  String get identitiesEditTitleEdit => 'Editing profile';

  @override
  String get identitiesSave => 'Save';

  @override
  String get identitiesSectionPersonal => 'Personal data';

  @override
  String get identitiesSectionContacts => 'Contacts';

  @override
  String get identitiesSectionDocuments => 'Documents';

  @override
  String get deleteDocument => 'Delete document';

  @override
  String get identitiesSectionAddress => 'Address';

  @override
  String get identitiesSectionNotes => 'Notes';

  @override
  String get identitiesFieldFirstName => 'First name';

  @override
  String get identitiesFieldLastName => 'Last name';

  @override
  String get identitiesFieldMiddleName => 'Middle name';

  @override
  String get identitiesFieldEmail => 'Email';

  @override
  String get identitiesFieldPhone => 'Phone';

  @override
  String get identitiesFieldStreet => 'Street';

  @override
  String get identitiesFieldCity => 'City';

  @override
  String get identitiesFieldRegion => 'Region';

  @override
  String get identitiesFieldPostalCode => 'Postal';

  @override
  String get identitiesFieldCountry => 'Country';

  @override
  String get identitiesFieldNotes => 'Notes';

  @override
  String get identitiesFieldTag => 'Tag';

  @override
  String get identitiesFieldFavorite => 'Favorites';

  @override
  String get identitiesAddDocument => 'Add document';

  @override
  String get identitiesFieldDocNumber => 'Document number';

  @override
  String get identitiesFieldDocIssuedBy => 'Issued by';

  @override
  String get docTypePassport => 'Passport';

  @override
  String get docTypeNationalId => 'Identity document';

  @override
  String get docTypeDriverLicense => 'Driver\'s license';

  @override
  String get docTypeTaxId => 'Tax identification number';

  @override
  String get docTypeInsurance => 'Insurance policy';

  @override
  String get docTypeOther => 'Other';

  @override
  String get identityNotFound => 'Profile not found';

  @override
  String get identityLoadFailed => 'Failed to load profile';

  @override
  String get identitySaveFailed => 'Failed to save the profile';

  @override
  String get identitiesUnsavedTitle => 'Unsaved changes';

  @override
  String get identitiesUnsavedMessage => 'Save changes before exiting?';

  @override
  String get identitiesUnsavedSave => 'Save';

  @override
  String get identitiesUnsavedDiscard => 'Discard';

  @override
  String get identitiesUnsavedCancel => 'Cancel';

  @override
  String get undoIdentityDeleted => 'Profile deleted';

  @override
  String get otpTab => 'OTP';

  @override
  String get otpSearchHint => 'Search by service or account';

  @override
  String get otpFilterFavorites => 'Favorites';

  @override
  String get otpFilterAllTags => 'All tags';

  @override
  String get otpSortIssuer => 'By service';

  @override
  String get otpSortAccount => 'By account';

  @override
  String get otpSortUpdated => 'By update';

  @override
  String get otpAdd => 'Add account';

  @override
  String get otpDelete => 'Delete';

  @override
  String get otpSave => 'Save';

  @override
  String get otpLoadError => 'Failed to load OTP accounts';

  @override
  String get otpEmptyTitle => 'No OTP accounts';

  @override
  String get otpEmptyDescription => 'Add a two‑factor authentication account';

  @override
  String get otpSearchEmptyTitle => 'Nothing found';

  @override
  String get otpSearchEmptyDescription =>
      'Change the query or reset the filters';

  @override
  String get otpResetFilters => 'Reset filters';

  @override
  String get otpDeleteAllConfirmTitle => 'Delete accounts?';

  @override
  String otpDeleteAllConfirmMessage(int count) {
    return 'The following accounts will be deleted: $count';
  }

  @override
  String get otpEditTitleNew => 'New OTP account';

  @override
  String get otpEditTitleEdit => 'Edit OTP account';

  @override
  String get otpFieldIssuer => 'Service';

  @override
  String get otpFieldAccount => 'Login or email';

  @override
  String get otpFieldSecret => 'Secret key (Base32)';

  @override
  String get otpFieldAlgorithm => 'Algorithm';

  @override
  String get otpFieldDigits => 'Code length';

  @override
  String get otpFieldPeriod => 'Period';

  @override
  String get otpFieldTag => 'Tag';

  @override
  String get otpFieldFavorite => 'Add to favorites';

  @override
  String get otpSecondsSuffix => 's';

  @override
  String get otpAlgorithmSha1 => 'SHA1';

  @override
  String get otpAlgorithmSha256 => 'SHA256';

  @override
  String get otpAlgorithmSha512 => 'SHA512';

  @override
  String get otpSecretInvalid =>
      'The secret must be Base32 (A–Z, 2–7), without spaces';

  @override
  String get otpCopied => 'Code copied';

  @override
  String get otpCopyCode => 'Copy code';

  @override
  String get otpCopyAccount => 'Copy login';

  @override
  String get otpCodeUnavailable => 'Invalid secret';

  @override
  String otpSecondsLeft(int count) {
    return 'Seconds left: $count';
  }

  @override
  String get otpScanQr => 'Scan QR';

  @override
  String get otpScanQrSoon => 'Under development';

  @override
  String get otpNotFound => 'Account not found';

  @override
  String get otpLoadFailed => 'Failed to open account';

  @override
  String get otpSaveFailed => 'Failed to save the account';

  @override
  String get otpDeleteFailed => 'Failed to delete the account';

  @override
  String get otpUnsavedTitle => 'Unsaved changes';

  @override
  String get otpUnsavedMessage => 'Save changes before exiting?';

  @override
  String get otpUnsavedSave => 'Save';

  @override
  String get otpUnsavedDiscard => 'Do not save';

  @override
  String get otpUnsavedCancel => 'Cancel';

  @override
  String get undoOtpDeleted => 'Account deleted';

  @override
  String get passwordsRefreshFailed => 'Failed to refresh the list';

  @override
  String get otpRefreshFailed => 'Failed to refresh the list';

  @override
  String get cardsRefreshFailed => 'Failed to refresh the list';

  @override
  String get notesRefreshFailed => 'Failed to refresh the list';

  @override
  String get identitiesRefreshFailed => 'Failed to refresh the list';

  @override
  String get passwordDeleteFailed => 'Failed to delete the entry';

  @override
  String get cardDeleteFailed => 'Failed to delete the card';

  @override
  String get noteDeleteFailed => 'Failed to delete the note';

  @override
  String get identityDeleteFailed => 'Failed to delete the identity';

  @override
  String get identitiesCopyEmail => 'Copy email';

  @override
  String get identitiesCopyPhone => 'Copy phone';

  @override
  String get historyRefreshFailed => 'Failed to refresh the history';

  @override
  String get historyRollbackFailed => 'Failed to restore the records';

  @override
  String get historyRollbackPartial =>
      'Part of the records could not be restored';

  @override
  String get historyDeleteFailed => 'Failed to delete the history records';

  @override
  String get fieldShow => 'Show';

  @override
  String get fieldHide => 'Hide';

  @override
  String get fieldCopy => 'Copy';

  @override
  String get fieldClear => 'Clear';

  @override
  String get fieldGenerate => 'Generate';

  @override
  String get settingsSecuritySection => 'Security';

  @override
  String get settingsDataSection => 'Data';

  @override
  String get settingsAboutSection => 'About';

  @override
  String get settingsAutoLock => 'Auto-lock';

  @override
  String get autoLockNever => 'Never';

  @override
  String get autoLock1Min => '1 minute';

  @override
  String get autoLock5Min => '5 minutes';

  @override
  String get autoLock15Min => '15 minutes';

  @override
  String get autoLock1Hour => '1 hour';

  @override
  String get settingsLockOnBackground => 'Lock on background';

  @override
  String get settingsLockOnBackgroundHint =>
      'Lock immediately when the app goes to background';

  @override
  String get settingsChangeMasterPassword => 'Change master password';

  @override
  String get settingsChangeMasterPasswordHint =>
      'All data will be re-encrypted with a new key';

  @override
  String get settingsExportPasswords => 'Export passwords';

  @override
  String get settingsExportPasswordsHint => 'Unencrypted CSV file';

  @override
  String settingsVersion(String version) {
    return 'Version $version';
  }

  @override
  String get settingsLoadError => 'Failed to load settings';

  @override
  String get settingsSaveFailed => 'Failed to save the setting';

  @override
  String get changeMasterPasswordTitle => 'Change master password';

  @override
  String get changeMasterPasswordAction => 'Change';

  @override
  String get currentPassword => 'Current password';

  @override
  String get newPassword => 'New password';

  @override
  String get repeatNewPassword => 'Repeat new password';

  @override
  String get passwordSameAsCurrent => 'New password matches the current one';

  @override
  String get changeMasterPasswordWrongCurrent => 'Wrong current password';

  @override
  String get changeMasterPasswordFailed =>
      'Password change failed. Data is unchanged';

  @override
  String get changeMasterPasswordCritical =>
      'Password change was interrupted while writing. Keep the app open and retry';

  @override
  String get reencryptingVault => 'Re-encrypting vault…';

  @override
  String get masterPasswordChanged => 'Password changed';

  @override
  String get exportCsvTitle => 'Export passwords to CSV';

  @override
  String get exportCsvWarning =>
      'The file will be saved unencrypted: passwords and notes will be readable in plain text';

  @override
  String get exportTagSeparator => 'Tag separator';

  @override
  String get exportSeparatorComma => 'Comma (,)';

  @override
  String get exportSeparatorSemicolon => 'Semicolon (;)';

  @override
  String get exportSeparatorPipe => 'Pipe (|)';

  @override
  String get exportSeparatorTab => 'Tab';

  @override
  String get exportSeparatorCustom => 'Custom';

  @override
  String get exportSeparatorCustomLabel => 'Custom separator';

  @override
  String get exportUtf8Bom => 'UTF-8 BOM';

  @override
  String get exportUtf8BomHint => 'For correct opening in Excel';

  @override
  String get exportConfirm => 'Export';

  @override
  String exportDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Exported $count records',
      one: 'Exported $count record',
      zero: 'Exported 0 records',
    );
    return '$_temp0';
  }

  @override
  String get exportEmpty => 'Nothing to export';

  @override
  String get exportFailed => 'Export failed';

  @override
  String get recovery_invalid_mnemonic => 'Invalid recovery phrase.';

  @override
  String get recovery_invalid_shamir_params =>
      'Invalid recovery share parameters.';

  @override
  String get recovery_split_failed => 'Failed to create recovery shares.';

  @override
  String get recovery_insufficient_shares =>
      'Not enough recovery shares provided.';

  @override
  String get recovery_corrupt_shares =>
      'Recovery shares are corrupted or incompatible.';

  @override
  String get recovery_invalid_key => 'Recovery key does not match the vault.';

  @override
  String get emergency_access_config_io =>
      'Cannot read or write emergency access settings.';

  @override
  String get emergency_access_config_corrupt =>
      'Emergency access settings are corrupted.';

  @override
  String get emergency_access_invalid_config =>
      'Emergency access settings contain invalid values.';

  @override
  String get backupTitle => 'Backup Recovery Phrase';

  @override
  String get backupWarningWriteDown =>
      'Write down these 12 words in order. Store them in a safe place. They are the only way to recover your vault if you forget your master password.';

  @override
  String get backupConfirmSaved => 'I have safely stored the recovery phrase';

  @override
  String get backupSaveFailed => 'Failed to save backup status';

  @override
  String get backupLoadError => 'Failed to generate recovery phrase';

  @override
  String get resetPasswordTitle => 'Reset Master Password';

  @override
  String get resetPasswordAction => 'Reset Password';

  @override
  String get resetPasswordSuccess =>
      'Master password has been reset. Please sign in with the new password.';

  @override
  String get resetPasswordFailed => 'Failed to reset master password';

  @override
  String get resetPasswordCritical =>
      'Critical error during password reset. Contact support.';

  @override
  String get recoveryPhraseHint =>
      'Enter your 12 or 24 words separated by spaces';

  @override
  String get recoveryInvalidMnemonic =>
      'Recovery phrase must contain 12 or 24 words';

  @override
  String get recoveryInvalidKey => 'Recovery phrase does not match this vault';

  @override
  String get recoveryNotEnoughShares => 'Not enough shares collected';

  @override
  String get emergencyAccessSetup => 'Emergency Access';

  @override
  String get emergencyInactivityPeriod => 'Inactivity period (days)';

  @override
  String emergencyDaysLabel(int days) {
    return '$days days';
  }

  @override
  String get emergencyNumberOfShares => 'Number of shares';

  @override
  String get emergencyThreshold => 'Threshold (shares required to recover)';

  @override
  String emergencySharesExplanation(int threshold, int total) {
    return 'Collect $threshold of $total shares to recover access.';
  }

  @override
  String get emergencyGenerateAction => 'Configure and Generate';

  @override
  String get emergencyGenerateFailed => 'Failed to generate emergency shares';

  @override
  String sharesWarning(int threshold, int total) {
    return 'Collect $threshold of $total shares to recover.';
  }

  @override
  String get sharesShareAll => 'Share All';

  @override
  String sharesShareAllText(int count, int threshold) {
    return 'SafeBox emergency shares ($count total, $threshold required). Store each in a separate secure location.';
  }

  @override
  String get emergencyRecoveryTitle => 'Emergency Recovery';

  @override
  String get emergencyConfigLoadFailed =>
      'Failed to load emergency configuration';

  @override
  String get emergencyNotConfigured => 'Emergency access is not configured';

  @override
  String emergencyShareIndex(int index) {
    return 'Share #$index';
  }

  @override
  String get emergencyShareHint => 'Paste or scan share';

  @override
  String get emergencyAddShare => 'Add Share';

  @override
  String get emergencyRestoreAction => 'Restore Access';

  @override
  String get qrScannerNotImplemented => 'QR scanner not implemented yet';

  @override
  String get scanQrCode => 'Scan QR Code';

  @override
  String get settingsRecoverySection => 'Recovery';

  @override
  String get settingsBackup => 'Backup Recovery Phrase';

  @override
  String get settingsBackupHint => 'Generate and save a 12-word backup phrase';

  @override
  String get settingsEmergencyAccess => 'Digital Emergency Access';

  @override
  String get settingsEmergencyAccessHint =>
      'Configure Shamir shares for trusted contacts';

  @override
  String get settingsResetPassword => 'Reset Master Password';

  @override
  String get settingsResetPasswordHint =>
      'Restore access using recovery phrase';

  @override
  String get createMasterTitle => 'Create a vault';

  @override
  String get createMasterDescription =>
      'Come up with a master password. It will encrypt your vault.';

  @override
  String get createMasterAction => 'Create the vault';

  @override
  String get createMasterFailed => 'Failed to create the vault';

  @override
  String get changingMasterPassword => 'Updating key protection…';

  @override
  String get splashInitializing => 'Initializing…';

  @override
  String get splashSecuring => 'Securing vault…';

  @override
  String get splashAlmostReady => 'Almost ready…';

  @override
  String get skipBackupForNow => 'Skip (remind me later)';

  @override
  String get settingsBackupDoneHint => 'Recovery phrase saved';

  @override
  String get settingsBackupPendingHint => 'Recovery phrase not confirmed';

  @override
  String get recoveryNewMnemonicWarning =>
      'Access restored. Write down the NEW recovery phrase — the old one no longer works.';

  @override
  String get recoveryNewMnemonicConfirm =>
      'I saved the new phrase. Old phrase and shares are destroyed.';

  @override
  String get selectShareFileHint => 'Select .txt files with access shares';

  @override
  String get failedToLoadFile => 'Failed to read file';

  @override
  String get shareQrs => 'Share QR codes';

  @override
  String qrGenerated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count shares generated',
      one: '$count share generated',
    );
    return '$_temp0';
  }

  @override
  String get shareFailed => 'Failed to share';

  @override
  String get manualShare => 'Manual share';

  @override
  String get manualShareHint => 'Format: index:value';

  @override
  String get addShare => 'Add share';

  @override
  String get duplicateShareIndex => 'Share with this index is already added';

  @override
  String get shareText => 'Share text';

  @override
  String get sharePng => 'Share PNG';

  @override
  String get savePng => 'Save PNG';

  @override
  String get saveTxt => 'Save as txt';

  @override
  String get saveFailed => 'Failed to save file';

  @override
  String get emergencyStatusNotConfigured => 'Not configured';

  @override
  String get emergencyStatusDisabled =>
      'Disabled (re-setup required after recovery)';

  @override
  String emergencyStatusActive(int days, int threshold, int total) {
    return 'Active: $days days inactivity, $threshold of $total shares';
  }

  @override
  String get emergencyStatusError => 'Failed to read configuration';

  @override
  String get emergencyRecoveryHelp =>
      'Enter a new master password and collect the required shares (scan QR, load .txt, or type manually). After recovery you\'ll be asked to save a NEW recovery phrase — the old one stops working.';

  @override
  String get resetPasswordHelp =>
      'Enter your recovery phrase (12 or 24 words) and a new master password. Access will be restored and the old phrase replaced with a new one.';

  @override
  String get settingsAppearanceSection => 'Appearance';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get languageSystem => 'System';

  @override
  String get languageRussian => 'Русский';

  @override
  String get languageEnglish => 'English';

  @override
  String get settingsBiometrics => 'Biometric unlock';

  @override
  String get settingsBiometricsHint =>
      'Face ID or fingerprint instead of the master password';

  @override
  String get biometricsUnavailable => 'Not available on this device';

  @override
  String get biometricsConfirmTitle => 'Confirm master password';

  @override
  String get biometricsConfirmMessage =>
      'The master password will be kept in the device secure storage and protected by biometrics.';

  @override
  String get biometricsPromptEnable =>
      'Authenticate to enable biometric unlock';

  @override
  String get biometricSignInHint => 'Confirm your identity to access SafeBox';

  @override
  String get biometricCancelButton => 'Cancel';

  @override
  String get biometricSignInTitle => 'Sign in to SafeBox';

  @override
  String get biometricsEnabledMsg => 'Biometric unlock enabled';

  @override
  String get biometricsDisabledMsg => 'Biometric unlock disabled';

  @override
  String get biometricsWrongPassword => 'Wrong master password';

  @override
  String get biometricsCancelled => 'Authentication cancelled';

  @override
  String get biometricsFailed => 'Authentication failed';

  @override
  String get biometricsLocked => 'Too many attempts. Try again later';

  @override
  String get biometricsNotEnabled => 'Biometric unlock is not set up';

  @override
  String get biometricsStale =>
      'Stored password no longer matches. Biometrics disabled — sign in with the master password';

  @override
  String get biometricsStorageFailed => 'Secure storage error';

  @override
  String get masterPasswordChangedBiometricsOff =>
      'Master password changed. Enable biometrics again';

  @override
  String get loginWithBiometrics => 'Unlock with Face ID / fingerprint';

  @override
  String get settingsSecureKeyboard => 'Secure keyboard';

  @override
  String get settingsImportPasswords => 'Import CSV';

  @override
  String get settingsImportPasswordsHint => 'Add entries from a CSV file';

  @override
  String get settingsClearData => 'Clear all data';

  @override
  String get featureComingSoon => 'Coming soon';

  @override
  String get commonConfirm => 'Confirm';

  @override
  String get settingsDeveloper => 'Developer';

  @override
  String get settingsDeveloperValue => 'AES';

  @override
  String get settingsLicense => 'License';

  @override
  String get settingsLicenseValue => 'MIT 2026';

  @override
  String get emergencyDisableAction => 'Disable emergency access';

  @override
  String get emergencyDisableConfirmTitle => 'Disable emergency access?';

  @override
  String get emergencyDisableConfirmMessage =>
      'Emergency unlock will be turned off even if the inactivity period has already passed. Shares you already handed out stay with their holders — to make them useless, reset the master password with a new recovery phrase.';

  @override
  String get emergencyDisabledMsg => 'Emergency access disabled';

  @override
  String get emergencyDisableFailed => 'Failed to disable emergency access';

  @override
  String get import_done => 'Done';

  @override
  String get import_more => 'Import another file';

  @override
  String get import_pick_hint =>
      'Pick a CSV file. Columns are detected automatically: title, login, password, url, notes, tags.';

  @override
  String get settingsClipboardClear => 'Clear clipboard';

  @override
  String get clipboardClearNever => 'Never';

  @override
  String get clipboardClear10Sec => 'After 10 seconds';

  @override
  String get clipboardClear30Sec => 'After 30 seconds';

  @override
  String get clipboardClear1Min => 'After 1 minute';

  @override
  String get clipboardClear2Min => 'After 2 minutes';

  @override
  String get otpScanTitle => 'Scan QR code';

  @override
  String get otpScanHint => 'Point the camera at the account QR code';

  @override
  String get otpScanTorch => 'Flashlight';

  @override
  String get otpScanTorchUnavailable => 'Flashlight is not available';

  @override
  String get otpScanSwitchCamera => 'Switch camera';

  @override
  String get otpScanPermissionDenied =>
      'Camera access denied. Allow it in system settings and try again.';

  @override
  String get otpScanCameraError => 'Could not start the camera';

  @override
  String get otpScanUnsupported => 'Scanning is not supported on this device';

  @override
  String get otpScanDesktopUnavailable =>
      'Scanning is available only on mobile';

  @override
  String get otpQrConfirmTitle => 'Add this account?';

  @override
  String get otpQrNoSecret => 'The QR code has no secret';

  @override
  String get otpQrInvalidSecret => 'The secret in the QR code is invalid';

  @override
  String get otpQrAdded => 'Account added';

  @override
  String get settingsAccentColor => 'Accent color';

  @override
  String get accentPurple => 'Purple';

  @override
  String get accentIndigo => 'Indigo';

  @override
  String get accentBlue => 'Blue';

  @override
  String get accentTeal => 'Teal';

  @override
  String get accentGreen => 'Green';

  @override
  String get accentOrange => 'Orange';

  @override
  String get accentRed => 'Red';

  @override
  String get accentPink => 'Pink';

  @override
  String get syncErrorNetwork =>
      'Device is unreachable. Check that both devices are on the same network.';

  @override
  String get syncErrorTimeout =>
      'The device did not respond in time. Try again.';

  @override
  String get syncErrorProtocol =>
      'The device sent an invalid response. Update SafeBox on both devices.';

  @override
  String get syncErrorCrypto =>
      'Could not establish a secure channel. Pair the devices again.';

  @override
  String get syncErrorStorage => 'Could not save the paired device list.';

  @override
  String get syncErrorNotRunning =>
      'Sync is unavailable while the vault is locked.';

  @override
  String get syncErrorNotTrusted =>
      'This device is not paired yet. Compare the security codes first.';

  @override
  String get syncErrorPairingExpired =>
      'Pairing timed out. Start pairing again.';

  @override
  String get syncErrorPairingRejected =>
      'Pairing was declined on the other device.';

  @override
  String get syncErrorPairingBusy =>
      'Too many pending pairing requests. Wait a minute and try again.';

  @override
  String get syncErrorSasMismatch =>
      'Security codes do not match. Pairing was cancelled to prevent an attack.';

  @override
  String get syncErrorNoSession =>
      'The secure session was closed on the other device. Reconnecting.';

  @override
  String get syncErrorUnknown => 'Sync failed. Try again.';

  @override
  String get syncResultStubOk =>
      'Secure connection established. Data exchange comes in the next update.';

  @override
  String get syncResultCancelled => 'Sync cancelled.';

  @override
  String get syncResultNoPairedDevices =>
      'No paired devices found on this network.';

  @override
  String get syncResultOk => 'Sync completed.';

  @override
  String get syncResultConflicts =>
      'Sync completed. Some items were edited on both devices — the newer version won, the other one is saved in History.';

  @override
  String get syncErrorBusy =>
      'Another sync is already running. Wait for it to finish.';

  @override
  String get syncErrorTooLarge =>
      'The data batch is too large. Try syncing again.';

  @override
  String get syncErrorInterrupted =>
      'Connection lost during sync. Your changes are saved — sync again later.';

  @override
  String get historyActionConflict => 'Sync conflict';

  @override
  String syncConflictWinner(String device) {
    return 'Kept the version from $device';
  }

  @override
  String get historyActionUpdated => 'Updated';

  @override
  String get historyActionDeleted => 'Deleted';

  @override
  String get syncPeersEmpty =>
      'No devices found. Both devices must be unlocked and on the same network.';

  @override
  String get syncPair => 'Pair';

  @override
  String get syncSync => 'Sync';

  @override
  String get syncSendOnly => 'Send only';

  @override
  String get syncForget => 'Forget device';

  @override
  String get syncPaired => 'paired';

  @override
  String get syncNotPaired => 'not paired';

  @override
  String get syncPairingTitle => 'Pairing';

  @override
  String get syncPairingIncoming => 'Incoming pairing request';

  @override
  String get syncPairingOutgoing => 'Waiting for the other device';

  @override
  String get syncPairingCode => 'Security code';

  @override
  String get syncPairingCompare =>
      'Confirm only if the same code is shown on both devices.';

  @override
  String get syncPairingApprove => 'Codes match';

  @override
  String get syncPairingReject => 'Cancel';

  @override
  String get syncPairedOk => 'Device paired.';

  @override
  String get syncDeviceForgotten => 'Device removed from trusted list.';

  @override
  String get syncRestarted => 'Sync service restarted.';

  @override
  String get syncReportApplied => 'Applied';

  @override
  String get syncReportSkipped => 'Skipped';

  @override
  String get syncReportPurged => 'Deleted';

  @override
  String get syncRestart => 'Restart';

  @override
  String get syncLogs => 'Logs';

  @override
  String get debugLogsTitle => 'Logs';

  @override
  String get debugLogsClear => 'Clear';

  @override
  String get debugLogsEmpty => 'No log entries';

  @override
  String syncPairingTimeLeft(int seconds) {
    return '${seconds}s left';
  }

  @override
  String get syncErrorTrustRevoked =>
      'The other device cancelled the pairing. Pair the devices again to sync.';

  @override
  String get syncPairingCancelled => 'Pairing cancelled.';

  @override
  String get syncPairingAutoEstablished =>
      'The device already trusts us — pairing established immediately.';

  @override
  String get historyActionAddedBySync => 'Added by sync';

  @override
  String get historyActionUpdatedBySync => 'Updated by sync';

  @override
  String get historyActionDeletedBySync => 'Deleted by sync';

  @override
  String syncReportImported(int count) {
    return 'Added: $count';
  }

  @override
  String syncReportUpdated(int count) {
    return 'Updated: $count';
  }

  @override
  String syncReportDeleted(int count) {
    return 'Deleted: $count';
  }

  @override
  String syncReportSkippedSelf(int count) {
    return 'Own (echo): $count';
  }

  @override
  String syncReportSkippedDuplicate(int count) {
    return 'Duplicates: $count';
  }

  @override
  String get syncReportTitle => 'Sync report';

  @override
  String get syncReportConflicts => 'Conflicts';

  @override
  String syncReportPushed(int count) {
    return 'Sent: $count';
  }

  @override
  String get trayOpen => 'Open';

  @override
  String get trayLock => 'Lock';

  @override
  String get trayExit => 'Exit';

  @override
  String get settingsCloseToTray => 'Minimize to tray on close';

  @override
  String get settingsCloseToTrayHint =>
      'The close button hides the window; exit via the tray menu';

  @override
  String get syncNotificationCompleteTitle => 'Sync complete';

  @override
  String syncNotificationCompleteTitlePeer(String peer) {
    return 'Sync with $peer complete';
  }

  @override
  String syncNotificationCompleteBody(int imported, int updated, int deleted) {
    return 'Imported: $imported · Updated: $updated · Deleted: $deleted';
  }

  @override
  String get syncNotificationErrorTitle => 'Sync failed';

  @override
  String get settingsScreenshotProtection => 'Screenshot protection';

  @override
  String get settingsScreenshotProtectionHint =>
      'Screenshots and screen recording are blocked; content is hidden in the recent apps view';

  @override
  String get securityAnalysisTitle => 'Security Analysis';

  @override
  String securityTotalItems(int count) {
    return 'Checked $count items';
  }

  @override
  String get securitySectionWeak => 'Weak passwords';

  @override
  String get securitySectionReused => 'Reused passwords';

  @override
  String get securitySectionCompromised => 'Found in known leaks';

  @override
  String get securitySectionOld => 'Older than 180 days';

  @override
  String get securityGoToEdit => 'Edit';

  @override
  String get securityRecommendationsTitle => 'Recommendations';

  @override
  String get securityRecWeak =>
      'Use a longer password with mixed case, digits and symbols.';

  @override
  String get securityRecReused =>
      'Never reuse the same password on different sites.';

  @override
  String get securityRecCompromised =>
      'Change passwords that appear in public leak databases immediately.';

  @override
  String get securityRecOld =>
      'Rotate passwords for critical accounts at least every 6 months.';

  @override
  String get settingsSecurityAnalysis => 'Security analysis';

  @override
  String get retry => 'Retry';

  @override
  String securityGoodPasswords(int good, int total) {
    return '$good of $total secure';
  }

  @override
  String get loginWrongPassword => 'Wrong password';

  @override
  String loginLockedOut(String time) {
    return 'Too many attempts. Try again in $time';
  }

  @override
  String loginRetrySeconds(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds seconds',
      one: '$seconds second',
    );
    return '$_temp0';
  }

  @override
  String loginRetryClock(String minutes, String seconds) {
    return '$minutes:$seconds';
  }

  @override
  String loginAttemptsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count attempts left before lockout',
      one: '$count attempt left before lockout',
    );
    return '$_temp0';
  }

  @override
  String get masterPasswordStrengthWeak => 'Weak';

  @override
  String get masterPasswordStrengthMedium => 'Medium';

  @override
  String get masterPasswordStrengthStrong => 'Strong';

  @override
  String get masterPasswordWeakWarning =>
      'Your password is too simple. We recommend 12+ characters with digits and special characters';

  @override
  String get settingsMasterPasswordWeak => 'Master password is too simple';

  @override
  String get settingsMasterPasswordWeakHint =>
      'We recommend 12+ characters with digits and special characters';

  @override
  String get settingsMasterPasswordWeakAction => 'Change password';

  @override
  String get vaultAddEntry => 'Add';

  @override
  String get searchAction => 'Search';

  @override
  String get commandPaletteHint => 'Search all entries…';

  @override
  String get commandPaletteEmptyQueryTitle => 'Quick search';

  @override
  String get commandPaletteEmptyQueryDescription =>
      'Type a title, login, URL or tag. Secrets are not indexed.';

  @override
  String get commandPaletteNoResultsTitle => 'No results';

  @override
  String get commandPaletteNoResultsDescription => 'Try a different query.';

  @override
  String get commandPaletteLoadError => 'Failed to load entries';

  @override
  String get commandPaletteCloseHint => 'Esc to close';

  @override
  String get vaultTypePassword => 'Password';

  @override
  String get vaultTypeCard => 'Card';

  @override
  String get vaultTypeNote => 'Note';

  @override
  String get vaultTypeIdentity => 'Identity';

  @override
  String get vaultTypeOtp => 'OTP';

  @override
  String get integrityCheckTitle => 'Integrity check';

  @override
  String get integrityCheckSubtitle => 'Vault file diagnostics';

  @override
  String get integrityRerun => 'Run again';

  @override
  String integritySummary(int ok, int total) {
    return 'Passed: $ok of $total';
  }

  @override
  String integrityFailedCount(int count) {
    return 'Failed: $count';
  }

  @override
  String integrityWarningCount(int count) {
    return 'Warnings: $count';
  }

  @override
  String get integrityLoadError => 'Check failed';

  @override
  String get integrityStatusOk => 'OK';

  @override
  String get integrityStatusWarning => 'Warning';

  @override
  String get integrityStatusFailed => 'Failed';

  @override
  String get integrityStatusSkipped => 'Skipped';

  @override
  String get integrityReasonLocked => 'Vault is locked';

  @override
  String get integrityReasonMissing => 'File is missing';

  @override
  String get integrityReasonUnused => 'Not used';

  @override
  String get integrityReasonEmpty => 'File is empty';

  @override
  String get integrityReasonReadFailed => 'Read failed';

  @override
  String get integrityReasonDecryptFailed => 'Decryption failed';

  @override
  String get integrityReasonJsonInvalid => 'Invalid JSON';

  @override
  String get integrityReasonBackupUsed =>
      'Primary file is damaged, backup is readable';

  @override
  String get integrityReasonMetaInvalid => 'Invalid vault metadata';

  @override
  String get integrityReasonMacInvalid => 'File signature mismatch';

  @override
  String get integrityReasonKeystoreUnavailable =>
      'System keystore unavailable';

  @override
  String get integrityReasonNotInitialized => 'Not initialized yet';

  @override
  String get integrityReasonTampered => 'File removed while signing key exists';

  @override
  String get integrityReasonOrphanTemp => 'Leftover temporary file';

  @override
  String get integrityReasonBackupPresent => '.bak backup present';

  @override
  String get masterPasswordReminderTitle =>
      'Time to change your master password';

  @override
  String masterPasswordReminderMessage(int days) {
    return 'The master password has not been changed for $days days. Regular rotation reduces risk.';
  }

  @override
  String masterPasswordReminderWeakMessage(int days) {
    return 'The master password is weak and has not been changed for $days days. Change it as soon as possible.';
  }

  @override
  String get masterPasswordReminderChange => 'Change password';

  @override
  String get masterPasswordReminderLater => 'Later';

  @override
  String get settingsExportArchive => 'Export to archive';

  @override
  String get exportArchiveTitle => 'Export to encrypted archive';

  @override
  String get exportArchivePassword => 'Archive password';

  @override
  String get exportArchivePasswordRepeat => 'Repeat archive password';

  @override
  String get exportArchivePasswordHint =>
      'The archive password is unrelated to the master password. Remember it — there is no recovery.';

  @override
  String get exportArchiveConfirm => 'Export';

  @override
  String exportArchiveDone(int count, String fileName) {
    return 'Exported $count entries to $fileName';
  }

  @override
  String get settingsClearDataHint => 'Delete all entries, settings and keys';

  @override
  String get resetDataTitle => 'Clear data';

  @override
  String get resetDataWarning =>
      'All entries and history, the master password and mnemonic, settings, paired devices and sync state will be permanently deleted. This cannot be undone.';

  @override
  String get resetDataBackupHint =>
      'Make sure you have a recovery kit or an export: there will be nothing to restore from.';

  @override
  String get resetDataPhrase => 'DELETE';

  @override
  String resetDataConfirmLabel(String phrase) {
    return 'Type $phrase to confirm';
  }

  @override
  String get resetDataPhraseMismatch => 'Phrase does not match';

  @override
  String get resetDataAction => 'Delete everything';

  @override
  String get resetDataFailed => 'Failed to clear data';

  @override
  String get secureFieldHint =>
      'Secure input: suggestions and learning disabled';

  @override
  String get detailSelectTitle => 'Select an item to view and edit it here';

  @override
  String get generatorModePassword => 'Password';

  @override
  String get generatorModePassphrase => 'Passphrase';

  @override
  String passphraseWordCount(int count) {
    return 'Words: $count';
  }

  @override
  String passphraseEntropy(int bits) {
    return 'Entropy ≈ $bits bits';
  }

  @override
  String get passphraseSeparator => 'Separator';

  @override
  String get passphraseSeparatorDash => 'Hyphen (-)';

  @override
  String get passphraseSeparatorSpace => 'Space';

  @override
  String get passphraseSeparatorDot => 'Dot (.)';

  @override
  String get passphraseSeparatorComma => 'Comma (,)';

  @override
  String get passphraseCapitalize => 'Capitalize words';

  @override
  String get passphraseAddNumber => 'Append a digit';

  @override
  String get syncQrShow => 'Show QR';

  @override
  String get syncQrScan => 'Scan QR';

  @override
  String get syncQrImport => 'Import QR image';

  @override
  String get syncQrShowTitle => 'Pairing QR code';

  @override
  String get syncQrShowHint => 'Scan this code on the other device';

  @override
  String get syncQrRefresh => 'Refresh code';

  @override
  String get syncQrScanTitle => 'Scan QR code';

  @override
  String get syncQrScanHint => 'Point the camera at a SafeBox pairing QR code';

  @override
  String get syncQrImportTitle => 'Import QR code';

  @override
  String get syncQrImportHint =>
      'Choose an image with a SafeBox pairing QR code';

  @override
  String get syncQrImportPick => 'Choose image';

  @override
  String get syncQrInvalid => 'Invalid QR code';

  @override
  String syncQrAlreadyPaired(String alias) {
    return 'Already paired with $alias';
  }

  @override
  String get syncQrKeyMismatch =>
      'The device key does not match the trusted key';

  @override
  String get syncQrFingerprintMismatch =>
      'The device at this address does not match the QR code';

  @override
  String get syncQrTorch => 'Toggle flashlight';

  @override
  String get syncQrTorchUnavailable => 'Flashlight is not available';

  @override
  String get syncQrSwitchCamera => 'Switch camera';

  @override
  String get syncQrCameraError => 'Camera error';

  @override
  String get syncQrPermissionDenied => 'Camera permission denied';

  @override
  String get syncQrUnsupported => 'QR scanning is not supported on this device';

  @override
  String get shareAction => 'Share';

  @override
  String get shareTitle => 'Share the post';

  @override
  String get shareKeyLabel => 'Decryption key';

  @override
  String get shareCopyKey => 'Copy the key';

  @override
  String get shareKeyCopied => 'The key has been copied';

  @override
  String shareWarning(int minutes) {
    return 'Please share the key separately from the QR code. The code is valid for $minutes minutes.';
  }

  @override
  String shareExpiresIn(String time) {
    return 'Expires in $time';
  }

  @override
  String get shareClose => 'Close';

  @override
  String get shareRetry => 'Repeat';

  @override
  String get shareGenerateFailed => 'Failed to create QR code';

  @override
  String get shareTooLarge => 'Entry is too large for QR code';

  @override
  String get shareReceiveEntry => 'Get QR record';

  @override
  String get shareReceiveTitle => 'Get QR record';

  @override
  String get shareKeyField => 'Decryption key';

  @override
  String get shareScanQr => 'Scan QR';

  @override
  String get shareScanTitle => 'Scan QR';

  @override
  String get shareQrCaptured => 'QR code received';

  @override
  String get shareQrDataField => 'QR Code data (base64)';

  @override
  String get shareUseQrData => 'Use data';

  @override
  String get shareDecrypt => 'Decrypt';

  @override
  String get sharePreviewTitle => 'Preview';

  @override
  String get shareSave => 'Save';

  @override
  String get shareSaved => 'Record saved';

  @override
  String get shareSaveFailed => 'Not the record could be saved';

  @override
  String get shareExpired => 'QR code expired';

  @override
  String get shareWrongKey => 'Invalid key or corrupted QR code';

  @override
  String get shareInvalidQr => 'Incorrect QR code';

  @override
  String get shareQrCameraError => 'Camera unavailable';

  @override
  String get shareTypePassword => 'Password';

  @override
  String get shareTypeCard => 'Card';

  @override
  String get shareTypeNote => 'Note';

  @override
  String get shareTypeIdentity => 'Personal data';

  @override
  String get shareTypeOtp => 'OTP account';

  @override
  String get settingsExportCsv => 'Export to CSV';

  @override
  String get settingsExportCsvHint =>
      'Passwords, cards, notes, identities or OTP';

  @override
  String get settingsImportCsv => 'Import from CSV';

  @override
  String get settingsImportCsvHint =>
      'Add records of the selected type from a file';

  @override
  String get exportEntityType => 'Record type';

  @override
  String get importEntityType => 'Record type';

  @override
  String get entityTypePassword => 'Passwords';

  @override
  String get entityTypeCard => 'Cards';

  @override
  String get entityTypeNote => 'Notes';

  @override
  String get entityTypeIdentity => 'Identities';

  @override
  String get entityTypeOtp => 'OTP';

  @override
  String get exportFieldSeparator => 'CSV field separator';

  @override
  String get exportSeparatorInvalid => 'Quotes and line breaks are not allowed';

  @override
  String get importArchiveTypeMismatch =>
      'The archive contains a different record type. Select the correct type and retry.';

  @override
  String get settingsExportArchiveHint =>
      'Selected record type into an encrypted ZIP';

  @override
  String get exportArchiveWarning =>
      'The archive contains records of the selected type. The archive password cannot be recovered — keep it separately.';

  @override
  String get settingsImportArchive => 'Import from archive';

  @override
  String get settingsImportArchiveHint =>
      'Restore records from an encrypted archive';

  @override
  String get importArchiveTitle => 'Import from archive';

  @override
  String get importArchiveAnotherFile => 'Another file';

  @override
  String get importArchiveConfirm => 'Import';

  @override
  String get importArchiveWrongPassword => 'Wrong archive password';

  @override
  String get importArchivePassword => 'Archive password';

  @override
  String get importArchivePasswordHint =>
      'The password set when the archive was exported';

  @override
  String get importArchiveCorrupt =>
      'The archive is corrupt or has an unknown format';

  @override
  String get importArchiveDragDrop =>
      'Drag and drop a ZIP archive here or pick a file';

  @override
  String get importArchivePickHint => 'Pick a ZIP archive to import';

  @override
  String get sharePickQrImage => 'Pick QR code image';

  @override
  String get sharePickQrImageHint =>
      'Upload a screenshot or photo of the QR code';

  @override
  String get shareQrDecodeFailed => 'Failed to decode QR code from the image';

  @override
  String get shareImagePickFailed => 'Failed to load the image';

  @override
  String get securitySectionHibp => 'Found in data breaches';

  @override
  String get securityHibpTitle => 'Check for data breaches';

  @override
  String get securityHibpDescription =>
      'Check if your passwords have been exposed in known data breaches. Your passwords are never sent to the server.';

  @override
  String get securityHibpCheckButton => 'Check for breaches';

  @override
  String get securityHibpChecking => 'Checking for breaches...';

  @override
  String securityHibpProgress(int checked, int total) {
    return 'Checked $checked of $total';
  }

  @override
  String securityHibpFound(int count) {
    return 'Found $count password(s) in breaches';
  }

  @override
  String get securityHibpNetworkError =>
      'Network error. Unable to check for breaches.';

  @override
  String get settingsHibpCheck => 'Check passwords for breaches';

  @override
  String get settingsHibpCheckDescription =>
      'Automatically check if your passwords have been exposed in data breaches using Have I Been Pwned';

  @override
  String get securityRecHibp =>
      'Change passwords found in data breaches immediately';

  @override
  String get securityHibpCheckAgain => 'Check again';

  @override
  String get securityHibpAllClear =>
      'No passwords were found in known breaches.';

  @override
  String get securityChangePassword => 'Change password';

  @override
  String get auditLogTitle => 'Security Log';

  @override
  String get auditLogSubtitle => 'Login events, changes, and synchronization';

  @override
  String get auditLogEmpty => 'No events yet';

  @override
  String get auditLogLoadError => 'Failed to load the log';

  @override
  String get auditLogLoadMore => 'Load more';

  @override
  String get auditLogLoadMoreFailed => 'Failed to load the following events';

  @override
  String get auditLogClear => 'Clear log';

  @override
  String get auditLogClearConfirmTitle => 'Clear security log?';

  @override
  String get auditLogClearConfirmMessage =>
      'All events will be deleted without the possibility of recovery.';

  @override
  String get auditLogClearConfirm => 'Clear';

  @override
  String get auditLogCleared => 'The log has been cleared';

  @override
  String get auditLogClearFailed => 'Failed to clear the log';

  @override
  String get auditLogFilterLabel => 'Filter';

  @override
  String get auditLogFilterAll => 'All';

  @override
  String get auditLogFilterLogins => 'Logins';

  @override
  String get auditLogFilterErrors => 'Errors';

  @override
  String get auditLogFilterChanges => 'Changes';

  @override
  String get auditEventUnlockSuccess => 'Successful login';

  @override
  String get auditEventUnlockFailure => 'Failed login';

  @override
  String get auditEventLockoutTriggered => 'Lockout activated';

  @override
  String get auditEventMasterPasswordCreated => 'Master password created';

  @override
  String get auditEventMasterPasswordChanged => 'Master password changed';

  @override
  String get auditEventBiometricsEnabled => 'Biometrics enabled';

  @override
  String get auditEventBiometricsDisabled => 'Biometrics disabled';

  @override
  String get auditEventVaultCleared => 'Vault cleared';

  @override
  String get auditEventBackupCreated => 'Backup created';

  @override
  String get auditEventBackupRestored => 'Restoration completed';

  @override
  String get auditEventEmergencyAccessActivated => 'Emergency access activated';

  @override
  String get auditEventSyncCompleted => 'Synchronization completed';

  @override
  String get auditEventSyncFailed => 'Synchronization error';

  @override
  String get auditEventCloudBackupCreated => 'Cloud backup created';

  @override
  String get auditEventCloudBackupRestored =>
      'Restoration from cloud backup completed';

  @override
  String get auditEventCrossDeviceAutofillRequest =>
      'Autofill request to other devices';

  @override
  String get auditEventCrossDeviceAutofillResult => 'Autofill search result';

  @override
  String get auditEventCrossDeviceAutofillServed =>
      'Password shared with another device';

  @override
  String get auditEventUsbKeyCreated => 'USB key created';

  @override
  String get auditEventUsbKeyDeleted => 'USB key deleted';

  @override
  String get auditEventUsbUnlockSuccess => 'Signed in with USB key';

  @override
  String get auditEventUsbUnlockFailure => 'Wrong USB key PIN';

  @override
  String get passwordsFilterAdvanced => 'Filters';

  @override
  String get passwordsFilterDateRange => 'Date range';

  @override
  String get passwordsFilterCreated => 'Created';

  @override
  String get passwordsFilterUpdated => 'Updated';

  @override
  String get passwordsFilterHasTotp => 'With TOTP only';

  @override
  String get passwordsFilterStrength => 'Password strength';

  @override
  String get passwordsFilterStrengthAll => 'All';

  @override
  String get passwordsFilterStrengthWeak => 'Weak';

  @override
  String get passwordsFilterStrengthMedium => 'Medium';

  @override
  String get passwordsFilterStrengthStrong => 'Strong';

  @override
  String get cardsFilterExpiring => 'Expiring';

  @override
  String get cardsFilterAllBanks => 'All banks';

  @override
  String get notesFilterNonEmpty => 'Non-empty';

  @override
  String get notesFilterLengthAll => 'All lengths';

  @override
  String get notesFilterLengthShort => 'Short';

  @override
  String get notesFilterLengthLong => 'Long';

  @override
  String get identitiesFilterHasEmail => 'With email';

  @override
  String get identitiesFilterHasPhone => 'With phone';

  @override
  String get identitiesFilterHasPassport => 'With passport';

  @override
  String get otpFilterAllIssuers => 'All issuers';

  @override
  String get otpFilterAlgorithmAll => 'All algorithms';

  @override
  String get passwordsTotpOverwriteTitle => 'Overwrite TOTP secret?';

  @override
  String get passwordsTotpOverwriteMessage =>
      'A TOTP secret is already set. Do you want to replace it with the scanned value?';

  @override
  String get passwordsTotpOverwriteConfirm => 'Overwrite';

  @override
  String get qrScanDesktopUnavailable =>
      'QR scanning is only available on mobile devices';

  @override
  String get otpQrInvalidUri => 'Invalid QR code. Expected otpauth://';

  @override
  String get otpQrUnsupportedType =>
      'Unsupported OTP type. Only TOTP is supported';

  @override
  String get otpQrInvalidParams => 'Invalid OTP parameters';

  @override
  String get settingsBackupExport => 'Export settings';

  @override
  String get settingsBackupExportSubtitle =>
      'Theme, timeouts, generator defaults — no secrets included';

  @override
  String get settingsBackupImport => 'Import settings';

  @override
  String get settingsBackupImportSubtitle =>
      'Restore from a settings backup file';

  @override
  String get settingsBackupExportSuccess => 'Settings exported';

  @override
  String get settingsBackupExportFailed => 'Could not export settings';

  @override
  String get settingsBackupImportSuccess =>
      'Settings restored. Biometrics and sync state were reset for this device.';

  @override
  String get settingsBackupImportSuccessOlder =>
      'Settings restored from an older backup format. Missing values were set to defaults.';

  @override
  String get settingsBackupImportUnsupported =>
      'This file was created by a newer version of SafeBox. Update the app to import it.';

  @override
  String get settingsBackupImportInvalid => 'Invalid settings backup file';

  @override
  String get settingsBackupImportIoError => 'Could not read or write the file';

  @override
  String get settingsBackupImportConfirmTitle => 'Replace current settings?';

  @override
  String get settingsBackupImportConfirmMessage =>
      'Current theme, timeouts and generator defaults will be overwritten. Biometrics and sync state are not transferred.';

  @override
  String get settingsBackupImportConfirmAction => 'Restore';

  @override
  String get settingsBackupSaveDialogTitle => 'Save settings backup';

  @override
  String get settingsBackupPickDialogTitle => 'Select settings backup file';

  @override
  String get settingsSecureKeyboardHint =>
      'Use the in-app keyboard for secret fields instead of the system keyboard. The system keyboard never sees your input.';

  @override
  String get scanTitle => 'Scan QR';

  @override
  String get scanImportImage => 'Select image with QR';

  @override
  String get scanTorch => 'Flash';

  @override
  String get scanSwitchCamera => 'Switch camera';

  @override
  String get scanTorchUnavailable => 'Flash is unavailable';

  @override
  String get scanCameraError => 'Failed to open camera';

  @override
  String get scanUnrecognized => 'QR is not recognized as SafeBox data';

  @override
  String get scanConfirmSyncTitle => 'Sync request';

  @override
  String get scanConfirmSyncBody =>
      'QR contains a pairing request with another device. Start pairing?';

  @override
  String get scanConfirmShareTitle => 'Receiving a record';

  @override
  String get scanConfirmShareBody =>
      'The QR contains a record from another storage. Accept it?';

  @override
  String get autofillSection => 'Autofill';

  @override
  String get autofillEnable => 'Enable autofill server';

  @override
  String get autofillEnableHint =>
      'Allow the browser extension to request passwords while the vault is unlocked';

  @override
  String get autofillStatusTitle => 'Status';

  @override
  String get autofillStatusRunning => 'Autofill server is running';

  @override
  String get autofillStatusLocked => 'Vault is locked — autofill is paused';

  @override
  String get autofillStatusDisabled => 'Autofill is off';

  @override
  String get autofillStatusError => 'Autofill server failed to start';

  @override
  String get autofillInstructions =>
      'Install the SafeBox extension for Chrome, download safebox_bridge and run the registration script (register_host.ps1 on Windows, register_host.sh on Linux). Replace <EXTENSION_ID> with the ID shown in chrome://extensions.';

  @override
  String get autofillOpenFolder => 'Open bridge folder';

  @override
  String get autofillFolderError => 'Could not open the folder';

  @override
  String get autofillCopyCommand => 'Copy registration command';

  @override
  String get autofillCommandCopied => 'Command copied';

  @override
  String get autostartEnable => 'Launch SafeBox at system startup';

  @override
  String get autostartEnableHint =>
      'Starts in tray, so autofill works without opening the app';

  @override
  String get legacyDisabledWarningTitle => 'No recovery';

  @override
  String get legacyWarningOk => 'Understood';

  @override
  String get legacyKitNewSharesTitle => 'New Digital Legacy kit';

  @override
  String get legacyKitNewSharesHint =>
      'Save the new shares and distribute them to trusted contacts. Old shares no longer work.';

  @override
  String get legacyKitDone => 'Done';

  @override
  String get emergencyNotActive =>
      'Emergency recovery is unavailable: the inactivity period has not expired.';

  @override
  String get legacyDecisionTitle => 'Update Digital Legacy?';

  @override
  String get legacyDecisionMessage =>
      'Master password changed; old shares no longer work. Generate a new kit or disable Digital Legacy?';

  @override
  String get legacyRegenerateKit => 'New kit';

  @override
  String get legacyDisableKit => 'Disable';

  @override
  String get legacyDisabledNoRecovery =>
      'Digital Legacy disabled. You are left without emergency recovery.';

  @override
  String get kitRegenerationFailed =>
      'Failed to generate a new kit. Try again.';

  @override
  String get kitDisableFailed => 'Failed to disable Digital Legacy. Try again.';

  @override
  String undoPasswordsDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Deleted $count passwords',
      one: 'Deleted $count password',
    );
    return '$_temp0';
  }

  @override
  String undoCardsDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Deleted $count cards',
      one: 'Deleted $count card',
    );
    return '$_temp0';
  }

  @override
  String undoNotesDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Deleted $count notes',
      one: 'Deleted $count note',
    );
    return '$_temp0';
  }

  @override
  String undoIdentitiesDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Deleted $count identities',
      one: 'Deleted $count identity',
    );
    return '$_temp0';
  }

  @override
  String undoOtpsDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Deleted $count OTP accounts',
      one: 'Deleted $count OTP account',
    );
    return '$_temp0';
  }

  @override
  String get historyRestoreTitle => 'Restoring';

  @override
  String historyRestoreProgress(int current, int total) {
    return 'Restoring $current of $total…';
  }

  @override
  String get historyRestoreCancel => 'Cancel';

  @override
  String get historyRestoreCancelling => 'Cancelling…';

  @override
  String historyRestoredCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Restored $count entries',
      one: 'Restored $count entry',
    );
    return '$_temp0';
  }

  @override
  String historyRestoreCancelled(int restored, int total) {
    return 'Cancelled. Restored $restored of $total';
  }

  @override
  String get settingsDeviceAlias => 'Device name';

  @override
  String get settingsDeviceAliasHint => 'Visible to other devices';

  @override
  String get moreActions => 'More';

  @override
  String get settingsNavPanel => 'Navigation bar';

  @override
  String get settingsNavPanelHint =>
      'Choose which sections appear in the bottom bar';

  @override
  String get navPanelDialogHint =>
      'Pick 2 to 5 sections. The rest go to the More menu.';

  @override
  String navPanelSelectedCount(int count, int max) {
    return '$count of $max selected';
  }

  @override
  String get settingsDeviceSection => 'Device';

  @override
  String get settingsDeviceIcon => 'Device icon';

  @override
  String get settingsDeviceIconHint => 'Shown in sharing and sync';

  @override
  String get deviceIconAuto => 'Auto';

  @override
  String get deviceIconPhone => 'Phone';

  @override
  String get deviceIconTablet => 'Tablet';

  @override
  String get deviceIconLaptop => 'Laptop';

  @override
  String get deviceIconDesktop => 'Desktop';

  @override
  String get deviceIconServer => 'Server';

  @override
  String get deviceIconWatch => 'Watch';

  @override
  String get deviceIconOther => 'Other';

  @override
  String get settingsQrSharing => 'QR sharing';

  @override
  String get settingsCsvTransfer => 'CSV import / export';

  @override
  String get settingsCsvTransferHint =>
      'Unencrypted format for transferring entries';

  @override
  String get settingsArchives => 'Encrypted archives';

  @override
  String get settingsArchivesHint => 'Password-protected export and import';

  @override
  String get settingsConfigBackup => 'Settings backup';

  @override
  String get settingsConfigBackupHint => 'Export and restore app settings';

  @override
  String get settingsRepository => 'Repository';

  @override
  String get settingsRepositoryHint => 'Source code on GitHub';

  @override
  String get settingsContacts => 'Contacts';

  @override
  String get settingsContactsHint => 'Contact the developer';

  @override
  String get settingsContactEmail => 'Email';

  @override
  String get settingsContactTelegram => 'Telegram';

  @override
  String get settingsContactWebsite => 'Website';

  @override
  String get settingsThirdPartyLicenses => 'Third-party licenses';

  @override
  String get settingsThirdPartyLicensesHint => 'Licenses of the packages used';

  @override
  String get settingsLinkError => 'Could not open the link';

  @override
  String get settingsLicenseLoadError => 'Could not load the license text';

  @override
  String get settingsHotkeysSection => 'Hotkeys';

  @override
  String get hotkeysTitle => 'Keyboard hotkeys';

  @override
  String get hotkeysSubtitle => 'Global and in-app key combinations';

  @override
  String get hotkeyActionNewEntry => 'New entry';

  @override
  String get hotkeyActionFocusSearch => 'Focus search';

  @override
  String get hotkeyActionShowWindow => 'Show window';

  @override
  String get hotkeyActionGoBack => 'Go back';

  @override
  String get hotkeyChange => 'Change';

  @override
  String get hotkeyCurrent => 'Current';

  @override
  String get hotkeyNotAssigned => 'Not assigned';

  @override
  String get hotkeyReset => 'Reset to defaults';

  @override
  String get hotkeyResetConfirmTitle => 'Reset hotkeys?';

  @override
  String get hotkeyResetConfirmMessage =>
      'All key combinations will be restored to their defaults.';

  @override
  String get hotkeyRecordTitle => 'Press a key combination';

  @override
  String get hotkeyRecordHint =>
      'Hold Ctrl, Alt, Shift or Win and press a key. Esc — cancel.';

  @override
  String get hotkeyModifierRequired =>
      'The combination must include Ctrl, Alt or Win';

  @override
  String get hotkeyConflictTitle => 'Combination already in use';

  @override
  String hotkeyConflictMessage(String action) {
    return 'This combination is already used for \"$action\". Swap the combinations?';
  }

  @override
  String get hotkeySwap => 'Swap';

  @override
  String get hotkeyOsRejected =>
      'The system rejected this combination. It is probably reserved by another app.';

  @override
  String get hotkeySaveFailed => 'Failed to save hotkeys';

  @override
  String hotkeyRegisterFailed(String actions) {
    return 'Could not register: $actions. Assign a different combination.';
  }

  @override
  String get legacyKitDecisionTitle => 'Digital Legacy requires update';

  @override
  String get legacyKitDecisionMessage =>
      'You have changed your master password. Old recovery shares (SSS) no longer match the new key. You must regenerate the shares or explicitly disable emergency access.';

  @override
  String get legacyKitDecisionUpdate => 'Regenerate shares';

  @override
  String get legacyKitDecisionDisable => 'Disable emergency access';

  @override
  String get legacyKitSharesTitle => 'New Recovery Shares';

  @override
  String get legacyKitSharesMessage =>
      'Save these new shares in secure locations. Old shares are now invalid.';

  @override
  String shareExpiresInSeconds(int seconds) {
    return 'Expires in $seconds s';
  }

  @override
  String get shareQrExpired => 'Code expired';

  @override
  String get shareRefreshQr => 'Refresh QR';

  @override
  String shareWarningSeconds(int seconds) {
    return 'Code is valid for $seconds seconds. Do not show it to others.';
  }

  @override
  String get shareQrUsed => 'This code has already been used';

  @override
  String get cloudBackupTitle => 'Cloud Backup';

  @override
  String get cloudBackupFolder => 'Backup Folder';

  @override
  String get cloudBackupFolderNotSet => 'Not selected';

  @override
  String get cloudBackupRun => 'Backup Now';

  @override
  String get cloudBackupRestore => 'Restore from Backup';

  @override
  String get cloudBackupLast => 'Last Backup';

  @override
  String get cloudBackupNever => 'Never';

  @override
  String get cloudBackupPasswordTitle => 'Backup Password';

  @override
  String get cloudBackupRestorePasswordTitle => 'Enter Backup Password';

  @override
  String get cloudBackupPasswordHint =>
      'This password is separate from your master password. It is not stored anywhere. Remember it, or you won\'t be able to restore your backup.';

  @override
  String get cloudBackupPasswordTooShort =>
      'Password must be at least 8 characters';

  @override
  String get cloudBackupSuccess => 'Backup saved successfully';

  @override
  String get cloudBackupRestoreConfirmTitle => 'Restore Backup?';

  @override
  String get cloudBackupRestoreConfirmHint =>
      'All current data will be permanently replaced by the backup data.';

  @override
  String get cloudBackupRestoreSuccess => 'Backup restored successfully';

  @override
  String get cloudBackupPasswordRequired => 'Password is required';

  @override
  String get cloudBackupSelectFile => 'Select backup file';

  @override
  String get historyDeleteTitle => 'Deleting entries';

  @override
  String historyDeleteProgress(int processed, int total) {
    return 'Deleting $processed of $total...';
  }

  @override
  String get historyDeleteCancel => 'Cancel';

  @override
  String get historyDeleteCancelling => 'Cancelling...';

  @override
  String historyDeletedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries deleted',
      one: '1 entry deleted',
    );
    return '$_temp0';
  }

  @override
  String historyDeleteCancelled(int deleted, int total) {
    return 'Deletion cancelled: $deleted of $total entries deleted';
  }

  @override
  String historyTodayAt(String time) {
    return 'Today, $time';
  }

  @override
  String get crossDeviceAutofillEnable =>
      'Request passwords from other devices';

  @override
  String get crossDeviceAutofillEnableHint =>
      'If nothing is found locally, SafeBox asks your paired devices over the local network.';

  @override
  String get crossDeviceAutofillRequireConfirmation => 'Require confirmation';

  @override
  String get crossDeviceAutofillRequireConfirmationHint =>
      'This device asks you before sharing a password with a paired device.';

  @override
  String get crossDeviceAutofillTimeoutLabel => 'Lookup timeout';

  @override
  String get crossDeviceAutofillTimeoutHint =>
      'Fixed: 45 seconds for all devices. The confirmation window on this device is 40 seconds.';

  @override
  String get crossDeviceAutofillConfirmationTitle => 'Password request';

  @override
  String crossDeviceAutofillConfirmationMessage(String peer, String host) {
    return '$peer asks for a password for $host.';
  }

  @override
  String get crossDeviceAutofillConfirmationAllow => 'Allow';

  @override
  String get crossDeviceAutofillConfirmationDeny => 'Deny';

  @override
  String crossDeviceAutofillConfirmationTimeLeft(int seconds) {
    return 'Auto-deny in $seconds s';
  }

  @override
  String crossDeviceAutofillHostBody(String host) {
    return 'Site: $host';
  }

  @override
  String get crossDeviceAutofillSearchingTitle => 'Not found locally';

  @override
  String get crossDeviceAutofillSearchingBody => 'Searching on other devices…';

  @override
  String get crossDeviceAutofillAddedLocally => 'Entry added locally';

  @override
  String get crossDeviceAutofillTapAgain =>
      'Tap the input field again to autofill';

  @override
  String get crossDeviceAutofillNotFound => 'Not found on other devices';

  @override
  String get crossDeviceAutofillDenied => 'Request denied on the other device';

  @override
  String get crossDeviceAutofillNoAnswer => 'No answer from other devices';

  @override
  String get crossDeviceAutofillFailed => 'Could not search on other devices';

  @override
  String get crossDeviceAutofillUnavailable =>
      'Search on other devices is unavailable';

  @override
  String get crossDeviceAutofillOpenApp =>
      'Open SafeBox to search on other devices';

  @override
  String get crossDeviceAutofillDisabled =>
      'Search on other devices is turned off';

  @override
  String get syncErrorAutofillDenied =>
      'The other device denied the password request';

  @override
  String get crossDeviceAutofillLastLookup => 'Last lookup';

  @override
  String get crossDeviceAutofillNever => 'Not run yet';

  @override
  String get crossDeviceAutofillReasonFound => 'found';

  @override
  String get crossDeviceAutofillReasonDisabled => 'turned off';

  @override
  String get crossDeviceAutofillReasonLocked => 'vault locked';

  @override
  String get crossDeviceAutofillReasonNoSession => 'no session';

  @override
  String get crossDeviceAutofillReasonNotFound => 'not found';

  @override
  String get crossDeviceAutofillReasonDenied => 'denied';

  @override
  String get crossDeviceAutofillReasonTimeout => 'timeout';

  @override
  String get crossDeviceAutofillReasonNetwork => 'network';

  @override
  String get crossDeviceAutofillReasonProtocol => 'protocol error';

  @override
  String get crossDeviceAutofillReasonError => 'error';

  @override
  String get crossDeviceAutofillBackgroundEnable =>
      'Receive requests in background';

  @override
  String get crossDeviceAutofillBackgroundEnableHint =>
      'Keeps SafeBox running with a permanent notification so requests reach this device while the app is minimized. Passwords are never shared while the vault is locked.';

  @override
  String get crossDeviceAutofillDesktopReceiverTitle => 'Receiving requests';

  @override
  String get crossDeviceAutofillDesktopReceiverHint =>
      'SafeBox accepts requests while it is running — minimized to tray is enough.';

  @override
  String get crossDeviceAutofillIncomingLockedTitle =>
      'Password request denied';

  @override
  String crossDeviceAutofillIncomingLockedMessage(String peer, String host) {
    return '$peer asked for a password for $host. Unlock SafeBox to allow it.';
  }

  @override
  String get loginWithUsbKey => 'Sign in with USB key';

  @override
  String get usbLoginTitle => 'USB key sign-in';

  @override
  String get usbLoginAction => 'Unlock';

  @override
  String get usbLoginWrongPin => 'Wrong PIN';

  @override
  String get usbLoginMismatch =>
      'This USB key does not match the current vault. Rewrite it in Settings.';

  @override
  String get usbLoginNotFound => 'USB key not found. Reconnect the drive.';

  @override
  String get usbLoginInvalid => 'USB key file is corrupted';

  @override
  String get usbLoginFailed => 'USB sign-in failed';

  @override
  String get usbPinLabel => 'PIN';

  @override
  String get usbPinRepeatLabel => 'Repeat PIN';

  @override
  String get usbPinInvalid => 'PIN must be 6–64 digits';

  @override
  String get usbPinsDoNotMatch => 'PINs do not match';

  @override
  String get usbKeySelectDrive => 'USB drive';

  @override
  String get usbKeyTitle => 'USB key';

  @override
  String get usbKeyHint => 'Unlock the vault with a flash drive and PIN';

  @override
  String get usbKeyInProgress => 'In development';

  @override
  String get usbKeyCreate => 'Create USB key';

  @override
  String get usbKeyCreateTitle => 'Create USB key';

  @override
  String get usbKeyCreateAction => 'Create';

  @override
  String get usbKeyRewrite => 'Rewrite';

  @override
  String get usbKeyRewriteTitle => 'Rewrite USB key';

  @override
  String get usbKeyRewriteWarning =>
      'The existing key file on this drive will be overwritten.';

  @override
  String get usbKeyDelete => 'Delete';

  @override
  String get usbKeyUnnamed => 'USB key';

  @override
  String usbKeyCreatedAt(String date) {
    return 'Created $date';
  }

  @override
  String get usbKeyLabelLabel => 'Drive label';

  @override
  String get usbKeyPickFolder => 'Choose folder';

  @override
  String get usbKeyNoDrives =>
      'No removable drives found. Insert a flash drive or choose a folder.';

  @override
  String get usbKeyCreatedMsg => 'USB key created';

  @override
  String get usbKeyRewrittenMsg => 'USB key rewritten';

  @override
  String get usbKeyDeletedMsg => 'USB key deleted';

  @override
  String get usbKeyDeleteConfirmTitle => 'Delete USB key?';

  @override
  String usbKeyDeleteConfirm(String label) {
    return 'The key file will be deleted from \"$label\". You will no longer be able to sign in with this drive.';
  }

  @override
  String get usbKeyWriteFailed =>
      'Failed to write the USB key. Check the drive.';

  @override
  String get usbKeyDeleteFailed => 'Failed to delete the USB key';

  @override
  String get usbKeySessionLocked => 'Vault is locked';

  @override
  String get usbKeyRotationWarning =>
      'After a recovery reset with a new mnemonic (key rotation), the USB key becomes invalid and must be rewritten.';

  @override
  String get resetPasswordUsbKeyWarning =>
      'If you sign in with a USB key: after this reset it becomes invalid. Rewrite it in Settings → Security.';

  @override
  String get usbKeyGrantDrive => 'Select USB drive';

  @override
  String get securityAnalysisLoadError => 'Security analysis failed';

  @override
  String get cloudBackupErrorStorage =>
      'File system error. Check the backup folder.';

  @override
  String get cloudBackupErrorDecrypt =>
      'Failed to decrypt backup: wrong password or corrupted file.';

  @override
  String get cloudBackupErrorGeneric => 'Backup operation failed.';

  @override
  String get notificationChannelSecurity => 'Security';

  @override
  String get notificationChannelSecurityDescription =>
      'Breaches and weak passwords';

  @override
  String get notificationChannelSync => 'Synchronization';

  @override
  String get notificationChannelSyncDescription =>
      'Sync results and pairing requests';

  @override
  String get notificationChannelReminders => 'Reminders';

  @override
  String get notificationChannelRemindersDescription =>
      'Master password, backup and emergency access';

  @override
  String get autofillChannelConfirmDescription =>
      'Incoming password requests from paired devices';

  @override
  String get notificationHibpTitle => 'Breaches found';

  @override
  String notificationHibpBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Breaches found for $count passwords',
      one: 'Breaches found for $count password',
    );
    return '$_temp0';
  }

  @override
  String get notificationWeakReusedTitle => 'Password check';

  @override
  String notificationWeakOnlyBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Found $count weak passwords',
      one: 'Found $count weak password',
    );
    return '$_temp0';
  }

  @override
  String notificationReusedOnlyBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Found $count reused passwords',
      one: 'Found $count reused password',
    );
    return '$_temp0';
  }

  @override
  String notificationWeakReusedBody(int weak, int reused) {
    return 'Weak passwords: $weak, reused: $reused';
  }

  @override
  String get notificationMasterPasswordTitle => 'Master password';

  @override
  String notificationMasterPasswordAgeBody(int days) {
    return 'Master password has been in use for $days days. Changing it is recommended';
  }

  @override
  String get notificationMasterPasswordWeakBody =>
      'Master password is too weak. Changing it is recommended';

  @override
  String get notificationPairingTitle => 'Pairing request';

  @override
  String notificationPairingBody(String device) {
    return 'Device $device requested pairing';
  }

  @override
  String get notificationLegacyTitle => 'Emergency access';

  @override
  String notificationLegacyInactivePart(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'You have not signed in for $days days',
      one: 'You have not signed in for $days day',
    );
    return '$_temp0';
  }

  @override
  String notificationLegacyWarningPart(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Emergency access activates in $days days',
      one: 'Emergency access activates in $days day',
    );
    return '$_temp0';
  }

  @override
  String get notificationLegacyActivatedPart =>
      'Emergency access mode is activated';

  @override
  String notificationSyncPushed(int count) {
    return 'sent $count';
  }

  @override
  String notificationSyncImported(int count) {
    return 'imported $count';
  }

  @override
  String notificationSyncUpdated(int count) {
    return 'updated $count';
  }

  @override
  String notificationSyncDeleted(int count) {
    return 'deleted $count';
  }

  @override
  String notificationSyncConflicts(int count) {
    return 'conflicts $count';
  }

  @override
  String get notificationCloudBackupTitle => 'Backup';

  @override
  String notificationCloudBackupBody(int days) {
    return 'Cloud backup has not been created for $days days. Creating a backup is recommended';
  }

  @override
  String get notificationsOpenSettings => 'Open settings';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsSubtitle =>
      'Categories, types, intervals and quiet hours';

  @override
  String get notificationsGeneralSection => 'General';

  @override
  String get notificationsEnabled => 'Notifications';

  @override
  String get notificationsCategorySecurity => 'Security';

  @override
  String get notificationsCategorySecurityHint => 'Breached and weak passwords';

  @override
  String get notificationsCategorySync => 'Synchronization';

  @override
  String get notificationsCategorySyncHint =>
      'Pairing requests and sync results';

  @override
  String get notificationsCategoryReminders => 'Reminders';

  @override
  String get notificationsCategoryRemindersHint =>
      'Master password, backup, emergency access';

  @override
  String get notificationsTypesSecurity => 'Security — types';

  @override
  String get notificationsTypesSync => 'Synchronization — types';

  @override
  String get notificationsTypesReminders => 'Reminders — types';

  @override
  String get notificationTypeHibp => 'Breaches found (HIBP)';

  @override
  String get notificationTypeHibpHint =>
      'Also marks affected entries in the list';

  @override
  String get notificationTypeWeakReused => 'Weak and reused passwords';

  @override
  String get notificationTypeWeakReusedHint => 'Summary of the scheduled check';

  @override
  String get notificationTypeMasterPassword =>
      'Master password change reminder';

  @override
  String get notificationTypeMasterPasswordHint =>
      'Age takes priority over weakness';

  @override
  String get notificationTypePairing => 'Pairing request';

  @override
  String get notificationTypePairingHint =>
      'Only when the app is in the background';

  @override
  String get notificationTypeLegacyWarning => 'Emergency access is approaching';

  @override
  String get notificationTypeLegacyWarningHint =>
      '3 days before activation, ignores quiet hours';

  @override
  String get notificationTypeLegacyActivation => 'Emergency access activated';

  @override
  String get notificationTypeLegacyActivationHint =>
      'Critical, ignores quiet hours';

  @override
  String get notificationTypeSyncCompleted => 'Synchronization completed';

  @override
  String get notificationTypeSyncCompletedHint =>
      'Only real changes, only in the background';

  @override
  String get notificationTypeCloudBackup => 'Cloud backup reminder';

  @override
  String get notificationTypeCloudBackupHint =>
      'Only when a backup folder is selected';

  @override
  String get notificationsPeriodsSection => 'Check intervals';

  @override
  String get notificationsHibpInterval => 'Breach check (HIBP)';

  @override
  String get notificationsHibpIntervalHint =>
      'Runs only while the vault is unlocked';

  @override
  String get notificationsWeakReusedInterval => 'Weak and reused passwords';

  @override
  String get notificationsMasterReminderPeriod => 'Master password reminder';

  @override
  String get notificationsCloudBackupPeriod => 'Cloud backup reminder';

  @override
  String get notificationsIntervalOff => 'Off';

  @override
  String notificationsEveryHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Every $hours hours',
      one: 'Every hour',
    );
    return '$_temp0';
  }

  @override
  String notificationsEveryDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Every $days days',
      one: 'Every day',
    );
    return '$_temp0';
  }

  @override
  String get notificationsQuietHoursSection => 'Quiet hours';

  @override
  String get notificationsQuietHours => 'Quiet hours';

  @override
  String get notificationsQuietHoursHint =>
      'Regular notifications are suppressed in this interval';

  @override
  String get notificationsQuietHoursStart => 'Start';

  @override
  String get notificationsQuietHoursEnd => 'End';

  @override
  String get notificationsQuietHoursCriticalHint =>
      'Does not affect critical notifications: emergency access warning and activation';

  @override
  String get notificationsChecksSection => 'Manual checks';

  @override
  String get notificationsRunHibp => 'Check for breaches';

  @override
  String get notificationsRunWeakReused => 'Check weak and reused passwords';

  @override
  String get notificationsRunReminders => 'Check reminders';

  @override
  String get notificationsChecksHint =>
      'Breach and password checks require an unlocked vault';

  @override
  String get notificationsCheckDone => 'Check completed';

  @override
  String get notificationsCheckFailed => 'Check failed';

  @override
  String get notificationsUnlockRequired => 'Unlock the vault first';

  @override
  String get passwordLeakedBadge => 'Found in a breach';

  @override
  String get passwordLeakedWarningTitle => 'Password found in breaches';

  @override
  String get passwordLeakedWarningMessage =>
      'This password appears in known breach databases. Changing it is recommended.';

  @override
  String get passwordLeakedWarningAction => 'Change';

  @override
  String get vaultSearchHint => 'Search entries';

  @override
  String get vaultSearchClear => 'Clear search';

  @override
  String get vaultFiltersTitle => 'Filters';

  @override
  String get vaultFiltersApply => 'Apply';

  @override
  String get vaultFiltersReset => 'Reset';

  @override
  String get vaultFilterSort => 'Sort';

  @override
  String get vaultFilterSortName => 'By name';

  @override
  String get vaultFilterSortUpdated => 'By last modified';

  @override
  String get vaultFilterSortStrength => 'By strength';

  @override
  String get vaultFilterTags => 'Tags';

  @override
  String get vaultFilterFavorites => 'Favorites only';

  @override
  String get vaultFilterStrength => 'Password strength';

  @override
  String get vaultFilterStrengthAll => 'Any';

  @override
  String get vaultFilterStrengthWeak => 'Weak';

  @override
  String get vaultFilterStrengthMedium => 'Medium';

  @override
  String get vaultFilterStrengthStrong => 'Strong';

  @override
  String get vaultFilterTotp => 'Two-factor code';

  @override
  String get vaultFilterTotpAny => 'All';

  @override
  String get vaultFilterTotpWith => 'With code';

  @override
  String get vaultFilterTotpWithout => 'Without code';

  @override
  String get vaultFilterDate => 'Date range';

  @override
  String get vaultFilterDateCreated => 'Created date';

  @override
  String get vaultFilterDateUpdated => 'Modified date';

  @override
  String get vaultFilterDateAny => 'No range set';

  @override
  String get vaultFilterDatePick => 'Select';

  @override
  String get vaultFilterDateClear => 'Clear range';

  @override
  String get vaultFilterDateRangeTitle => 'Select date range';

  @override
  String get vaultFilterDateRangeSave => 'Done';

  @override
  String get vaultFilterDateFrom => 'Start';

  @override
  String get vaultFilterDateTo => 'End';

  @override
  String get vaultFilterBank => 'Bank';

  @override
  String get vaultFilterIssuer => 'Issuer';

  @override
  String get vaultFilterAlgorithm => 'Algorithm';

  @override
  String get vaultFilterLength => 'Note length';

  @override
  String get vaultFilterContacts => 'Contacts';

  @override
  String get vaultFilterOptions => 'Options';

  @override
  String get recoveryKitDownloadButton => 'Download Recovery Kit (PDF)';

  @override
  String get recoveryKitWarningTitle => 'File contains secrets';

  @override
  String get recoveryKitWarningMessage =>
      'The PDF will contain your recovery phrase and secret shares in plain text. Store it separately from this device and never share it with anyone. Safer: print it and keep it in a safe.';

  @override
  String get recoveryKitSaved => 'Recovery Kit saved';

  @override
  String get recoveryKitFailed => 'Failed to create Recovery Kit';

  @override
  String get recoveryKitPdfTitle => 'SafeBox — Recovery Kit';

  @override
  String recoveryKitPdfVersion(String version) {
    return 'Version $version';
  }

  @override
  String recoveryKitPdfDevice(String device) {
    return 'Device: $device';
  }

  @override
  String recoveryKitPdfDate(String date) {
    return 'Created: $date';
  }

  @override
  String get recoveryKitPdfInstructionsTitle => 'How to restore access';

  @override
  String get recoveryKitPdfMnemonicInstruction =>
      'Option 1 — recovery phrase: on the login screen choose \"Forgot password\", enter all words in order and set a new master password.';

  @override
  String recoveryKitPdfSssInstruction(int threshold, int total) {
    return 'Option 2 — secret shares (Digital Legacy): collect at least $threshold of $total shares, open Emergency recovery, scan or enter them and set a new master password.';
  }

  @override
  String recoveryKitPdfMnemonicTitle(int count) {
    return 'Recovery phrase ($count words)';
  }

  @override
  String recoveryKitPdfSharesTitle(int threshold, int total) {
    return 'Secret shares: $total total, $threshold required';
  }

  @override
  String recoveryKitPdfShareLabel(int index, int total) {
    return 'Share $index of $total';
  }

  @override
  String get recoveryKitPdfScanHint =>
      'Scan the QR code or enter the value below manually.';

  @override
  String get recoveryKitPdfWarning =>
      'Store this file separately from your device. Do not give it to third parties. Safer: print it and keep it in a safe.';

  @override
  String get settingsWindowsHello => 'Sign in with Windows Hello';

  @override
  String get settingsWindowsHelloHint =>
      'Unlock SafeBox via Windows Hello (PIN or biometrics)';

  @override
  String get loginWithWindowsHello => 'Sign in with Windows Hello';

  @override
  String get windowsHelloPromptEnable =>
      'Confirm Windows Hello to enable sign-in';

  @override
  String get windowsHelloPromptUnlock => 'Unlock SafeBox with Windows Hello';

  @override
  String get notificationsPermissionDenied =>
      'Permission not granted. Enable notifications in system settings: Apps → SafeBox → Notifications.';

  @override
  String get notificationsEnabledHint => 'Breaches, sync and reminders.';

  @override
  String get navPanelOrderHint =>
      'Drag sections by the handle to reorder them.';

  @override
  String get navPanelAvailableSections => 'Available sections';

  @override
  String get navPanelDragHandle => 'Reorder section';

  @override
  String get accessibilityAutofillEnable => 'Accessibility autofill';

  @override
  String get accessibilityAutofillEnableHint =>
      'Floating SafeBox icon over password fields in other apps. Works where system autofill is not available.';

  @override
  String get accessibilityAutofillStatusTitle => 'Service status';

  @override
  String get accessibilityAutofillStatusEnabled => 'Enabled in system settings';

  @override
  String get accessibilityAutofillStatusDisabled =>
      'Disabled. Turn on SafeBox in accessibility settings.';

  @override
  String get accessibilityAutofillStatusError =>
      'Could not read service status. Tap to retry.';

  @override
  String get accessibilityAutofillOpenSettings => 'Open accessibility settings';

  @override
  String get accessibilityAutofillDescription =>
      'Android requires the accessibility permission for the floating icon. SafeBox only detects focused input fields and fills credentials after you pick an entry. It never records your input.';

  @override
  String get accessibilityAutofillToggleError => 'Could not save the setting';

  @override
  String get settingsClipboardSection => 'Clipboard';

  @override
  String get clipboardClearEnabled => 'Clear clipboard after copy';

  @override
  String get clipboardClearEnabledHint => 'Automatically wipe sensitive values';

  @override
  String get clipboardClearSeconds => 'Clear after';

  @override
  String clipboardSecondsFmt(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds seconds',
      one: '1 second',
    );
    return '$_temp0';
  }

  @override
  String get clipboardClearMode => 'Clear mode';

  @override
  String get clipboardModeSafe => 'Safe';

  @override
  String get clipboardModeAggressive => 'Aggressive';

  @override
  String get clipboardModeSafeDesc =>
      'Verify the copied value hasn\'t changed before clearing (skipped in background on Android 10+ and on Wayland)';

  @override
  String get clipboardModeAggressiveDesc =>
      'Always clear the clipboard after the timer (may erase values copied by other apps)';

  @override
  String get clipboardWaylandWarning => 'Wayland session detected';

  @override
  String get clipboardWaylandWarningHint =>
      'Only values copied by this app will be cleared; new copies from other apps cannot be detected';

  @override
  String clipboardCopiedSensitive(int seconds) {
    return 'Copied. Clipboard will be cleared in ${seconds}s';
  }

  @override
  String get loginWithFace => 'Sign in with Face Unlock';

  @override
  String get loginWithFingerprint => 'Sign in with fingerprint';

  @override
  String get loginWithBiometricsGeneric => 'Sign in with biometrics';

  @override
  String get settingsFaceUnlock => 'Face Unlock';

  @override
  String get settingsFingerprint => 'Fingerprint unlock';

  @override
  String get settingsBiometricsGeneric => 'Biometric unlock';

  @override
  String get otpLinkConfirmTitle => 'Add OTP account from link?';

  @override
  String get otpLinkAlreadyExists => 'This OTP account already exists';

  @override
  String get otpFieldType => 'Type';

  @override
  String get otpTypeTotp => 'Time-based (TOTP)';

  @override
  String get otpTypeHotp => 'Counter-based (HOTP)';

  @override
  String get otpFieldCounter => 'Counter';

  @override
  String get otpNextCode => 'Next code';

  @override
  String get settingsPrivacyCover => 'Hide content when switching apps';

  @override
  String get settingsPrivacyCoverHint =>
      'Show a privacy screen instead of your data in the app switcher and when the window loses focus';

  @override
  String get privacyCoverHidden => 'Content hidden';

  @override
  String get securityPresetSection => 'Quick security setup';

  @override
  String get securityPresetSectionHint =>
      'Ready-made protection profiles. Changing individual settings manually switches the level to Custom.';

  @override
  String get securityPresetWeak => 'Weak';

  @override
  String get securityPresetMedium => 'Medium';

  @override
  String get securityPresetStrong => 'Strong';

  @override
  String get securityPresetCustom => 'Custom';

  @override
  String get securityPresetWeakHint => 'Minimal restrictions';

  @override
  String get securityPresetMediumHint => 'Balance of security and convenience';

  @override
  String get securityPresetStrongHint => 'Maximum protection';

  @override
  String securityPresetCurrent(String preset) {
    return 'Current level: $preset';
  }

  @override
  String securityPresetConfirmTitle(String preset) {
    return 'Apply the \"$preset\" preset?';
  }

  @override
  String get securityPresetConfirmHint => 'The following settings will change:';

  @override
  String get securityPresetNoChanges => 'Settings already match this preset.';

  @override
  String get securityPresetApply => 'Apply';

  @override
  String securityPresetApplied(String preset) {
    return 'Preset \"$preset\" applied';
  }

  @override
  String get securityPresetApplyError => 'Failed to apply the preset';

  @override
  String get securityPresetBiometricsOffer =>
      'You will be offered to enable biometrics after applying.';

  @override
  String get securityPresetBiometricsRemoveHint =>
      'The stored biometric password will be removed.';

  @override
  String get securityPresetFieldAutoLock => 'Auto-lock';

  @override
  String get securityPresetFieldBiometrics => 'Biometrics';

  @override
  String get securityPresetFieldScreenshot => 'Screenshot protection';

  @override
  String get securityPresetFieldPrivacyCover => 'Privacy cover';

  @override
  String get securityPresetFieldClipboard => 'Clipboard clearing';

  @override
  String get securityPresetFieldCrossDevice => 'Cross-device autofill';

  @override
  String get securityPresetFieldCrossDeviceConfirmation =>
      'Autofill confirmation';

  @override
  String get securityPresetFieldCrossDeviceBackground =>
      'Background autofill receiver';

  @override
  String get securityPresetFieldNotifications => 'Notifications';

  @override
  String get securityPresetFieldWeakReused => 'Weak password reminders';

  @override
  String get securityPresetOn => 'On';

  @override
  String get securityPresetOff => 'Off';

  @override
  String get securityPresetNever => 'Never';

  @override
  String securityPresetMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String securityPresetSeconds(int seconds) {
    return '$seconds s';
  }

  @override
  String get securityPresetNotificationsAll => 'On (all categories)';

  @override
  String get settingsAdvancedSection => 'Advanced settings';

  @override
  String get settingsShowAdvanced => 'Show advanced settings';

  @override
  String get settingsShowAdvancedHint =>
      'Notifications, clipboard, autofill, hotkeys, device and more';

  @override
  String get screenshotProtectionRestartTitle => 'Restart required';

  @override
  String get screenshotProtectionRestartMessage =>
      'The screenshot protection change will take effect after the app restarts.';

  @override
  String get screenshotProtectionRestartNow => 'Restart';

  @override
  String get screenshotProtectionRestartLater => 'Later';

  @override
  String get screenshotProtectionUnsupported =>
      'Screenshot protection is not supported on this platform.';

  @override
  String get screenshotProtectionApplyError =>
      'Failed to apply screenshot protection.';
}
