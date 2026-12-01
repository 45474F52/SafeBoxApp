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
    return 'At least $count are needed for recovery';
  }

  @override
  String emergencyShareItem(int index) {
    return 'Emergency Share $index';
  }

  @override
  String get shareSuggestions =>
      'Give to family member (home safe), Store with lawyer/notary, Bank safe deposit box, Give to close friend, Personal backup safe, Work colleague (HR), Digital vault backup, Relatives in other city, Accountant/advisor';

  @override
  String storeInSecureLocation(int index) {
    return 'Store in secure location $index';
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
  String get backupTitle => 'SafeBox Backup';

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
  String get emergencyAccessSetup => 'Emergency access setup';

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
  String get recoveryPhraseHint => 'Enter 12 words separated by spaces...';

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
}
