// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get language => 'Русский';

  @override
  String get appName => 'SafeBox';

  @override
  String get unknown => 'Неизвестно';

  @override
  String get login => 'Логин';

  @override
  String get password => 'Пароль';

  @override
  String get description => 'Описание';

  @override
  String get save => 'Сохранить';

  @override
  String get cancel => 'Отмена';

  @override
  String get apply => 'Применить';

  @override
  String get error => 'Ошибка';

  @override
  String get delete => 'Удалить';

  @override
  String get deleted => 'Удалено';

  @override
  String get close => 'Закрыть';

  @override
  String get search => 'Поиск';

  @override
  String get copy => 'Скопировать';

  @override
  String get clear => 'Очистить';

  @override
  String get add => 'Добавить';

  @override
  String get edit => 'Редактировать';

  @override
  String get discover => 'Обнаружить';

  @override
  String get stop => 'Стоп';

  @override
  String get checkAll => 'Выбрать все';

  @override
  String get uncheckAll => 'Отменить выбор';

  @override
  String get yes => 'Да';

  @override
  String get no => 'Нет';

  @override
  String get refresh => 'Обновить';

  @override
  String get restore => 'Восстановить';

  @override
  String get rollback => 'Откатить';

  @override
  String get share => 'Поделиться';

  @override
  String get disable => 'Отключить';

  @override
  String get confirm => 'Подтвердить';

  @override
  String get commonContinue => 'Продолжить';

  @override
  String get commonDone => 'Готово';

  @override
  String get selection => 'Выбор';

  @override
  String selectedCount(int count) {
    return 'Выбрано: $count';
  }

  @override
  String get minutesPrefix => 'мин.';

  @override
  String get secondsPrefix => 'сек.';

  @override
  String get piecesPrefix => 'шт.';

  @override
  String errorMsg(String message) {
    return 'Ошибка: $message';
  }

  @override
  String get enterValue => 'Введите значение';

  @override
  String notInCaseError(String state) {
    return 'Состояние \"$state\" не поддерживается';
  }

  @override
  String get loginTitle => 'Введите мастер-пароль';

  @override
  String get loginLabel => 'Мастер-пароль';

  @override
  String get signIn => 'Войти';

  @override
  String get authReasonText => 'Вход в SafeBox';

  @override
  String get appInfo =>
      'SafeBox — безопасное хранилище для ваших конфиденциальных данных: паролей, банковских реквизитов, личных заметок и другой чувствительной информации. Приложение использует надёжное шифрование, гарантируя, что ваши данные останутся недоступными для посторонних. Вся информация хранится локально на вашем устройстве — без передачи на внешние серверы. Доступ к содержимому защищён мастер‑паролем либо биометрической аутентификацией (отпечатком пальца или распознаванием лица). SafeBox обеспечивает максимальную приватность: вы полностью контролируете свои данные, а их безопасность подкреплена современными криптографическими технологиями.';

  @override
  String get privacyPolicy =>
      'SafeBox не собирает и не передаёт третьим лицам ваши персональные или конфиденциальные данные. Вся информация хранится исключительно на вашем устройстве и шифруется с использованием современных криптографических алгоритмов. Доступ к данным возможен только после ввода мастер‑пароля или прохождения биометрической проверки. Удаление приложения приводит к безвозвратному удалению всех хранящихся в нём данных. О любых изменениях в политике конфиденциальности мы уведомим вас непосредственно в приложении.';

  @override
  String get cannotCheckAuthException =>
      'Устройство не поддерживает проверку биометрии';

  @override
  String get biometricsNotSupportedInDeviceException =>
      'Устройство не поддерживает переключение на учётные данные';

  @override
  String get chekcBiometricsNotSetsException =>
      'Проверка биометрии не настроена на устройстве';

  @override
  String get attempsErrorMessage => 'Слишком много неудачных попыток';

  @override
  String get notAuthenticatedMessage => 'Не удалось подтвердить личность';

  @override
  String lockoutMessage(String message) {
    return 'Доступ заблокирован на $message';
  }

  @override
  String get invalidPasswordError => 'Неверный мастер-пароль';

  @override
  String get enterPasswordMsg => 'Введите мастер-пароль для доступа к данным';

  @override
  String get createPasswordMsg => 'Придумайте мастер-пароль. Не забудьте его!';

  @override
  String get biometricsPluginNotSupportedWarning => 'Биометрия недоступна';

  @override
  String get disabledWidgetBiometricsText => 'Не поддерживается';

  @override
  String get disabledWidgetBiometricsInfo =>
      'Аутентификация в приложении по биометрии не поддерживается операционной системой.';

  @override
  String get loadingMsg => 'Загрузка...';

  @override
  String get initMsg => 'Инициализация...';

  @override
  String get initError => 'Ошибка инициализации';

  @override
  String get passwordsTab => 'Пароли';

  @override
  String get bankCardsTab => 'Карты';

  @override
  String get generatorTab => 'Генератор';

  @override
  String get settingsTab => 'Настройки';

  @override
  String get othersCategory => 'Другие';

  @override
  String get removeQuestion => 'Удалить?';

  @override
  String removePasswordQuestion(String url) {
    return 'Удалить пароль для $url?';
  }

  @override
  String removeBankCardQuestion(String number) {
    return 'Удалить карту $number?';
  }

  @override
  String get cardNumber => 'Номер карты';

  @override
  String get expirationDate => 'Срок действия';

  @override
  String get ownerName => 'Имя владельца';

  @override
  String get cardName => 'Название';

  @override
  String get cardDescription => 'Описание';

  @override
  String get filters => 'Фильтры';

  @override
  String get showAll => 'Показать все';

  @override
  String get enterSearchQuery => 'Введите поисковый запрос';

  @override
  String get passwordCopied => 'Пароль скопирован';

  @override
  String get generatorTabTitle => 'Генератор паролей';

  @override
  String get passwordLength => 'Длина пароля:';

  @override
  String get uppercase => 'Заглавные';

  @override
  String get lowercase => 'Строчные';

  @override
  String get numbers => 'Цифры';

  @override
  String get symbols => 'Сиволы';

  @override
  String get excludeAmbigious => 'Исключить похожие (0,O,l,1)';

  @override
  String get generate => 'Сгенерировать';

  @override
  String get generatedPassword => 'Сгенерированный пароль:';

  @override
  String get passphraseGenTitle => 'Генератор парольных фраз';

  @override
  String get passphraseCopied => 'Парольная фраза скопирована';

  @override
  String get wordsCount => 'Количество слов:';

  @override
  String get addYourWord => 'Добавьте своё слово';

  @override
  String get yourWords => 'Ваши слова:';

  @override
  String get passphraseDelimiter => 'Разделитель';

  @override
  String get generatedPassphrase => 'Сгенерированная парольная фраза:';

  @override
  String get appSettingsTitle => 'Настройки приложения';

  @override
  String get safety => 'Безопасность';

  @override
  String get biometrics => 'Биометрия';

  @override
  String get biometricsUnlock => 'Разблокировка по лицу или отпечатку';

  @override
  String get autolock => 'Автоблокировка';

  @override
  String get idleBlock => 'Блокировать приложение при бездействии';

  @override
  String get timeBeforeBlocking => 'Время до блокировки';

  @override
  String get lockSession => 'Блокировать сессию';

  @override
  String get lockSessionDescription =>
      'Блокировать сессию сразу при сворачивании приложения';

  @override
  String get storage => 'Хранилище';

  @override
  String get synchronization => 'Синхронизация';

  @override
  String get forceSync => 'Принудительно синхронизировать пароли';

  @override
  String get exportImport => 'Экспорт/Импорт';

  @override
  String get clearData => 'Очистить данные';

  @override
  String get aboutApp => 'О приложении';

  @override
  String get version => 'Версия';

  @override
  String get developer => 'Разработчик';

  @override
  String get license => 'Лицензия';

  @override
  String get clearAllQuestion => 'Очистить всё?';

  @override
  String get clearAllQuestionDescription =>
      'Все сохранённые данные будут безвозвратно удалены. Вы уверены?';

  @override
  String get allDataCleared => 'Все данные очищены';

  @override
  String get enterPassword => 'Введите пароль';

  @override
  String get showPassword => 'Показать пароль';

  @override
  String get hidePassword => 'Скрыть пароль';

  @override
  String get emptyFieldError => 'Поле пустое';

  @override
  String get addTag => 'Добавить тег';

  @override
  String get loginIsRequiredError => 'Логин обязателен';

  @override
  String get fileSaved => 'Файл успешно сохранён';

  @override
  String get selectFileForImport => 'Выберите файл для импорта';

  @override
  String get dataImported => 'Данные успешно импортированы';

  @override
  String get exportPasswords => 'Экспортировать пароли';

  @override
  String get importPasswords => 'Импортировать пароли';

  @override
  String selectedFileMessage(String file) {
    return 'Выбран файл: $file';
  }

  @override
  String get securityStatsTitle => 'Статистика безопасности паролей';

  @override
  String get noDataError => 'Нет данных';

  @override
  String statsSummaryMessage(int totalCount, int weakCount) {
    return 'Проанализировано паролей $totalCount\nНенадёжных паролей: $weakCount';
  }

  @override
  String get tipsLength => 'Увеличьте длину пароля (минимум 8–12 символов)';

  @override
  String get tipsUppercase => 'Добавьте заглавные буквы (A–Z)';

  @override
  String get tipsLowercase => 'Добавьте строчные буквы (a–z)';

  @override
  String get tipsNumbers => 'Используйте хотя бы одну цифру (0–9)';

  @override
  String get tipsSpecialSymbols =>
      'Добавьте спецсимволы (например, !, #, \$, %)';

  @override
  String get tipsCommonPatterns =>
      'Избегайте простых комбинаций (12345, qwerty, password)';

  @override
  String get tipsNotVeryStrong =>
      'Пароль хороший, но чем он длиннее, тем сложнее его взломать';

  @override
  String get veryWeakLevelText =>
      'Крайне ненадёжный пароль.\nНужно увеличить длину и добавить спецсимволы';

  @override
  String get weakLevelText =>
      'Слабый пароль.\nДобавьте спецсимволы и буквы в разных регистрах';

  @override
  String get moderateLevelText =>
      'Средняя надёжность.\nРекомендуется увеличить длину до 16+ символов';

  @override
  String get strongLevelText => 'Надёжный пароль.\nСодержит все типы символов';

  @override
  String get veryStrongLevelText =>
      'Отличный пароль!\nСоответствует всем требованиям безопасности';

  @override
  String get discoverDevices => 'Поиск устройств';

  @override
  String get searchMsg => 'Поиск...';

  @override
  String discoveredCountMessage(int count) {
    return 'Найдено устройств: $count';
  }

  @override
  String get devicesNotFoundMsg => 'Устройства не обнаружены';

  @override
  String startSyncWith(String device) {
    return 'Начать синхронизацию с $device';
  }

  @override
  String get passwordsSynchronized => 'Пароли синхронизированы';

  @override
  String get selectLeastOneCharError => 'Выберите хотя бы один тип символов';

  @override
  String get personalizationSettings => 'Персонализация';

  @override
  String get languageSettings => 'Язык приложения';

  @override
  String get themeSettings => 'Тема приложения';

  @override
  String get themeSystem => 'Системная';

  @override
  String get themeLight => 'Светлая';

  @override
  String get themeDark => 'Тёмная';

  @override
  String savedToMessage(String path) {
    return 'Файл сохранён в $path';
  }

  @override
  String get syncConfirmDialogTitle => 'Запрос на синхронизацию';

  @override
  String get syncConfirmDialogQuestion =>
      'Выполнить двустороннюю синхронизацию?';

  @override
  String syncConfirmDialogTimer(int time, String prefix) {
    return 'Осталось времени: $time $prefix';
  }

  @override
  String get syncConfirmDialogCancel => 'Только отправить';

  @override
  String get syncConfirmDialogAccept => 'Двусторонняя синхронизация';

  @override
  String get notificationsSettingsTitle => 'Уведомления';

  @override
  String get notificationsSettingsEnable => 'Включить уведомления';

  @override
  String get notificationTitle => 'Обновите пароли';

  @override
  String get notificationMessage => 'Проверьте свои пароли, чтобы обновить их';

  @override
  String get notificationChannelDescription => 'Канал уведомлений SafeBox';

  @override
  String get inAppNotificationMessage => 'Нужно обновить пароли';

  @override
  String get backgroundSyncSettingTitle => 'Фоновая синхронизация';

  @override
  String get backgroundSyncSettingSubtitle => 'Вкл/Выкл фоновую синхронизацию';

  @override
  String get syncPeriodSettingTitle => 'Период синхронизации';

  @override
  String get periodSettingLabel => 'Период';

  @override
  String get periodSettingEmptyValueError => 'Введите значение';

  @override
  String periodSettingInvalidValueError(
    String type,
    int number,
    int min,
    int max,
  ) {
    return 'Период $type не может быть $number (должен быть от $min до $max)';
  }

  @override
  String get periodMs => 'мс.';

  @override
  String get periodSec => 'сек.';

  @override
  String get periodMin => 'мин.';

  @override
  String get periodH => 'ч.';

  @override
  String get periodD => 'д.';

  @override
  String get exportSuccess => 'Данные успешно экспортированы!';

  @override
  String get shareFile => 'Поделиться файлом';

  @override
  String get selectDir => 'Выбрать директорию';

  @override
  String get exportData => 'Экспортировать данные';

  @override
  String get importData => 'Импортировать данные';

  @override
  String get removeAfterImport => 'Удалить файл после импорта';

  @override
  String get removeTempFile => 'Удалить временный файл';

  @override
  String get conflictsSimilarError => 'Много конфликтов по одной записи';

  @override
  String get conflictsResolutionTitle => 'Разрешение конфликтов';

  @override
  String get conflictsResolutionCurrent => 'Старый';

  @override
  String get conflictsResolutionImported => 'Новый';

  @override
  String get importResultEmpty => 'Пустой файл';

  @override
  String get importResultNoPassword => 'Не удалось найти пароль';

  @override
  String get importResultSuccess => 'Данные успешно импортированы!';

  @override
  String importResultError(String err) {
    return 'Ошибка при импортировании: $err';
  }

  @override
  String get resolutionRefuseBoth => 'Удалить оба';

  @override
  String get resolutionKeepOld => 'Оставить старый';

  @override
  String get resolutionAcceptNew => 'Принять новый';

  @override
  String syncRequestNotify(int seconds) {
    return 'Запрос на синхронизацию ($seconds сек.)';
  }

  @override
  String updatePasswordError(String id) {
    return 'Ошибка обновления пароля: элемент с id = \"$id\" не найден в репозитории';
  }

  @override
  String get noItemsFound => 'Элементы не найдены';

  @override
  String domainPasswordsEmptyError(String domain) {
    return 'Пароли для $domain не найдены';
  }

  @override
  String get invalidDataError => 'Ошибка: Неверные данные';

  @override
  String get notAllowedMsg => 'Не разрешено';

  @override
  String get selectFileToAllow => 'Выберите файл, чтобы разрешить';

  @override
  String ivalidFileFormatError(String formats) {
    return 'Неверный формат файла. Разрешены: $formats';
  }

  @override
  String get dragDropTooltip => 'Перетащите файл или нажмите для выбора';

  @override
  String get pickFileForImport => 'Выберите файл для импорта';

  @override
  String get qrCode => 'QR-код';

  @override
  String get qrSemantics => 'SafeBox QR-код снхронизации';

  @override
  String get scanSomeoneElseQr => 'Сканировать чужой QR-код';

  @override
  String get qrScanning => 'Сканирование QR-кода';

  @override
  String get qrScanningNotSupported => 'Сканирование QR-кода не поддерживается';

  @override
  String get undoDeletionQuestion => 'Отменить удаление?';

  @override
  String get selectDeleted => 'Выбрать удалённые';

  @override
  String myIP(String ip) {
    return 'Мой IP: $ip';
  }

  @override
  String lastIp(String ip) {
    return 'Последний IP: $ip';
  }

  @override
  String get favoriteDevices => 'Избранные устройства';

  @override
  String get removeFromFavQuestion => 'Удалить из избранного?';

  @override
  String get updateStatuses => 'Обновить статусы';

  @override
  String get emptyList => 'Список пуст';

  @override
  String get favDevTip =>
      'Найдите устройство в локальной сети или отсканируйте его QR-код, чтобы добавить его в избранное для быстрого доступа.';

  @override
  String handleConnectingTitle(String device) {
    return 'Подключение к $device...';
  }

  @override
  String get discoverTargetDeviceTitle =>
      'Адрес устройства изменился. Выполняю поиск по локальной сети...';

  @override
  String get deviceNotFoundMsg => 'Устройство не найдено :с';

  @override
  String get authExAuthInProgress => 'Авторизация уже идет, подождите секунду';

  @override
  String get authExUiUnavailable =>
      'Не удалось открыть окно входа. Пожалуйста, попробуйте еще раз';

  @override
  String get authExUserCanceled => 'Вы отменили вход по биометрии';

  @override
  String get authExTimeout =>
      'Время ожидания вышло. Попробуйте приложить палец снова';

  @override
  String get authExSystemCanceled =>
      'Вход прерван системой. Возможно, вы свернули приложение';

  @override
  String get authExNoCredentialsSet =>
      'В настройках телефона не установлен пароль или PIN-код';

  @override
  String get authExNoBiometricsEnrolled =>
      'В системе не зарегистрированы отпечатки пальцев или лицо';

  @override
  String get authExNoBiometricHardware =>
      'Ваше устройство не поддерживает вход по отпечатку или лицу';

  @override
  String get authExBiometricHardwareTemporarilyUnavailable =>
      'Датчик временно недоступен. Попробуйте еще раз через мгновение';

  @override
  String get authExTemporaryLockout =>
      'Слишком много неудачных попыток. Подождите немного и попробуйте снова';

  @override
  String get authExBiometricLockout =>
      'Биометрия заблокирована из-за частых ошибок. Введите PIN-код устройства, чтобы разблокировать её';

  @override
  String get authExUserRequestedFallback =>
      'Использование основного пароля вместо биометрии';

  @override
  String get authExDeviceError =>
      'Произошла ошибка устройства. Попробуйте зайти по паролю';

  @override
  String get authExUnknownError =>
      'Что-то пошло не так. Пожалуйста, попробуйте войти по паролю';

  @override
  String get androidAuthMsgBiometricHint => 'Приложите палец к датчику';

  @override
  String get androidAuthMsgBiometricNotRecognized =>
      'Отпечаток не распознан. Попробуйте еще раз';

  @override
  String get androidAuthMsgBiometricRequiredTitle =>
      'Требуется биометрическое подтверждение';

  @override
  String get androidAuthMsgBiometricSuccess => 'Личность подтверждена';

  @override
  String get androidAuthMsgCancelButton => 'Отмена';

  @override
  String get androidAuthMsgDeviceCredentialsRequiredTitle =>
      'Требуется PIN-код или пароль устройства';

  @override
  String get androidAuthMsgDeviceCredentialsSetupDescription =>
      'Пожалуйста, настройте защиту в параметрах телефона';

  @override
  String get androidAuthMsgGoToSettingsButton => 'Настройки';

  @override
  String get androidAuthMsgGoToSettingsDescription =>
      'Биометрия не настроена на вашем устройстве. Откройте настройки, чтобы добавить её';

  @override
  String get androidAuthMsgSignInTitle => 'Пройдите биометрию';

  @override
  String get emptyListPasswordsTip =>
      'Создайте новый пароль, импортируйте базу или синхронизируйтесь с другим устройством в сети, чтобы начать работу';

  @override
  String get emptyListBankCardsTip =>
      'Ваш кошелек пока пуст — добавьте свою первую банковскую карту, нажав на кнопку создания';

  @override
  String get emptyListDevicesTip =>
      'Убедитесь, что устройства подключены к той же сети, и нажмите кнопку обнаружения ещё раз для обновления списка';

  @override
  String get emptyListForExportTip => 'Нет ни одного пароля для экспорта';

  @override
  String syncStartedMessage(String device) {
    return 'Синхронизация с устройством $device начата';
  }

  @override
  String deviceEditorTitle(String device) {
    return 'Редактор устройства $device';
  }

  @override
  String get deviceEditorNameHint => 'Название устройства...';

  @override
  String get selectSyncType => 'Выберите тип синхронизации';

  @override
  String syncTimeLeftMessage(String sec) {
    return 'Осталось $sec сек.';
  }

  @override
  String get syncTypeCancel => 'Отменить';

  @override
  String get syncTypeSend => 'Отправить';

  @override
  String get syncTypeTwoWay => 'Двусторонняя';

  @override
  String get twoFATitle => 'Двухфакторная аутентификация';

  @override
  String get twoFASubtitle =>
      'TOTP-коды (одноразовые пароли, устанавливаемые на основе времени)';

  @override
  String get secureKeyboardTitle => 'Защищенная клавиатура';

  @override
  String get secureKeyboardSubtitle =>
      'Использовать защищённую клавиатуру вместо обычной для ввода мастер-пароля';

  @override
  String get changingHistoryTitle => 'История изменения';

  @override
  String get noItemHistory => 'Нет истории изменения объекта';

  @override
  String restoredToMessage(String time) {
    return 'Восстановлено до $time';
  }

  @override
  String get syncErrorEmptyBody => 'Тело запроса пустое!';

  @override
  String syncErrorCooldown(int time) {
    return 'Синхронизация имеет период ожидания. Попробуйте через $time сек.';
  }

  @override
  String get noHistoryVersions => 'Нет записей истории изменения';

  @override
  String get filterByTime => 'Фильтровать по времени изменения';

  @override
  String get clearFilter => 'Очистить фильтр';

  @override
  String get rollbackAll => 'Откатить всё';

  @override
  String get deleteCurrentHistory => 'Удалить всю текущую историю';

  @override
  String get deleteAllHistory => 'Удалить всю историю';

  @override
  String get deleteHistory => 'Удалить историю';

  @override
  String totalRecords(int count) {
    return 'Всего: $count';
  }

  @override
  String get noChangeSessionsFound =>
      'На выбранную дату не найдено ни одной сессии изменения';

  @override
  String versionDeviceInfo(String deviceInfo) {
    return 'Устройство: $deviceInfo';
  }

  @override
  String versionChangeType(String changeType) {
    String _temp0 = intl.Intl.selectLogic(changeType, {
      'manual': 'Вручную',
      'sync': 'Синхронизация',
      'rollback': 'Откат',
      'other': 'Неизвестно',
    });
    return 'Тип изменения: $_temp0';
  }

  @override
  String versionsOfItemTypeInfo(String type, String itemId) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'PasswordItem': 'Пароль: $itemId',
      'BankCardItem': 'Карта: $itemId',
      'other': '$type: $itemId',
    });
    return '$_temp0';
  }

  @override
  String rollbackAllQuestion(int count, String dateTime) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count элемента',
      many: '$count элементов',
      few: '$count элемента',
      one: '$count элемент',
    );
    return 'Вы уверены? Это восстановит $count $_temp0 в состояние до $dateTime';
  }

  @override
  String get rollbackSuccessfully => 'Изменения успешно отменены';

  @override
  String deleteVersionQuestion(String dateTime) {
    return 'Вы уверены? Это навсегда удалит версию от $dateTime';
  }

  @override
  String get versionDeleteSuccessfully => 'Версия успешно удалена';

  @override
  String passwordsFilterMode(String mode) {
    String _temp0 = intl.Intl.selectLogic(mode, {
      'showAll': 'Отобразить все',
      'showPinnedOnly': 'Только закреплённые',
      'showDuplicates': 'Отобразить дупликаты',
      'showWeakOnly': 'Только слабые',
      'other': 'Неизвестно',
    });
    return '$_temp0';
  }

  @override
  String passwordsSortType(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'groupByDomain': 'Группировать по домену',
      'lastEdited': 'Сортировать по дате изменения',
      'byName': 'Сортировать по имени',
      'byStrength': 'Сортировать по надёжности',
      'other': 'Неизвестно',
    });
    return '$_temp0';
  }

  @override
  String get recoveryTitle => 'Аварийное восстановление';

  @override
  String get loadFile => 'Загрузить файл';

  @override
  String sharesLoadingProgress(int count, int total) {
    return 'Загружено $count из $total необходимых фрагментов';
  }

  @override
  String get loadedShares => 'Загруженные фрагменты:';

  @override
  String shareItemTitle(int index) {
    return 'Фрагмент $index';
  }

  @override
  String restoreWithShares(int count) {
    return 'Восстановить с помощью $count фрагментов';
  }

  @override
  String get loadShareFile => 'Загрузить аварийный файл';

  @override
  String get selectShareFile =>
      'Выберите .txt-файл, содержащий данные для аварийного восстановления';

  @override
  String get selectFiles => 'Выберите файлы';

  @override
  String totalLoadedShares(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'шт.',
      many: 'фрагментов',
      few: 'фрагмента',
      one: 'фрагмент',
    );
    return 'Всего загружено $count $_temp0';
  }

  @override
  String get switchToScanner => 'Переключиться на сканер';

  @override
  String get selectShareFiles =>
      'Выберите файл(ы) для аварийного восстановления';

  @override
  String faildToLoadFileError(String error) {
    return 'Не удалось загрузить файл $error';
  }

  @override
  String get invalidShareFormat =>
      'Не верный формат данных для аварийного доступа';

  @override
  String get shareHasBeenLoaded => 'Этот фрагмент уже загружен';

  @override
  String get restoreFromSharesFailed =>
      'не удалось восстановить. Пожалуйста, проверьте, что файлы для аварийного доступа верны';

  @override
  String shareLoaded(int index) {
    return 'Фрагмент $index загружен!';
  }

  @override
  String get sharesTitle => 'Фрагменты восстановления';

  @override
  String get shareQRs => 'Поделиться всеми QR-кодами';

  @override
  String generatedQrCodes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      many: 'QR кодов сгенерировано',
      few: 'QR кода сгенерировано',
      one: 'QR код сгенерирован',
      other: 'неизвестно',
    );
    return '$count $_temp0';
  }

  @override
  String neededSharesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count шт.',
      many: '$count фрагментов',
      few: '$count фрагмента',
      one: '$count фрагмент',
    );
    return 'Для восстановления нужно минимум $_temp0';
  }

  @override
  String emergencyShareItem(int index) {
    return 'Фрагмент $index';
  }

  @override
  String get shareSuggestions =>
      'Передайте члену семьи (домашний сейф), Храните у юриста/нотариуса, Банковская ячейка, Подарите близкому другу, Персональный резервный сейф, Коллега по работе, Резервное цифровое хранилище, Родственники в другом городе, Бухгалтер/Консультант';

  @override
  String storeInSecureLocation(int index) {
    return 'Храните фрагмент $index в безопасном месте';
  }

  @override
  String emergencyShareTitle(int index) {
    return 'Файл экстренного доступа к SafeBox $index';
  }

  @override
  String emergencyShareDescription(int index) {
    return 'Это файл $index для экстренного доступа SafeBox. Храните его в надежном месте.';
  }

  @override
  String get emergencySharesTitle => 'Файлы экстренного доступа к SafeBox';

  @override
  String emergencySharesDescription(int count, int needed) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      many: 'файлов',
      few: 'файла',
      other: 'неизвестно',
    );
    String _temp1 = intl.Intl.pluralLogic(
      needed,
      locale: localeName,
      many: 'фрагментов',
      few: 'фрагмента',
      other: 'неизвестно',
    );
    return '$count $_temp0 - это все фрагменты для экстренного доступа к SafeBox. Любые $needed $_temp1 могут восстановить доступ.';
  }

  @override
  String get qrSaved => 'QR-код сохранен';

  @override
  String get useBiometricsTooltip => 'Использовать биометрию';

  @override
  String get recoverFromBackup => 'Восстановление из резервной копии';

  @override
  String get emergencyRecovery => 'Аварийное восстановление';

  @override
  String get clearAllData => 'Удалить все данные';

  @override
  String get restoreAccess => 'Восстановить доступ';

  @override
  String get enterRecoveryPhraseHint =>
      'Введите свою фразу для восстановления из 12 слов, чтобы восстановить доступ к данным';

  @override
  String get recoveryPhraseHintAddition =>
      'Вводите слова, разделенные пробелами...';

  @override
  String get invalidRecoveryPhrase => 'Недопустимая фраза для восстановления';

  @override
  String get backup => 'Резервная копия';

  @override
  String get digitalLegacy => 'Цифровое наследие';

  @override
  String get digitalLegacyDescription =>
      'Настройка экстренного доступа для доверенных лиц';

  @override
  String get backupSavedInfo => 'Запасная фраза сохранена! Запишите её!';

  @override
  String get writeDownDescription =>
      'Запишите эти 12 слов по порядку. Они могут восстановить доступ, если вы забудете свой мастер-пароль';

  @override
  String get backupOkButton => 'Я записал эту фразу';

  @override
  String get recoverySetttings => 'Параметры восстановления';

  @override
  String get recoverySettingsQuestion =>
      'Сколько фрагментов необходимо для восстановления?';

  @override
  String recoveryShareItem(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      many: 'фрагментов',
      few: 'фрагмента',
      one: 'фрагмент',
      other: 'неизвестно',
    );
    return '$count $_temp0';
  }

  @override
  String get otpTitile => 'SafeBox 2FA';

  @override
  String get emptyOtpAccounts =>
      'Список записей аккаунтов пуст. Добавьте первый код';

  @override
  String get emptyAccountError => 'Код аккаунта пуст!';

  @override
  String get copyOtpCodeSuccess => 'Код скопирован';

  @override
  String get deleteOtpAccountQuestion => 'Удалить аккаунт?';

  @override
  String deleteOtpAccountDescription(String account) {
    return 'Вы теряете доступ к $account, если у вас нет ключа';
  }

  @override
  String get newOtpAccount => 'Новый аккаунт';

  @override
  String get otpAccountNameHint => 'Название: GitHub...';

  @override
  String get otpAccountKeyHint => 'Секретный ключ...';

  @override
  String get generatingEmergencyShares =>
      'Генерирование фрагментов для восстановления доступа...';

  @override
  String emergencyAccessFirstInfo(int count) {
    return 'Разделите свой мастер-ключ на $count aрагментов.';
  }

  @override
  String emergencyAccessSecondInfo(int count) {
    return 'Любые $count из них могут восстановить доступ';
  }

  @override
  String get numberOfShares => 'Количество фрагментов';

  @override
  String sharesCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      many: 'фрагментов',
      few: 'фрагмента',
      one: 'фрагмент',
      other: 'неизвестно',
    );
    return '$count $_temp0';
  }

  @override
  String get sharesCountSetting =>
      'Больше фрагментов = больше мест для хранения, но сложнее управлять';

  @override
  String get thresholdTitle =>
      'Минимум фрагментов для восстановления (пороговое значение)';

  @override
  String get securityLevelHigh => 'Высокий';

  @override
  String get securityLevelMedium => 'Средний';

  @override
  String securityLevelInfo(String level) {
    return 'Уровень безопасности: $level';
  }

  @override
  String sharesCountExplanationFirst(int threshold, int total, int lost) {
    String _temp0 = intl.Intl.pluralLogic(
      lost,
      locale: localeName,
      many: 'фрагментов',
      one: 'фрагмента',
      other: 'неизвестно',
    );
    return 'При использовании $threshold из $total вы можете потерять до $lost $_temp0 и при этом восстановить доступ. ';
  }

  @override
  String sharesCountExplanationSecond(int threshold) {
    String _temp0 = intl.Intl.pluralLogic(
      threshold,
      locale: localeName,
      many: 'фрагментов',
      few: 'фрагмента',
      one: 'фрагмент',
      other: 'неизвестно',
    );
    return 'Злоумышленнику потребуется украсть как минимум $threshold $_temp0, чтобы скомпрометировать данные';
  }

  @override
  String get generateEmergencyQRs => 'Сгенерировать экстренные QR-коды';

  @override
  String emergencyQRsExplanation(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      many: 'кодов',
      few: 'кода',
      one: 'код',
      other: 'неизвестно',
    );
    return 'Храните QR-коды в безопасности! Любой, у кого есть $count $_temp0, может получить доступ ко всем данным';
  }

  @override
  String qrSharesHints(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      many: 'QR-кодов',
      few: 'QR-кода',
      one: 'QR-код',
      other: 'неизвестно',
    );
    return 'У вас есть $count $_temp0. Распределите их следующим образом:';
  }

  @override
  String qrSharesExplanationFirst(int count, int total) {
    return 'Любые $count из этих $total QR-кодов могут восстановить данные. ';
  }

  @override
  String get qrSharesExplanationSecond =>
      'Храните каждый QR-код в разных местах!';

  @override
  String get openFolder => 'Открыть директорию';

  @override
  String get versionComparison => 'Сравнение версий';

  @override
  String get beforeModifying => 'До изменений';

  @override
  String get currentVersion => 'Текущая версия';

  @override
  String get didNotExistsBefore => 'Элемент не существовал раньше';

  @override
  String get itemNotFound => 'Элемент не найден';

  @override
  String whatWasValueBefore(String value) {
    return 'Было: $value';
  }

  @override
  String get deleteVersion => 'Удалить версию';

  @override
  String get resetPassword => 'Сбросить пароль';

  @override
  String get enterRecoveryCode =>
      'Введите фразу для восстановления (12 слов) и установите новый мастер-пароль';

  @override
  String get recoveryPhrase => 'Фраза для восстановления';

  @override
  String get newMasterPassword => 'Новый мастер-пароль';

  @override
  String get confirmNewPassword => 'Подтвердите новый пароль';

  @override
  String get resetBtnResettingState => 'Сброс...';

  @override
  String get invalidRecovery => 'Недопустимая фраза для восстановления';

  @override
  String passwordAtLeastLength(int number) {
    String _temp0 = intl.Intl.pluralLogic(
      number,
      locale: localeName,
      many: 'символов',
      few: 'символов',
      one: 'символа',
      other: 'неизвестно',
    );
    return 'Пароль должен содержать не менее $number $_temp0';
  }

  @override
  String get passwordsNotMatch => 'Пароли не совпадают';

  @override
  String get successPasswordResetting =>
      'Пароль успешно сброшен! Войдите в систему с новым паролем';

  @override
  String get resettingPasswordError =>
      'Неверная фраза для восстановления или сбой при сбросе';

  @override
  String get invalidPhraseError =>
      'Сброс не удался. Проверьте фразу для восстановления';

  @override
  String get forgotPasswordBtnQuestion => 'Забыли пароль?';

  @override
  String get shamirSettings => 'Настройки Shamir Secret Sharing';

  @override
  String get trustedPersonName => 'Имя доверенного лица';

  @override
  String get trustedPersonNameHint => 'например, Иван Петров';

  @override
  String get emergencyCode => 'Экстренный код';

  @override
  String get emergencyCodeHint => 'код из 6-8 цифр';

  @override
  String get emergencyCodeHelper => 'Передайте этот код доверенному лицу';

  @override
  String get inactivityPeriod => 'Период неактивности';

  @override
  String get days => 'дней';

  @override
  String get inactivityPeriodDescription =>
      'Через столько дней без открытия SafeBox активируется экстренный режим';

  @override
  String get emergencyAccessDescription =>
      'Доверенное лицо может восстановить доступ, используя экстренный код и фрагменты ключа';

  @override
  String get emergencyAccess => 'Экстренный доступ';

  @override
  String get emergencyModeActive => 'Экстренный режим активен';

  @override
  String emergencyModeDescription(int inactivityDays) {
    return 'Владелец неактивен в течение $inactivityDays дней';
  }

  @override
  String emergencyModeContact(String trustedPerson) {
    return 'Свяжитесь с $trustedPerson для получения экстренного кода';
  }

  @override
  String get enterTrustedPersonName => 'Введите имя доверенного лица';

  @override
  String get emergencyModeDescriptionLong =>
      'Экстренный режим активирован из-за длительной неактивности.\nПожалуйста, используйте экстренные фрагменты (QR-коды или текстовые файлы), которые были распространены при настройке, для восстановления доступа.';

  @override
  String get restoreAccessWithShares => 'Восстановить доступ через фрагменты';

  @override
  String fileNotFoundOrReadError(Object error) {
    return 'Файл не найден или ошибка чтения: $error';
  }

  @override
  String get howManySharesNeeded =>
      'Сколько фрагментов необходимо для восстановления доступа?';

  @override
  String sharesValue(int value) {
    return '$value фрагментов';
  }

  @override
  String get recoveryPhraseUsedOrInvalid =>
      'Резервная фраза уже была использована или недействительна';

  @override
  String get disableEmergencyAccess => 'Отключить экстренный доступ';

  @override
  String get disableEmergencyAccessConfirm =>
      'Это удалит все настройки экстренного доступа. Доверенные лица больше не смогут восстановить ваши данные. Вы уверены?';

  @override
  String get emergencyAccessDisabled => 'Экстренный доступ отключён';

  @override
  String get twoFATab => '2FA';

  @override
  String countOfWords(int number) {
    String _temp0 = intl.Intl.pluralLogic(
      number,
      locale: localeName,
      many: 'слов',
      few: 'слова',
      one: 'слово',
      other: 'неизвестно',
    );
    return '$number $_temp0';
  }

  @override
  String get enterWord => 'Введите слово';

  @override
  String get totalPasswords => 'Всего паролей';

  @override
  String get weakPasswordsCount => 'Слабых паролей';

  @override
  String get backupCreated => 'Резервная копия создана';

  @override
  String get backupSuccessInfo =>
      'Теперь вы можете восстановить доступ к своим данным в случае необходимости';

  @override
  String otpUpdateIn(int sec) {
    return 'Обновление через $sec сек.';
  }

  @override
  String genPasLength(int number) {
    String _temp0 = intl.Intl.pluralLogic(
      number,
      locale: localeName,
      many: 'символов',
      few: 'символа',
      one: 'символ',
      other: 'неизвестно',
    );
    return 'Длина: $number $_temp0';
  }

  @override
  String get parameters => 'Параметры';

  @override
  String get sort => 'Сортировать';

  @override
  String get filter => 'Фильтровать';

  @override
  String get sasVerifyInstruction =>
      'Сравните этот код с тем, что показан на втором устройстве';

  @override
  String get syncInitiatorConfirmTitle => 'Синхронизация с устройством';

  @override
  String get syncInitiatorConfirmBody =>
      'Убедитесь, что код совпадает. В противном случае отмените синхронизацию';

  @override
  String get copied => 'Скопировано';

  @override
  String get allowScreenshots => 'Разрешить скриншоты';

  @override
  String get allowScreenshotsDescription =>
      'Включить или отключить скриншоты в приложении';

  @override
  String get autoclearClipboard => 'Автоочистка буфера';

  @override
  String get autoclearClipboardDescription =>
      'Автоматически очищать буфер после копирования';

  @override
  String get autoclearDelay => 'Задержка автоочистки';

  @override
  String get appLogs => 'Логи приложения';

  @override
  String get openAppLogs => 'Открыть логи приложения';

  @override
  String get validityPeriod => 'Срок действия';

  @override
  String get invalidMonth => 'Неверный месяц';

  @override
  String lastUpdate(String date) {
    return 'Последнее обновление: $date';
  }

  @override
  String get alreadyShared => 'Я уже поделился';

  @override
  String get copyLogin => 'Копировать Логин';

  @override
  String get copyPassword => 'Копировать Пароль';

  @override
  String get showHistory => 'Показать Историю';

  @override
  String get pin => 'Закрепить';

  @override
  String get unpin => 'Открепить';

  @override
  String get remove => 'Удалить';

  @override
  String get undoPasswordDeleted => 'Пароль удалён';

  @override
  String get undoCancel => 'Отменить';

  @override
  String get undoDeleteNow => 'Удалить сейчас';

  @override
  String get undoApplyNow => 'Выполнить сейчас';

  @override
  String get undoRetry => 'Повторить';

  @override
  String undoMore(int n) {
    return 'ещё $n';
  }

  @override
  String get undoCommitFailed => 'Не удалось выполнить операцию';

  @override
  String get undoUndoFailed => 'Не удалось отменить операцию';

  @override
  String get undoGenericMessage => 'Изменение применено';

  @override
  String get passwordsTitle => 'Пароли';

  @override
  String get passwordsAdd => 'Добавить пароль';

  @override
  String get passwordsSearchHint => 'Поиск по названию, логину, тэгу…';

  @override
  String get passwordsEmptyTitle => 'Нет паролей';

  @override
  String get passwordsEmptyDescription =>
      'Нажмите на кнопку чтобы добавить ваш первый пароль.';

  @override
  String get passwordsSearchEmptyTitle => 'Ничего не найдено';

  @override
  String get passwordsSearchEmptyDescription =>
      'Измените запрос или сбросьте фильтры.';

  @override
  String get passwordsResetFilters => 'Сбросить фильтры';

  @override
  String get passwordsLoadError =>
      'Не удалось загрузить пароли. Попробуйте ещё раз.';

  @override
  String get passwordsCopyLogin => 'Копировать логин';

  @override
  String get passwordsCopyPassword => 'Копировать пароль';

  @override
  String get passwordsDelete => 'Удалить';

  @override
  String get passwordsFilterFavorites => 'Избранные';

  @override
  String get passwordsFilterAllTags => 'Все тэги';

  @override
  String get passwordsSortName => 'По названию';

  @override
  String get passwordsSortUpdated => 'Недавно обновлённые';

  @override
  String get passwordsSortStrength => 'По защищённости';

  @override
  String get commonRetry => 'Повторить';

  @override
  String get passwordsEditTitleNew => 'Новый пароль';

  @override
  String get passwordsEditTitleEdit => 'Изменить пароль';

  @override
  String get passwordsFieldTitle => 'Название';

  @override
  String get passwordsFieldUsername => 'Логин';

  @override
  String get passwordsFieldPassword => 'Пароль';

  @override
  String get passwordsFieldUrl => 'Сайт';

  @override
  String get passwordsFieldNotes => 'Заметки';

  @override
  String get passwordsFieldTotpSeed => 'TOTP seed';

  @override
  String get passwordsFieldTag => 'Тэг';

  @override
  String get passwordsFieldFavorite => 'Избранное';

  @override
  String get passwordsSave => 'Сохранить';

  @override
  String get passwordsDeleteConfirmTitle => 'Удалить пароль?';

  @override
  String get passwordsDeleteConfirmMessage =>
      'Запись будет перемещена в раздел «Отменить». Вы сможете восстановить её в течение нескольких секунд.';

  @override
  String get passwordsCopied => 'Скопировано';

  @override
  String get passwordsUnsavedTitle => 'Несохранённые изменения';

  @override
  String get passwordsUnsavedMessage =>
      'Есть несохраненные изменения. Что вы хотите сделать?';

  @override
  String get passwordsUnsavedSave => 'Сохранить изменения';

  @override
  String get passwordsUnsavedDiscard => 'Отменить изменения';

  @override
  String get passwordsUnsavedCancel => 'Отмена';

  @override
  String get passwordNotFound => 'Пароль не найден';

  @override
  String get passwordLoadFailed => 'Не удалось загрузить пароли';

  @override
  String get passwordSaveFailed => 'Не удалось сохранить пароли';

  @override
  String get validationRequired => 'Обязательное поле';

  @override
  String get validationUrlSoft => 'URL выглядит некорректным';

  @override
  String get generatorTitle => 'Генератор паролей';

  @override
  String get generatorLength => 'Длина';

  @override
  String get generatorLowercase => 'Строчные (а-я)';

  @override
  String get generatorUppercase => 'Прописные (А-Я)';

  @override
  String get generatorDigits => 'Цифры (0-9)';

  @override
  String get generatorSymbols => 'Символы (!@#...)';

  @override
  String get generatorExcludeSimilar => 'Исключить похожие (0O1lI)';

  @override
  String get generatorExcludeAmbiguous => 'Исключить неоднозначные';

  @override
  String get generatorRegenerate => 'Регенерировать';

  @override
  String get generatorCopy => 'Копировать';

  @override
  String get generatorUse => 'Использовать';

  @override
  String get masterPassword => 'Мастер-пароль';

  @override
  String get confirmPassword => 'Подтвердите пароль';

  @override
  String get create => 'Создать';

  @override
  String get createMasterPassword => 'Создание мастер-пароля';

  @override
  String get loginError => 'Неверный мастер-пароль';

  @override
  String get createMasterError => 'Ошибка при создании мастер-пароля';

  @override
  String get fieldRequired => 'Обязательное поле';

  @override
  String get passwordTooShort => 'Минимум 8 символов';

  @override
  String get passwordsDoNotMatch => 'Пароли не совпадают';

  @override
  String get settingsPlaceholder => 'Настройки — будут в сессии 4b';

  @override
  String get syncPlaceholder => 'Синхронизация — позже';

  @override
  String get lockVault => 'Заблокировать';

  @override
  String get import_title => 'Импорт из CSV';

  @override
  String get import_drag_drop => 'Перетащите CSV-файл сюда';

  @override
  String get import_pick_file => 'Выбрать файл';

  @override
  String get import_parsing => 'Импортируем…';

  @override
  String import_success(int count) {
    return 'Импортировано: $count';
  }

  @override
  String import_skipped(int count) {
    return 'Пропущено: $count';
  }

  @override
  String import_errors_count(int count) {
    return 'Ошибок: $count';
  }

  @override
  String get import_failed => 'Не удалось импортировать файл';

  @override
  String get import_empty => 'Файл пуст или не содержит строк данных';

  @override
  String get import_retry => 'Повторить';

  @override
  String get passwordsDeleteAllConfirmTitle => 'Удалить все пароли?';

  @override
  String passwordsDeleteAllConfirmMessage(int count) {
    return 'Будет удалено записей: $count. Отменить можно в течение 5 секунд.';
  }

  @override
  String get historyTitle => 'История';

  @override
  String get historyLoadError => 'Не удалось загрузить историю';

  @override
  String get historyEmptyTitle => 'История пуста';

  @override
  String get historyEmptyDescription =>
      'Здесь будут отображаться последние действия с вашим хранилищем';

  @override
  String get historyTypePassword => 'Пароль';

  @override
  String get historyTypeCard => 'Карта';

  @override
  String get historyTypeOtp => 'OTP-код';

  @override
  String get historyTypeNote => 'Заметка';

  @override
  String get historyTypeIdentity => 'Личные данные';

  @override
  String historyBatchDeleted(int count) {
    return 'Удалено записей: $count';
  }

  @override
  String historyBatchRestored(int count) {
    return 'Восстановлено записей: $count';
  }

  @override
  String historySingleDeleted(String type) {
    return 'Удаление: $type';
  }

  @override
  String historySingleCreated(String type) {
    return 'Создание: $type';
  }

  @override
  String historySingleRestored(String type) {
    return 'Восстановление: $type';
  }

  @override
  String historySelectedCount(int count) {
    return 'Выбрано: $count';
  }

  @override
  String get historySelectAll => 'Выбрать всё';

  @override
  String get historyRestore => 'Откатить';

  @override
  String get historyDelete => 'Удалить';

  @override
  String get historySelect => 'Выделить';

  @override
  String historySingleUpdated(String type) {
    return 'Изменение: $type';
  }

  @override
  String get commonClose => 'Закрыть';

  @override
  String get syncTab => 'Синхронизация';

  @override
  String get cardsTab => 'Карты';

  @override
  String get cardsSearchHint => 'Поиск карт';

  @override
  String get cardsEmptyTitle => 'Нет карт';

  @override
  String get cardsEmptyDescription => 'Добавьте первую банковскую карту';

  @override
  String get cardsSearchEmptyTitle => 'Ничего не найдено';

  @override
  String get cardsSearchEmptyDescription =>
      'Попробуйте изменить поиск или фильтры';

  @override
  String get cardsResetFilters => 'Сбросить фильтры';

  @override
  String get cardsAdd => 'Добавить карту';

  @override
  String get cardsDelete => 'Удалить';

  @override
  String get cardsDeleteAllConfirmTitle => 'Удалить все карты?';

  @override
  String cardsDeleteAllConfirmMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Удалить $count карты?',
      many: 'Удалить $count карт?',
      few: 'Удалить $count карты?',
      one: 'Удалить $count карту?',
      zero: 'Удалить все карты?',
    );
    return '$_temp0';
  }

  @override
  String get cardsLoadError => 'Не удалось загрузить карты';

  @override
  String get cardsFilterFavorites => 'Избранные';

  @override
  String get cardsFilterAllTags => 'Все теги';

  @override
  String get cardsSortName => 'Имя';

  @override
  String get cardsSortUpdated => 'Обновлено';

  @override
  String get cardsCopyNumber => 'Скопировать номер карты';

  @override
  String get cardsNumberCopied => 'Номер карты скопирован';

  @override
  String get cardsEditTitleNew => 'Новая карта';

  @override
  String get cardsEditTitleEdit => 'Редактирование карты';

  @override
  String get cardsSave => 'Сохранить';

  @override
  String get cardsFieldNumber => 'Номер карты';

  @override
  String get cardsFieldExpiry => 'Срок действия (ММ/ГГ)';

  @override
  String get cardsFieldCvv => 'CVV';

  @override
  String get cardsFieldHolder => 'Имя держателя';

  @override
  String get cardsFieldBank => 'Банк';

  @override
  String get cardsFieldNotes => 'Заметки';

  @override
  String get cardsFieldTag => 'Тег';

  @override
  String get cardsFieldFavorite => 'Избранное';

  @override
  String get cardsValidationLuhn => 'Неверный номер карты';

  @override
  String get cardsValidationExpiry => 'Используйте формат ММ/ГГ';

  @override
  String get cardsValidationCvv => 'CVV должен содержать 3–4 цифры';

  @override
  String get cardNotFound => 'Карта не найдена';

  @override
  String get cardLoadFailed => 'Не удалось загрузить карту';

  @override
  String get cardSaveFailed => 'Не удалось сохранить карту';

  @override
  String get cardsUnsavedTitle => 'Несохранённые изменения';

  @override
  String get cardsUnsavedMessage => 'Сохранить изменения перед выходом?';

  @override
  String get cardsUnsavedSave => 'Сохранить';

  @override
  String get cardsUnsavedDiscard => 'Не сохранять';

  @override
  String get cardsUnsavedCancel => 'Отмена';

  @override
  String get undoCardDeleted => 'Карта удалена';

  @override
  String get notesTab => 'Заметки';

  @override
  String get notesSearchHint => 'Поиск заметок';

  @override
  String get notesEmptyTitle => 'Нет заметок';

  @override
  String get notesEmptyDescription => 'Добавьте первую заметку';

  @override
  String get notesSearchEmptyTitle => 'Ничего не найдено';

  @override
  String get notesSearchEmptyDescription =>
      'Попробуйте изменить поиск или фильтры';

  @override
  String get notesResetFilters => 'Сбросить фильтры';

  @override
  String get notesAdd => 'Добавить заметку';

  @override
  String get notesDelete => 'Удалить';

  @override
  String get notesDeleteAllConfirmTitle => 'Удалить все заметки?';

  @override
  String notesDeleteAllConfirmMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Удалить $count заметки?',
      many: 'Удалить $count заметок?',
      few: 'Удалить $count заметки?',
      one: 'Удалить $count заметку?',
      zero: 'Удалить все заметки?',
    );
    return '$_temp0';
  }

  @override
  String get notesLoadError => 'Не удалось загрузить заметки';

  @override
  String get notesFilterFavorites => 'Избранные';

  @override
  String get notesFilterAllTags => 'Все теги';

  @override
  String get notesSortName => 'Имя';

  @override
  String get notesSortUpdated => 'Обновлено';

  @override
  String get notesEditTitleNew => 'Новая заметка';

  @override
  String get notesEditTitleEdit => 'Редактирование заметки';

  @override
  String get notesSave => 'Сохранить';

  @override
  String get notesFieldTitle => 'Заголовок';

  @override
  String get notesFieldContent => 'Текст заметки';

  @override
  String get notesFieldTag => 'Тег';

  @override
  String get notesFieldFavorite => 'Избранное';

  @override
  String get noteNotFound => 'Заметка не найдена';

  @override
  String get noteLoadFailed => 'Не удалось загрузить заметку';

  @override
  String get noteSaveFailed => 'Не удалось сохранить заметку';

  @override
  String get notesUnsavedTitle => 'Несохранённые изменения';

  @override
  String get notesUnsavedMessage => 'Сохранить изменения перед выходом?';

  @override
  String get notesUnsavedSave => 'Сохранить';

  @override
  String get notesUnsavedDiscard => 'Не сохранять';

  @override
  String get notesUnsavedCancel => 'Отмена';

  @override
  String get undoNoteDeleted => 'Заметка удалена';

  @override
  String get identitiesTab => 'Профили';

  @override
  String get menu => 'Меню';

  @override
  String get lock => 'Заблокировать';

  @override
  String get identitiesSearchHint => 'Поиск профилей';

  @override
  String get identitiesEmptyTitle => 'Нет профилей';

  @override
  String get identitiesEmptyDescription => 'Добавьте первый профиль';

  @override
  String get identitiesSearchEmptyTitle => 'Ничего не найдено';

  @override
  String get identitiesSearchEmptyDescription =>
      'Попробуйте изменить поиск или фильтры';

  @override
  String get identitiesResetFilters => 'Сбросить фильтры';

  @override
  String get identitiesAdd => 'Добавить профиль';

  @override
  String get identitiesDelete => 'Удалить';

  @override
  String get identitiesDeleteAllConfirmTitle => 'Удалить все профили?';

  @override
  String identitiesDeleteAllConfirmMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Удалить $count профиля?',
      many: 'Удалить $count профилей?',
      few: 'Удалить $count профиля?',
      one: 'Удалить $count профиль?',
      zero: 'Удалить все профили?',
    );
    return '$_temp0';
  }

  @override
  String get identitiesLoadError => 'Не удалось загрузить профили';

  @override
  String get identitiesFilterFavorites => 'Избранные';

  @override
  String get identitiesFilterAllTags => 'Все теги';

  @override
  String get identitiesSortName => 'Имя';

  @override
  String get identitiesSortUpdated => 'Обновлено';

  @override
  String get identitiesEditTitleNew => 'Новый профиль';

  @override
  String get identitiesEditTitleEdit => 'Редактирование профиля';

  @override
  String get identitiesSave => 'Сохранить';

  @override
  String get identitiesSectionPersonal => 'Личные данные';

  @override
  String get identitiesSectionContacts => 'Контакты';

  @override
  String get identitiesSectionDocuments => 'Документы';

  @override
  String get deleteDocument => 'Удалить документ';

  @override
  String get identitiesSectionAddress => 'Адрес';

  @override
  String get identitiesSectionNotes => 'Заметки';

  @override
  String get identitiesFieldFirstName => 'Имя';

  @override
  String get identitiesFieldLastName => 'Фамилия';

  @override
  String get identitiesFieldMiddleName => 'Отчество';

  @override
  String get identitiesFieldEmail => 'Email';

  @override
  String get identitiesFieldPhone => 'Телефон';

  @override
  String get identitiesFieldStreet => 'Улица';

  @override
  String get identitiesFieldCity => 'Город';

  @override
  String get identitiesFieldRegion => 'Регион';

  @override
  String get identitiesFieldPostalCode => 'Индекс';

  @override
  String get identitiesFieldCountry => 'Страна';

  @override
  String get identitiesFieldNotes => 'Заметки';

  @override
  String get identitiesFieldTag => 'Тег';

  @override
  String get identitiesFieldFavorite => 'Избранное';

  @override
  String get identitiesAddDocument => 'Добавить документ';

  @override
  String get identitiesFieldDocNumber => 'Номер документа';

  @override
  String get identitiesFieldDocIssuedBy => 'Кем выдан';

  @override
  String get docTypePassport => 'Паспорт';

  @override
  String get docTypeNationalId => 'Удостоверение личности';

  @override
  String get docTypeDriverLicense => 'Водительское удостоверение';

  @override
  String get docTypeTaxId => 'ИНН';

  @override
  String get docTypeInsurance => 'Страховой полис';

  @override
  String get docTypeOther => 'Другое';

  @override
  String get identityNotFound => 'Профиль не найден';

  @override
  String get identityLoadFailed => 'Не удалось загрузить профиль';

  @override
  String get identitySaveFailed => 'Не удалось сохранить профиль';

  @override
  String get identitiesUnsavedTitle => 'Несохранённые изменения';

  @override
  String get identitiesUnsavedMessage => 'Сохранить изменения перед выходом?';

  @override
  String get identitiesUnsavedSave => 'Сохранить';

  @override
  String get identitiesUnsavedDiscard => 'Не сохранять';

  @override
  String get identitiesUnsavedCancel => 'Отмена';

  @override
  String get undoIdentityDeleted => 'Профиль удалён';

  @override
  String get otpTab => 'OTP';

  @override
  String get otpSearchHint => 'Поиск по сервису или аккаунту';

  @override
  String get otpFilterFavorites => 'Избранные';

  @override
  String get otpFilterAllTags => 'Все теги';

  @override
  String get otpSortIssuer => 'По сервису';

  @override
  String get otpSortAccount => 'По аккаунту';

  @override
  String get otpSortUpdated => 'По обновлению';

  @override
  String get otpAdd => 'Добавить аккаунт';

  @override
  String get otpDelete => 'Удалить';

  @override
  String get otpSave => 'Сохранить';

  @override
  String get otpLoadError => 'Не удалось загрузить OTP-аккаунты';

  @override
  String get otpEmptyTitle => 'Нет OTP-аккаунтов';

  @override
  String get otpEmptyDescription =>
      'Добавьте аккаунт двухфакторной аутентификации';

  @override
  String get otpSearchEmptyTitle => 'Ничего не найдено';

  @override
  String get otpSearchEmptyDescription =>
      'Измените запрос или сбросьте фильтры';

  @override
  String get otpResetFilters => 'Сбросить фильтры';

  @override
  String get otpDeleteAllConfirmTitle => 'Удалить аккаунты?';

  @override
  String otpDeleteAllConfirmMessage(int count) {
    return 'Будет удалено аккаунтов: $count';
  }

  @override
  String get otpEditTitleNew => 'Новый OTP-аккаунт';

  @override
  String get otpEditTitleEdit => 'Изменить OTP-аккаунт';

  @override
  String get otpFieldIssuer => 'Сервис';

  @override
  String get otpFieldAccount => 'Логин или email';

  @override
  String get otpFieldSecret => 'Секретный ключ (Base32)';

  @override
  String get otpFieldAlgorithm => 'Алгоритм';

  @override
  String get otpFieldDigits => 'Длина кода';

  @override
  String get otpFieldPeriod => 'Период';

  @override
  String get otpFieldTag => 'Тег';

  @override
  String get otpFieldFavorite => 'В избранное';

  @override
  String get otpSecondsSuffix => 'с';

  @override
  String get otpAlgorithmSha1 => 'SHA1';

  @override
  String get otpAlgorithmSha256 => 'SHA256';

  @override
  String get otpAlgorithmSha512 => 'SHA512';

  @override
  String get otpSecretInvalid =>
      'Секрет должен быть Base32 (A–Z, 2–7), без пробелов';

  @override
  String get otpCopied => 'Код скопирован';

  @override
  String get otpCopyCode => 'Копировать код';

  @override
  String get otpCopyAccount => 'Копировать логин';

  @override
  String get otpCodeUnavailable => 'Неверный секрет';

  @override
  String otpSecondsLeft(int count) {
    return 'Осталось секунд: $count';
  }

  @override
  String get otpScanQr => 'Сканировать QR';

  @override
  String get otpScanQrSoon => 'В разработке';

  @override
  String get otpNotFound => 'Аккаунт не найден';

  @override
  String get otpLoadFailed => 'Не удалось открыть аккаунт';

  @override
  String get otpSaveFailed => 'Не удалось сохранить аккаунт';

  @override
  String get otpDeleteFailed => 'Не удалось удалить аккаунт';

  @override
  String get otpUnsavedTitle => 'Несохранённые изменения';

  @override
  String get otpUnsavedMessage => 'Сохранить изменения перед выходом?';

  @override
  String get otpUnsavedSave => 'Сохранить';

  @override
  String get otpUnsavedDiscard => 'Не сохранять';

  @override
  String get otpUnsavedCancel => 'Отмена';

  @override
  String get undoOtpDeleted => 'Аккаунт удалён';

  @override
  String get passwordsRefreshFailed => 'Не удалось обновить список';

  @override
  String get otpRefreshFailed => 'Не удалось обновить список';

  @override
  String get cardsRefreshFailed => 'Не удалось обновить список';

  @override
  String get notesRefreshFailed => 'Не удалось обновить список';

  @override
  String get identitiesRefreshFailed => 'Не удалось обновить список';

  @override
  String get passwordDeleteFailed => 'Не удалось удалить запись';

  @override
  String get cardDeleteFailed => 'Не удалось удалить карту';

  @override
  String get noteDeleteFailed => 'Не удалось удалить заметку';

  @override
  String get identityDeleteFailed => 'Не удалось удалить личность';

  @override
  String get identitiesCopyEmail => 'Копировать email';

  @override
  String get identitiesCopyPhone => 'Копировать телефон';

  @override
  String get historyRefreshFailed => 'Не удалось обновить историю';

  @override
  String get historyRollbackFailed => 'Не удалось восстановить записи';

  @override
  String get historyRollbackPartial => 'Часть записей восстановить не удалось';

  @override
  String get historyDeleteFailed => 'Не удалось удалить записи истории';

  @override
  String get fieldShow => 'Показать';

  @override
  String get fieldHide => 'Скрыть';

  @override
  String get fieldCopy => 'Копировать';

  @override
  String get fieldClear => 'Очистить';

  @override
  String get fieldGenerate => 'Сгенерировать';

  @override
  String get settingsSecuritySection => 'Безопасность';

  @override
  String get settingsDataSection => 'Данные';

  @override
  String get settingsAboutSection => 'О приложении';

  @override
  String get settingsAutoLock => 'Автоблокировка';

  @override
  String get autoLockNever => 'Никогда';

  @override
  String get autoLock1Min => '1 минута';

  @override
  String get autoLock5Min => '5 минут';

  @override
  String get autoLock15Min => '15 минут';

  @override
  String get autoLock1Hour => '1 час';

  @override
  String get settingsLockOnBackground => 'Блокировать при сворачивании';

  @override
  String get settingsLockOnBackgroundHint =>
      'Мгновенная блокировка, когда приложение уходит в фон';

  @override
  String get settingsChangeMasterPassword => 'Сменить мастер-пароль';

  @override
  String get settingsChangeMasterPasswordHint =>
      'Все данные будут перешифрованы новым ключом';

  @override
  String get settingsExportPasswords => 'Экспорт паролей';

  @override
  String get settingsExportPasswordsHint => 'CSV-файл без шифрования';

  @override
  String settingsVersion(String version) {
    return 'Версия $version';
  }

  @override
  String get settingsLoadError => 'Не удалось загрузить настройки';

  @override
  String get settingsSaveFailed => 'Не удалось сохранить настройку';

  @override
  String get changeMasterPasswordTitle => 'Смена мастер-пароля';

  @override
  String get changeMasterPasswordAction => 'Сменить';

  @override
  String get currentPassword => 'Текущий пароль';

  @override
  String get newPassword => 'Новый пароль';

  @override
  String get repeatNewPassword => 'Повторите новый пароль';

  @override
  String get passwordSameAsCurrent => 'Новый пароль совпадает с текущим';

  @override
  String get changeMasterPasswordWrongCurrent => 'Неверный текущий пароль';

  @override
  String get changeMasterPasswordFailed =>
      'Смена пароля не выполнена. Данные не изменены';

  @override
  String get changeMasterPasswordCritical =>
      'Смена пароля прервана при записи. Не закрывайте приложение и повторите попытку';

  @override
  String get reencryptingVault => 'Перешифровка хранилища…';

  @override
  String get masterPasswordChanged => 'Пароль изменён';

  @override
  String get exportCsvTitle => 'Экспорт паролей в CSV';

  @override
  String get exportCsvWarning =>
      'Файл будет сохранён без шифрования: пароли и заметки будут доступны в открытом виде';

  @override
  String get exportTagSeparator => 'Разделитель тегов';

  @override
  String get exportSeparatorComma => 'Запятая (,)';

  @override
  String get exportSeparatorSemicolon => 'Точка с запятой (;)';

  @override
  String get exportSeparatorPipe => 'Вертикальная черта (|)';

  @override
  String get exportSeparatorTab => 'Табуляция';

  @override
  String get exportSeparatorCustom => 'Свой вариант';

  @override
  String get exportSeparatorCustomLabel => 'Свой разделитель';

  @override
  String get exportUtf8Bom => 'UTF-8 BOM';

  @override
  String get exportUtf8BomHint => 'Для корректного открытия в Excel';

  @override
  String get exportConfirm => 'Экспортировать';

  @override
  String exportDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Экспортировано $count записей',
      many: 'Экспортированы $count записей',
      few: 'Экспортированы $count записи',
      one: 'Экспортирована $count запись',
      zero: 'Экспортировано 0 записей',
    );
    return '$_temp0';
  }

  @override
  String get exportEmpty => 'Нет записей для экспорта';

  @override
  String get exportFailed => 'Не удалось экспортировать данные';

  @override
  String get recovery_invalid_mnemonic =>
      'Некорректная восстановительная фраза.';

  @override
  String get recovery_invalid_shamir_params =>
      'Некорректные параметры фрагментов восстановления.';

  @override
  String get recovery_split_failed =>
      'Не удалось создать фрагменты восстановления.';

  @override
  String get recovery_insufficient_shares =>
      'Недостаточно фрагментов для восстановления.';

  @override
  String get recovery_corrupt_shares =>
      'Фрагменты восстановления повреждены или несовместимы.';

  @override
  String get recovery_invalid_key =>
      'Ключ восстановления не подходит к хранилищу.';

  @override
  String get emergency_access_config_io =>
      'Не удалось прочитать или сохранить настройки экстренного доступа.';

  @override
  String get emergency_access_config_corrupt =>
      'Настройки экстренного доступа повреждены.';

  @override
  String get emergency_access_invalid_config =>
      'Настройки экстренного доступа содержат некорректные значения.';

  @override
  String get backupTitle => 'Фраза для восстановления резервной копии';

  @override
  String get backupWarningWriteDown =>
      'Запишите эти 12 слов по порядку. Сохраните их в надежном месте. Это единственный способ восстановить доступ к хранилищу, если вы забудете мастер-пароль.';

  @override
  String get backupConfirmSaved =>
      'Я надежно сохранил фразу для восстановления';

  @override
  String get backupSaveFailed => 'Не удалось сохранить статус резервной копии';

  @override
  String get backupLoadError =>
      'Не удалось сгенерировать фразу для восстановления';

  @override
  String get resetPasswordTitle => 'Сброс мастер-пароля';

  @override
  String get resetPasswordAction => 'Сбросить пароль';

  @override
  String get resetPasswordSuccess =>
      'Мастер-пароль сброшен. Пожалуйста, войдите в систему с новым паролем.';

  @override
  String get resetPasswordFailed => 'Не удалось сбросить мастер-пароль';

  @override
  String get resetPasswordCritical =>
      'Критическая ошибка при сбросе пароля. Обратитесь в службу поддержки.';

  @override
  String get recoveryPhraseHint =>
      'Введите 12 или 24 слова, разделенных пробелами';

  @override
  String get recoveryInvalidMnemonic =>
      'Фраза для восстановления должна содержать 12 или 24 слова';

  @override
  String get recoveryInvalidKey =>
      'Фраза для восстановления не соответствует этому хранилищу';

  @override
  String get recoveryNotEnoughShares => 'Собрано недостаточно фрагментов';

  @override
  String get emergencyAccessSetup => 'Экстренный доступ';

  @override
  String get emergencyInactivityPeriod => 'Период бездействия (дней)';

  @override
  String emergencyDaysLabel(int days) {
    return '$days дней';
  }

  @override
  String get emergencyNumberOfShares => 'Количество фрагментов';

  @override
  String get emergencyThreshold =>
      'Порог (количество фрагментов, необходимое для восстановления)';

  @override
  String emergencySharesExplanation(int threshold, int total) {
    return 'Соберите $threshold из $total фрагментов, чтобы восстановить доступ.';
  }

  @override
  String get emergencyGenerateAction => 'Настроить и сгенерировать';

  @override
  String get emergencyGenerateFailed =>
      'Не удалось сгенерировать аварийные фрагменты';

  @override
  String sharesWarning(int threshold, int total) {
    return 'Для восстановления необходимо собрать $threshold из $total фрагментов.';
  }

  @override
  String get sharesShareAll => 'Поделиться всеми';

  @override
  String sharesShareAllText(int count, int threshold) {
    return 'Фрагменты восстановления SafeBox ($count всего, нужно $threshold). Храните каждый фрагмент в отдельном безопасном месте.';
  }

  @override
  String get emergencyRecoveryTitle => 'Экстренное восстановление';

  @override
  String get emergencyConfigLoadFailed =>
      'Не удалось загрузить настройки экстренного доступа';

  @override
  String get emergencyNotConfigured => 'Аварийный доступ не настроен';

  @override
  String emergencyShareIndex(int index) {
    return 'Поделиться $index';
  }

  @override
  String get emergencyShareHint => 'Вставьте или отсканируйте QR-код';

  @override
  String get emergencyAddShare => 'Добавить';

  @override
  String get emergencyRestoreAction => 'Восстановить доступ';

  @override
  String get qrScannerNotImplemented => 'QR-сканер пока не реализован';

  @override
  String get scanQrCode => 'Сканировать QR-код';

  @override
  String get settingsRecoverySection => 'Восстановление';

  @override
  String get settingsBackup => 'Резервная фраза для восстановления';

  @override
  String get settingsBackupHint =>
      'Сгенерируйте и сохраните резервную фразу из 12 слов';

  @override
  String get settingsEmergencyAccess => 'Цифровой аварийный доступ';

  @override
  String get settingsEmergencyAccessHint =>
      'Настройте фрагменты для доверенных контактов';

  @override
  String get settingsResetPassword => 'Сбросить мастер-пароль';

  @override
  String get settingsResetPasswordHint =>
      'Восстановить доступ с помощью резервной фразы';

  @override
  String get createMasterTitle => 'Создание хранилища';

  @override
  String get createMasterDescription =>
      'Придумайте мастер-пароль. Он будет шифровать ваше хранилище.';

  @override
  String get createMasterAction => 'Создать хранилище';

  @override
  String get createMasterFailed => 'Не удалось создать хранилище';

  @override
  String get changingMasterPassword => 'Обновляем защиту ключа…';

  @override
  String get splashInitializing => 'Инициализация…';

  @override
  String get splashSecuring => 'Защита хранилища…';

  @override
  String get splashAlmostReady => 'Почти готово…';

  @override
  String get skipBackupForNow => 'Пропустить сейчас';

  @override
  String get settingsBackupDoneHint => 'Резервная фраза сохранена';

  @override
  String get settingsBackupPendingHint => 'Резервная фраза не подтверждена';

  @override
  String get recoveryNewMnemonicWarning =>
      'Доступ восстановлен. Запишите НОВУЮ резервную фразу — старая больше не работает.';

  @override
  String get recoveryNewMnemonicConfirm =>
      'Я сохранил новую фразу. Старую фразу и фрагменты уничтожил.';

  @override
  String get selectShareFileHint => 'Выберите .txt файлы с фрагментами доступа';

  @override
  String get failedToLoadFile => 'Не удалось прочитать файл';

  @override
  String get shareQrs => 'Поделиться QR-кодами';

  @override
  String qrGenerated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Сгенерировано - $count',
      many: 'Сгенерировано $count фрагментов',
      few: 'Сгенерировано $count фрагмента',
      one: 'Сгенерирован $count фрагмент',
    );
    return '$_temp0';
  }

  @override
  String get shareFailed => 'Не удалось поделиться';

  @override
  String get manualShare => 'Фрагмент вручную';

  @override
  String get manualShareHint => 'Формат: номер:значение';

  @override
  String get addShare => 'Добавить фрагмент';

  @override
  String get duplicateShareIndex => 'Фрагмент с таким номером уже добавлен';

  @override
  String get shareText => 'Поделиться текстом';

  @override
  String get sharePng => 'Поделиться PNG';

  @override
  String get savePng => 'Сохранить PNG';

  @override
  String get saveTxt => 'Сохранить как txt';

  @override
  String get saveFailed => 'Не удалось сохранить файл';

  @override
  String get emergencyStatusNotConfigured => 'Не настроено';

  @override
  String get emergencyStatusDisabled =>
      'Отключено (требуется перенастройка после восстановления)';

  @override
  String emergencyStatusActive(int days, int threshold, int total) {
    return 'Активно: $days дн. неактивности, $threshold из $total фрагментов';
  }

  @override
  String get emergencyStatusError => 'Не удалось прочитать конфигурацию';

  @override
  String get emergencyRecoveryHelp =>
      'Введите новый мастер-пароль и соберите нужное количество фрагментов (сканируйте QR, загружайте .txt или вводите вручную). После успешного восстановления будет предложено сохранить НОВУЮ резервную фразу — старая перестанет работать.';

  @override
  String get resetPasswordHelp =>
      'Введите резервную фразу (12 или 24 слова) и новый мастер-пароль. Доступ будет восстановлен, а старая фраза заменена новой.';

  @override
  String get settingsAppearanceSection => 'Внешний вид';

  @override
  String get settingsTheme => 'Тема';

  @override
  String get settingsLanguage => 'Язык';

  @override
  String get languageSystem => 'Системный';

  @override
  String get languageRussian => 'Русский';

  @override
  String get languageEnglish => 'English';

  @override
  String get settingsBiometrics => 'Вход по биометрии';

  @override
  String get settingsBiometricsHint =>
      'Face ID или отпечаток вместо мастер-пароля';

  @override
  String get biometricsUnavailable => 'Недоступно на этом устройстве';

  @override
  String get biometricsConfirmTitle => 'Подтвердите мастер-пароль';

  @override
  String get biometricsConfirmMessage =>
      'Мастер-пароль будет сохранён в защищённом хранилище устройства и закрыт биометрией.';

  @override
  String get biometricsPromptEnable =>
      'Подтвердите личность, чтобы включить вход по биометрии';

  @override
  String get biometricSignInHint =>
      'Подтвердите личность для доступа к SafeBox';

  @override
  String get biometricCancelButton => 'Отмена';

  @override
  String get biometricSignInTitle => 'Вход в SafeBox';

  @override
  String get biometricsEnabledMsg => 'Вход по биометрии включён';

  @override
  String get biometricsDisabledMsg => 'Вход по биометрии выключен';

  @override
  String get biometricsWrongPassword => 'Неверный мастер-пароль';

  @override
  String get biometricsCancelled => 'Проверка отменена';

  @override
  String get biometricsFailed => 'Не удалось подтвердить личность';

  @override
  String get biometricsLocked => 'Слишком много попыток. Попробуйте позже';

  @override
  String get biometricsNotEnabled => 'Вход по биометрии не настроен';

  @override
  String get biometricsStale =>
      'Сохранённый пароль больше не подходит. Биометрия отключена — войдите по мастер-паролю';

  @override
  String get biometricsStorageFailed => 'Ошибка защищённого хранилища';

  @override
  String get masterPasswordChangedBiometricsOff =>
      'Мастер-пароль изменён. Включите биометрию заново';

  @override
  String get loginWithBiometrics => 'Войти по Face ID / отпечатку';

  @override
  String get settingsSecureKeyboard => 'Защищённая клавиатура';

  @override
  String get settingsImportPasswords => 'Импорт CSV';

  @override
  String get settingsImportPasswordsHint => 'Добавить записи из CSV-файла';

  @override
  String get settingsClearData => 'Очистить данные';

  @override
  String get featureComingSoon => 'Скоро';

  @override
  String get commonConfirm => 'Подтвердить';

  @override
  String get settingsDeveloper => 'Разработчик';

  @override
  String get settingsDeveloperValue => 'AES';

  @override
  String get settingsLicense => 'Лицензия';

  @override
  String get settingsLicenseValue => 'MIT';

  @override
  String get emergencyDisableAction => 'Отключить аварийный доступ';

  @override
  String get emergencyDisableConfirmTitle => 'Отключить аварийный доступ?';

  @override
  String get emergencyDisableConfirmMessage =>
      'Аварийный вход будет выключен, даже если срок неактивности уже истёк. Выданные фрагменты останутся у владельцев — чтобы они перестали открывать хранилище, сбросьте мастер-пароль с новой мнемоникой.';

  @override
  String get emergencyDisabledMsg => 'Аварийный доступ отключён';

  @override
  String get emergencyDisableFailed => 'Не удалось отключить аварийный доступ';

  @override
  String get import_done => 'Готово';

  @override
  String get import_more => 'Импортировать ещё';

  @override
  String get import_pick_hint =>
      'Выберите CSV-файл. Колонки определяются автоматически: title, login, password, url, notes, tags.';

  @override
  String get settingsClipboardClear => 'Очистка буфера обмена';

  @override
  String get clipboardClearNever => 'Никогда';

  @override
  String get clipboardClear10Sec => 'Через 10 секунд';

  @override
  String get clipboardClear30Sec => 'Через 30 секунд';

  @override
  String get clipboardClear1Min => 'Через 1 минуту';

  @override
  String get clipboardClear2Min => 'Через 2 минуты';

  @override
  String get otpScanTitle => 'Сканировать QR';

  @override
  String get otpScanHint => 'Наведите камеру на QR-код аккаунта';

  @override
  String get otpScanTorch => 'Фонарик';

  @override
  String get otpScanTorchUnavailable => 'Фонарик недоступен';

  @override
  String get otpScanSwitchCamera => 'Сменить камеру';

  @override
  String get otpScanPermissionDenied =>
      'Нет доступа к камере. Разрешите его в настройках системы и повторите.';

  @override
  String get otpScanCameraError => 'Не удалось запустить камеру';

  @override
  String get otpScanUnsupported => 'Устройство не поддерживает сканирование';

  @override
  String get otpScanDesktopUnavailable =>
      'Сканирование доступно только на телефоне';

  @override
  String get otpQrConfirmTitle => 'Добавить аккаунт?';

  @override
  String get otpQrNoSecret => 'QR-код не содержит секрета';

  @override
  String get otpQrInvalidSecret => 'Секрет в QR-коде некорректен';

  @override
  String get otpQrAdded => 'Аккаунт добавлен';

  @override
  String get settingsAccentColor => 'Акцентный цвет';

  @override
  String get accentPurple => 'Фиолетовый';

  @override
  String get accentIndigo => 'Индиго';

  @override
  String get accentBlue => 'Синий';

  @override
  String get accentTeal => 'Бирюзовый';

  @override
  String get accentGreen => 'Зелёный';

  @override
  String get accentOrange => 'Оранжевый';

  @override
  String get accentRed => 'Красный';

  @override
  String get accentPink => 'Розовый';

  @override
  String get syncErrorNetwork =>
      'Устройство недоступно. Проверьте, что оба устройства в одной сети.';

  @override
  String get syncErrorTimeout =>
      'Устройство не ответило вовремя. Попробуйте снова.';

  @override
  String get syncErrorProtocol =>
      'Устройство прислало некорректный ответ. Обновите SafeBox на обоих устройствах.';

  @override
  String get syncErrorCrypto =>
      'Не удалось установить защищённый канал. Выполните сопряжение заново.';

  @override
  String get syncErrorStorage =>
      'Не удалось сохранить список сопряжённых устройств.';

  @override
  String get syncErrorNotRunning =>
      'Синхронизация недоступна, пока хранилище заблокировано.';

  @override
  String get syncErrorNotTrusted =>
      'Устройство ещё не сопряжено. Сначала сравните коды безопасности.';

  @override
  String get syncErrorPairingExpired =>
      'Время сопряжения истекло. Начните заново.';

  @override
  String get syncErrorPairingRejected =>
      'Сопряжение отклонено на другом устройстве.';

  @override
  String get syncErrorPairingBusy =>
      'Слишком много незавершённых запросов сопряжения. Подождите минуту.';

  @override
  String get syncErrorSasMismatch =>
      'Коды безопасности не совпали. Сопряжение отменено для защиты от атаки.';

  @override
  String get syncErrorNoSession =>
      'Защищённая сессия закрыта на другом устройстве. Переподключение.';

  @override
  String get syncErrorUnknown => 'Синхронизация не удалась. Попробуйте снова.';

  @override
  String get syncResultStubOk =>
      'Защищённое соединение установлено. Обмен данными — в следующем обновлении.';

  @override
  String get syncResultCancelled => 'Синхронизация отменена.';

  @override
  String get syncResultNoPairedDevices =>
      'В этой сети нет сопряжённых устройств.';

  @override
  String get syncResultOk => 'Синхронизация завершена.';

  @override
  String get syncResultConflicts =>
      'Синхронизация завершена. Часть записей изменялась на обоих устройствах — оставлена более новая версия, вторая сохранена в истории.';

  @override
  String get syncErrorBusy =>
      'Синхронизация уже выполняется. Дождитесь завершения.';

  @override
  String get syncErrorTooLarge =>
      'Пакет данных слишком большой. Попробуйте синхронизировать снова.';

  @override
  String get syncErrorInterrupted =>
      'Соединение прервано во время синхронизации. Изменения сохранены — повторите позже.';

  @override
  String get historyActionConflict => 'Конфликт синхронизации';

  @override
  String syncConflictWinner(String device) {
    return 'Оставлена версия с устройства $device';
  }

  @override
  String get historyActionUpdated => 'Изменено';

  @override
  String get historyActionDeleted => 'Удалено';

  @override
  String get syncPeersEmpty =>
      'Устройства не найдены. Оба должны быть разблокированы и в одной сети.';

  @override
  String get syncPair => 'Сопрячь';

  @override
  String get syncSync => 'Синхр.';

  @override
  String get syncSendOnly => 'Только отправить';

  @override
  String get syncForget => 'Забыть устройство';

  @override
  String get syncPaired => 'сопряжено';

  @override
  String get syncNotPaired => 'не сопряжено';

  @override
  String get syncPairingTitle => 'Сопряжение';

  @override
  String get syncPairingIncoming => 'Входящий запрос сопряжения';

  @override
  String get syncPairingOutgoing => 'Ожидание второго устройства';

  @override
  String get syncPairingCode => 'Код безопасности';

  @override
  String get syncPairingCompare =>
      'Подтверждайте, только если на обоих устройствах одинаковый код.';

  @override
  String get syncPairingApprove => 'Коды совпали';

  @override
  String get syncPairingReject => 'Отмена';

  @override
  String get syncPairedOk => 'Устройство сопряжено.';

  @override
  String get syncDeviceForgotten => 'Устройство удалено из доверенных.';

  @override
  String get syncRestarted => 'Служба синхронизации перезапущена.';

  @override
  String get syncReportApplied => 'Применено';

  @override
  String get syncReportSkipped => 'Пропущено';

  @override
  String get syncReportPurged => 'Удалено';

  @override
  String get syncRestart => 'Перезапуск';

  @override
  String get syncLogs => 'Логи';

  @override
  String get debugLogsTitle => 'Логи';

  @override
  String get debugLogsClear => 'Очистить';

  @override
  String get debugLogsEmpty => 'Записей нет';

  @override
  String syncPairingTimeLeft(int seconds) {
    return 'Осталось $seconds с';
  }

  @override
  String get syncErrorTrustRevoked =>
      'Другое устройство отменило сопряжение. Для синхронизации выполните сопряжение заново.';

  @override
  String get syncPairingCancelled => 'Сопряжение отменено.';

  @override
  String get syncPairingAutoEstablished =>
      'Устройство уже нам доверяет — сопряжение установлено сразу.';

  @override
  String get historyActionAddedBySync => 'Добавлено синхронизацией';

  @override
  String get historyActionUpdatedBySync => 'Изменено синхронизацией';

  @override
  String get historyActionDeletedBySync => 'Удалено синхронизацией';

  @override
  String syncReportImported(int count) {
    return 'Добавлено: $count';
  }

  @override
  String syncReportUpdated(int count) {
    return 'Обновлено: $count';
  }

  @override
  String syncReportDeleted(int count) {
    return 'Удалено: $count';
  }

  @override
  String syncReportSkippedSelf(int count) {
    return 'Свои (эхо): $count';
  }

  @override
  String syncReportSkippedDuplicate(int count) {
    return 'Дубликаты: $count';
  }

  @override
  String get syncReportTitle => 'Отчёт синхронизации';

  @override
  String get syncReportConflicts => 'Конфликты';

  @override
  String syncReportPushed(int count) {
    return 'Отправлено: $count';
  }

  @override
  String get trayOpen => 'Открыть';

  @override
  String get trayLock => 'Заблокировать';

  @override
  String get trayExit => 'Выход';

  @override
  String get settingsCloseToTray => 'Сворачивать в трей при закрытии';

  @override
  String get settingsCloseToTrayHint =>
      'Крестик скрывает окно в трей; выход — через меню трея';

  @override
  String get syncNotificationCompleteTitle => 'Синхронизация завершена';

  @override
  String syncNotificationCompleteTitlePeer(String peer) {
    return 'Синхронизация с $peer завершена';
  }

  @override
  String syncNotificationCompleteBody(int imported, int updated, int deleted) {
    return 'Импортировано: $imported · Обновлено: $updated · Удалено: $deleted';
  }

  @override
  String get syncNotificationErrorTitle => 'Ошибка синхронизации';

  @override
  String get settingsScreenshotProtection => 'Защита от скриншотов';

  @override
  String get settingsScreenshotProtectionHint =>
      'Скриншоты и запись экрана блокируются, содержимое скрыто в недавних приложениях';

  @override
  String get securityAnalysisTitle => 'Анализ безопасности';

  @override
  String securityTotalItems(int count) {
    return 'Проверено записей: $count';
  }

  @override
  String get securitySectionWeak => 'Слабые пароли';

  @override
  String get securitySectionReused => 'Повторяющиеся пароли';

  @override
  String get securitySectionCompromised => 'Найдены в известных утечках';

  @override
  String get securitySectionOld => 'Старше 180 дней';

  @override
  String get securityGoToEdit => 'Изменить';

  @override
  String get securityRecommendationsTitle => 'Рекомендации';

  @override
  String get securityRecWeak =>
      'Используйте длинные пароли с разным регистром, цифрами и символами.';

  @override
  String get securityRecReused =>
      'Не используйте один и тот же пароль на разных сайтах.';

  @override
  String get securityRecCompromised =>
      'Немедленно смените пароли, встречающиеся в публичных базах утечек.';

  @override
  String get securityRecOld =>
      'Меняйте пароли критичных сервисов не реже раза в полгода.';

  @override
  String get settingsSecurityAnalysis => 'Анализ безопасности';

  @override
  String get retry => 'Повторить';

  @override
  String securityGoodPasswords(int good, int total) {
    return '$good из $total в безопасности';
  }

  @override
  String get loginWrongPassword => 'Неверный пароль';

  @override
  String loginLockedOut(String time) {
    return 'Слишком много попыток. Повторите через $time';
  }

  @override
  String loginRetrySeconds(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds секунды',
      many: '$seconds секунд',
      few: '$seconds секунды',
      one: '$seconds секунду',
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
      other: 'Осталось $count попытки до блокировки',
      many: 'Осталось $count попыток до блокировки',
      few: 'Осталось $count попытки до блокировки',
      one: 'Осталась $count попытка до блокировки',
    );
    return '$_temp0';
  }

  @override
  String get masterPasswordStrengthWeak => 'Слабый';

  @override
  String get masterPasswordStrengthMedium => 'Средний';

  @override
  String get masterPasswordStrengthStrong => 'Надёжный';

  @override
  String get masterPasswordWeakWarning =>
      'Ваш пароль слишком простой. Рекомендуем использовать 12+ символов с цифрами и спецсимволами';

  @override
  String get settingsMasterPasswordWeak => 'Мастер-пароль слишком простой';

  @override
  String get settingsMasterPasswordWeakHint =>
      'Рекомендуем 12+ символов с цифрами и спецсимволами';

  @override
  String get settingsMasterPasswordWeakAction => 'Сменить пароль';

  @override
  String get vaultAddEntry => 'Добавить';

  @override
  String get searchAction => 'Поиск';

  @override
  String get commandPaletteHint => 'Поиск по всем записям…';

  @override
  String get commandPaletteEmptyQueryTitle => 'Быстрый поиск';

  @override
  String get commandPaletteEmptyQueryDescription =>
      'Введите название, логин, URL или тег. Секреты не индексируются.';

  @override
  String get commandPaletteNoResultsTitle => 'Ничего не найдено';

  @override
  String get commandPaletteNoResultsDescription => 'Попробуйте другой запрос.';

  @override
  String get commandPaletteLoadError => 'Не удалось загрузить записи';

  @override
  String get commandPaletteCloseHint => 'Esc — закрыть';

  @override
  String get vaultTypePassword => 'Пароль';

  @override
  String get vaultTypeCard => 'Карта';

  @override
  String get vaultTypeNote => 'Заметка';

  @override
  String get vaultTypeIdentity => 'Личность';

  @override
  String get vaultTypeOtp => 'OTP';

  @override
  String get integrityCheckTitle => 'Проверка целостности';

  @override
  String get integrityCheckSubtitle => 'Диагностика файлов хранилища';

  @override
  String get integrityRerun => 'Перезапустить проверку';

  @override
  String integritySummary(int ok, int total) {
    return 'Успешно: $ok из $total';
  }

  @override
  String integrityFailedCount(int count) {
    return 'Ошибок: $count';
  }

  @override
  String integrityWarningCount(int count) {
    return 'Предупреждений: $count';
  }

  @override
  String get integrityLoadError => 'Не удалось выполнить проверку';

  @override
  String get integrityStatusOk => 'ОК';

  @override
  String get integrityStatusWarning => 'Внимание';

  @override
  String get integrityStatusFailed => 'Ошибка';

  @override
  String get integrityStatusSkipped => 'Пропущено';

  @override
  String get integrityReasonLocked => 'Хранилище заблокировано';

  @override
  String get integrityReasonMissing => 'Файл отсутствует';

  @override
  String get integrityReasonUnused => 'Не используется';

  @override
  String get integrityReasonEmpty => 'Файл пуст';

  @override
  String get integrityReasonReadFailed => 'Не удалось прочитать файл';

  @override
  String get integrityReasonDecryptFailed => 'Не удалось расшифровать';

  @override
  String get integrityReasonJsonInvalid => 'Некорректный JSON';

  @override
  String get integrityReasonBackupUsed =>
      'Основной файл повреждён, читается резервная копия';

  @override
  String get integrityReasonMetaInvalid => 'Некорректные метаданные vault';

  @override
  String get integrityReasonMacInvalid => 'Подпись файла не совпадает';

  @override
  String get integrityReasonKeystoreUnavailable =>
      'Системное хранилище ключей недоступно';

  @override
  String get integrityReasonNotInitialized => 'Ещё не инициализировано';

  @override
  String get integrityReasonTampered =>
      'Файл удалён при существующем ключе подписи';

  @override
  String get integrityReasonOrphanTemp => 'Остаточный временный файл';

  @override
  String get integrityReasonBackupPresent => 'Резервная копия .bak';

  @override
  String get masterPasswordReminderTitle => 'Пора сменить мастер-пароль';

  @override
  String masterPasswordReminderMessage(int days) {
    return 'Мастер-пароль не менялся $days дн. Регулярная смена снижает риск компрометации.';
  }

  @override
  String masterPasswordReminderWeakMessage(int days) {
    return 'Мастер-пароль слабый и не менялся $days дн. Смените его как можно скорее.';
  }

  @override
  String get masterPasswordReminderChange => 'Сменить пароль';

  @override
  String get masterPasswordReminderLater => 'Позже';

  @override
  String get settingsExportArchive => 'Экспорт в архив';

  @override
  String get exportArchiveTitle => 'Экспорт в зашифрованный архив';

  @override
  String get exportArchivePassword => 'Пароль архива';

  @override
  String get exportArchivePasswordRepeat => 'Повторите пароль архива';

  @override
  String get exportArchivePasswordHint =>
      'Пароль архива не связан с мастер-паролем. Запомните его — восстановления нет.';

  @override
  String get exportArchiveConfirm => 'Экспортировать';

  @override
  String exportArchiveDone(int count, String fileName) {
    return 'Экспортировано $count записей в $fileName';
  }

  @override
  String get settingsClearDataHint => 'Удалить все записи, настройки и ключи';

  @override
  String get resetDataTitle => 'Очистить данные';

  @override
  String get resetDataWarning =>
      'Будут безвозвратно удалены все записи и история, мастер-пароль и мнемоника, настройки, сопряжённые устройства и состояние синхронизации. Отменить это невозможно.';

  @override
  String get resetDataBackupHint =>
      'Убедитесь, что у вас есть recovery-kit или экспорт: восстановить данные будет нечем.';

  @override
  String get resetDataPhrase => 'УДАЛИТЬ';

  @override
  String resetDataConfirmLabel(String phrase) {
    return 'Введите $phrase для подтверждения';
  }

  @override
  String get resetDataPhraseMismatch => 'Фраза не совпадает';

  @override
  String get resetDataAction => 'Удалить всё';

  @override
  String get resetDataFailed => 'Не удалось очистить данные';

  @override
  String get secureFieldHint =>
      'Защищённый ввод: подсказки и обучение отключены';

  @override
  String get detailSelectTitle =>
      'Выберите элемент, чтобы просмотреть и изменить его здесь';

  @override
  String get generatorModePassword => 'Пароль';

  @override
  String get generatorModePassphrase => 'Парольная фраза';

  @override
  String passphraseWordCount(int count) {
    return 'Количество слов: $count';
  }

  @override
  String passphraseEntropy(int bits) {
    return 'Энтропия ≈ $bits бит';
  }

  @override
  String get passphraseSeparator => 'Разделитель';

  @override
  String get passphraseSeparatorDash => 'Дефис (-)';

  @override
  String get passphraseSeparatorSpace => 'Пробел';

  @override
  String get passphraseSeparatorDot => 'Точка (.)';

  @override
  String get passphraseSeparatorComma => 'Запятая (,)';

  @override
  String get passphraseCapitalize => 'Заглавные буквы';

  @override
  String get passphraseAddNumber => 'Добавить цифру';

  @override
  String get syncQrShow => 'Показать QR';

  @override
  String get syncQrScan => 'Сканировать';

  @override
  String get syncQrImport => 'Импортировать QR-изображение';

  @override
  String get syncQrShowTitle => 'Сопряжение с QR-кодом';

  @override
  String get syncQrShowHint => 'Отсканируйте этот код на другом устройстве';

  @override
  String get syncQrRefresh => 'Обновить код';

  @override
  String get syncQrScanTitle => 'Сканирование QR-кода';

  @override
  String get syncQrScanHint => 'Наведите камеру на QR-код сопряжения SafeBox';

  @override
  String get syncQrImportTitle => 'Импорт QR-кода';

  @override
  String get syncQrImportHint =>
      'Выберите изображения с QR-кодом сопряжения SafeBox';

  @override
  String get syncQrImportPick => 'Выбрать изображения';

  @override
  String get syncQrInvalid => 'Недопустимый QR-код';

  @override
  String syncQrAlreadyPaired(String alias) {
    return 'Уже в паре с $alias';
  }

  @override
  String get syncQrKeyMismatch =>
      'Ключ устройства не соответствует доверенному ключу';

  @override
  String get syncQrFingerprintMismatch =>
      'Устройство по этому адресу не соответствует QR-коду';

  @override
  String get syncQrTorch => 'Переключить фонарик';

  @override
  String get syncQrTorchUnavailable => 'Фонарик недоступен';

  @override
  String get syncQrSwitchCamera => 'Переключить камеру';

  @override
  String get syncQrCameraError => 'Ошибка камеры';

  @override
  String get syncQrPermissionDenied => 'Отказано в разрешении камеры';

  @override
  String get syncQrUnsupported =>
      'Сканирование QR-кода не поддерживается на этом устройству';

  @override
  String get shareAction => 'Поделиться';

  @override
  String get shareTitle => 'Поделиться записью';

  @override
  String get shareKeyLabel => 'Ключ для расшифровки';

  @override
  String get shareCopyKey => 'Скопировать ключ';

  @override
  String get shareKeyCopied => 'Ключ скопирован';

  @override
  String shareWarning(int minutes) {
    return 'Передайте ключ отдельно от QR-кода. Код действует $minutes минут.';
  }

  @override
  String shareExpiresIn(String time) {
    return 'Истекает через $time';
  }

  @override
  String get shareClose => 'Закрыть';

  @override
  String get shareRetry => 'Повторить';

  @override
  String get shareGenerateFailed => 'Не удалось создать QR-код';

  @override
  String get shareTooLarge => 'Запись слишком большая для QR-кода';

  @override
  String get shareReceiveEntry => 'Получить запись по QR';

  @override
  String get shareReceiveTitle => 'Получить запись по QR';

  @override
  String get shareKeyField => 'Ключ расшифровки';

  @override
  String get shareScanQr => 'Сканировать QR';

  @override
  String get shareScanTitle => 'Сканирование QR';

  @override
  String get shareQrCaptured => 'QR-код получен';

  @override
  String get shareQrDataField => 'Данные QR-кода (base64)';

  @override
  String get shareUseQrData => 'Использовать данные';

  @override
  String get shareDecrypt => 'Расшифровать';

  @override
  String get sharePreviewTitle => 'Предпросмотр';

  @override
  String get shareSave => 'Сохранить';

  @override
  String get shareSaved => 'Запись сохранена';

  @override
  String get shareSaveFailed => 'Не удалось сохранить запись';

  @override
  String get shareExpired => 'Срок действия QR-кода истёк';

  @override
  String get shareWrongKey => 'Неверный ключ или повреждённый QR-код';

  @override
  String get shareInvalidQr => 'Некорректный QR-код';

  @override
  String get shareQrCameraError => 'Камера недоступна';

  @override
  String get shareTypePassword => 'Пароль';

  @override
  String get shareTypeCard => 'Карта';

  @override
  String get shareTypeNote => 'Заметка';

  @override
  String get shareTypeIdentity => 'Личные данные';

  @override
  String get shareTypeOtp => 'OTP-аккаунт';

  @override
  String get settingsExportCsv => 'Экспорт в CSV';

  @override
  String get settingsExportCsvHint => 'Пароли, карты, заметки, профили или OTP';

  @override
  String get settingsImportCsv => 'Импорт из CSV';

  @override
  String get settingsImportCsvHint =>
      'Добавить записи выбранного типа из файла';

  @override
  String get exportEntityType => 'Тип записей';

  @override
  String get importEntityType => 'Тип записей';

  @override
  String get entityTypePassword => 'Пароли';

  @override
  String get entityTypeCard => 'Карты';

  @override
  String get entityTypeNote => 'Заметки';

  @override
  String get entityTypeIdentity => 'Профили';

  @override
  String get entityTypeOtp => 'OTP';

  @override
  String get exportFieldSeparator => 'Разделитель полей CSV';

  @override
  String get exportSeparatorInvalid =>
      'Нельзя использовать кавычку или перенос строки';

  @override
  String get importArchiveTypeMismatch =>
      'Архив содержит другой тип записей. Выберите верный тип и повторите.';

  @override
  String get settingsExportArchiveHint =>
      'Выбранный тип записей в зашифрованный ZIP';

  @override
  String get exportArchiveWarning =>
      'Архив содержит записи выбранного типа. Пароль архива нельзя восстановить — храните его отдельно.';

  @override
  String get settingsImportArchive => 'Импорт из архива';

  @override
  String get settingsImportArchiveHint =>
      'Восстановить записи из зашифрованного архива';

  @override
  String get importArchiveTitle => 'Импорт из архива';

  @override
  String get importArchiveAnotherFile => 'Другой файл';

  @override
  String get importArchiveConfirm => 'Импортировать';

  @override
  String get importArchiveWrongPassword => 'Неверный пароль архива';

  @override
  String get importArchivePassword => 'Пароль архива';

  @override
  String get importArchivePasswordHint =>
      'Пароль, заданный при экспорте архива';

  @override
  String get importArchiveCorrupt =>
      'Архив повреждён или имеет неизвестный формат';

  @override
  String get importArchiveDragDrop =>
      'Перетащите ZIP-архив сюда или выберите файл';

  @override
  String get importArchivePickHint => 'Выберите ZIP-архив для импорта';

  @override
  String get sharePickQrImage => 'Выбрать изображение с QR-кодом';

  @override
  String get sharePickQrImageHint => 'Загрузите скриншот или фото QR-кода';

  @override
  String get shareQrDecodeFailed =>
      'Не удалось распознать QR-код на изображении';

  @override
  String get shareImagePickFailed => 'Не удалось загрузить изображение';

  @override
  String get securitySectionHibp => 'Обнаружено при утечке данных';

  @override
  String get securityHibpTitle => 'Проверьте наличие утечек данных';

  @override
  String get securityHibpDescription =>
      'Проверьте, не были ли раскрыты ваши пароли при известных утечках данных. Ваши пароли никогда не отправляются на сервер.';

  @override
  String get securityHibpCheckButton => 'Проверка на нарушения';

  @override
  String get securityHibpChecking => 'Проверка на нарушения...';

  @override
  String securityHibpProgress(int checked, int total) {
    return 'Проверено $checked из $total';
  }

  @override
  String securityHibpFound(int count) {
    return 'Найдено $count паролей при взломах';
  }

  @override
  String get securityHibpNetworkError =>
      'Ошибка сети. Не удалось проверить наличие утечек.';

  @override
  String get settingsHibpCheck => 'Проверить пароли на наличие утечек';

  @override
  String get settingsHibpCheckDescription =>
      'Автоматически проверяйте, не были ли ваши пароли раскрыты в результате утечек данных с помощью сервиса Have I Been Pwned';

  @override
  String get securityRecHibp =>
      'Немедленно смените пароли, обнаруженные в результате утечек данных';

  @override
  String get securityHibpCheckAgain => 'Проверить снова';

  @override
  String get securityHibpAllClear => 'Пароли в известных утечках не найдены.';

  @override
  String get securityChangePassword => 'Сменить пароль';

  @override
  String get auditLogTitle => 'Журнал безопасности';

  @override
  String get auditLogSubtitle => 'События входа, изменений и синхронизации';

  @override
  String get auditLogEmpty => 'Событий пока нет';

  @override
  String get auditLogLoadError => 'Не удалось загрузить журнал';

  @override
  String get auditLogLoadMore => 'Загрузить ещё';

  @override
  String get auditLogLoadMoreFailed => 'Не удалось загрузить следующие события';

  @override
  String get auditLogClear => 'Очистить журнал';

  @override
  String get auditLogClearConfirmTitle => 'Очистить журнал безопасности?';

  @override
  String get auditLogClearConfirmMessage =>
      'Все события будут удалены без возможности восстановления.';

  @override
  String get auditLogClearConfirm => 'Очистить';

  @override
  String get auditLogCleared => 'Журнал очищен';

  @override
  String get auditLogClearFailed => 'Не удалось очистить журнал';

  @override
  String get auditLogFilterLabel => 'Фильтр';

  @override
  String get auditLogFilterAll => 'Все';

  @override
  String get auditLogFilterLogins => 'Входы';

  @override
  String get auditLogFilterErrors => 'Ошибки';

  @override
  String get auditLogFilterChanges => 'Изменения';

  @override
  String get auditEventUnlockSuccess => 'Успешный вход';

  @override
  String get auditEventUnlockFailure => 'Неудачный вход';

  @override
  String get auditEventLockoutTriggered => 'Активирована блокировка';

  @override
  String get auditEventMasterPasswordCreated => 'Мастер-пароль создан';

  @override
  String get auditEventMasterPasswordChanged => 'Мастер-пароль изменён';

  @override
  String get auditEventBiometricsEnabled => 'Биометрия включена';

  @override
  String get auditEventBiometricsDisabled => 'Биометрия отключена';

  @override
  String get auditEventVaultCleared => 'Хранилище очищено';

  @override
  String get auditEventBackupCreated => 'Резервная копия создана';

  @override
  String get auditEventBackupRestored => 'Восстановление выполнено';

  @override
  String get auditEventEmergencyAccessActivated =>
      'Экстренный доступ активирован';

  @override
  String get auditEventSyncCompleted => 'Синхронизация завершена';

  @override
  String get auditEventSyncFailed => 'Ошибка синхронизации';

  @override
  String get auditEventCloudBackupCreated => 'Облачная резервная копия создана';

  @override
  String get auditEventCloudBackupRestored =>
      'Восстановление из облачной копии выполнено';

  @override
  String get auditEventCrossDeviceAutofillRequest =>
      'Запрос автозаполнения к другим устройствам';

  @override
  String get auditEventCrossDeviceAutofillResult =>
      'Результат поиска на других устройствах';

  @override
  String get auditEventCrossDeviceAutofillServed =>
      'Пароль передан другому устройству';

  @override
  String get auditEventUsbKeyCreated => 'Создан USB-ключ';

  @override
  String get auditEventUsbKeyDeleted => 'USB-ключ удалён';

  @override
  String get auditEventUsbUnlockSuccess => 'Вход по USB-ключу';

  @override
  String get auditEventUsbUnlockFailure => 'Неверный PIN USB-ключа';

  @override
  String get passwordsFilterAdvanced => 'Фильтры';

  @override
  String get passwordsFilterDateRange => 'Диапазон дат';

  @override
  String get passwordsFilterCreated => 'Создан';

  @override
  String get passwordsFilterUpdated => 'Изменён';

  @override
  String get passwordsFilterHasTotp => 'Только с TOTP';

  @override
  String get passwordsFilterStrength => 'Надёжность пароля';

  @override
  String get passwordsFilterStrengthAll => 'Все';

  @override
  String get passwordsFilterStrengthWeak => 'Слабые';

  @override
  String get passwordsFilterStrengthMedium => 'Средние';

  @override
  String get passwordsFilterStrengthStrong => 'Сильные';

  @override
  String get cardsFilterExpiring => 'Истекающие';

  @override
  String get cardsFilterAllBanks => 'Все банки';

  @override
  String get notesFilterNonEmpty => 'Непустые';

  @override
  String get notesFilterLengthAll => 'Все длины';

  @override
  String get notesFilterLengthShort => 'Короткие';

  @override
  String get notesFilterLengthLong => 'Длинные';

  @override
  String get identitiesFilterHasEmail => 'С email';

  @override
  String get identitiesFilterHasPhone => 'С телефоном';

  @override
  String get identitiesFilterHasPassport => 'С паспортом';

  @override
  String get otpFilterAllIssuers => 'Все эмитенты';

  @override
  String get otpFilterAlgorithmAll => 'Все алгоритмы';

  @override
  String get passwordsTotpOverwriteTitle => 'Перезаписать TOTP-секрет?';

  @override
  String get passwordsTotpOverwriteMessage =>
      'TOTP-секрет уже установлен. Заменить его на отсканированный?';

  @override
  String get passwordsTotpOverwriteConfirm => 'Перезаписать';

  @override
  String get qrScanDesktopUnavailable =>
      'Сканирование QR доступно только на мобильных устройствах';

  @override
  String get otpQrInvalidUri => 'Неверный QR-код. Ожидается otpauth://';

  @override
  String get otpQrUnsupportedType =>
      'Неподдерживаемый тип OTP. Поддерживается только TOTP';

  @override
  String get otpQrInvalidParams => 'Неверные параметры OTP';

  @override
  String get settingsBackupExport => 'Экспорт настроек';

  @override
  String get settingsBackupExportSubtitle =>
      'Тема, таймауты, генератор — без секретов';

  @override
  String get settingsBackupImport => 'Импорт настроек';

  @override
  String get settingsBackupImportSubtitle =>
      'Восстановить из файла копии настроек';

  @override
  String get settingsBackupExportSuccess => 'Настройки экспортированы';

  @override
  String get settingsBackupExportFailed =>
      'Не удалось экспортировать настройки';

  @override
  String get settingsBackupImportSuccess =>
      'Настройки восстановлены. Биометрия и состояние синхронизации сброшены для этого устройства.';

  @override
  String get settingsBackupImportSuccessOlder =>
      'Настройки восстановлены из старого формата копии. Отсутствующие значения заменены дефолтами.';

  @override
  String get settingsBackupImportUnsupported =>
      'Файл создан более новой версией SafeBox. Обновите приложение для импорта.';

  @override
  String get settingsBackupImportInvalid =>
      'Файл повреждён или не является копией настроек';

  @override
  String get settingsBackupImportIoError =>
      'Не удалось прочитать или записать файл';

  @override
  String get settingsBackupImportConfirmTitle => 'Заменить текущие настройки?';

  @override
  String get settingsBackupImportConfirmMessage =>
      'Текущие тема, таймауты и настройки генератора будут перезаписаны. Биометрия и состояние синхронизации не переносятся.';

  @override
  String get settingsBackupImportConfirmAction => 'Восстановить';

  @override
  String get settingsBackupSaveDialogTitle => 'Сохранить копию настроек';

  @override
  String get settingsBackupPickDialogTitle => 'Выберите файл копии настроек';

  @override
  String get settingsSecureKeyboardHint =>
      'Своя клавиатура приложения для секретных полей вместо системной. Системная клавиатура не видит ввод.';

  @override
  String get scanTitle => 'Сканировать QR';

  @override
  String get scanImportImage => 'Выбрать изображение с QR';

  @override
  String get scanTorch => 'Вспышка';

  @override
  String get scanSwitchCamera => 'Сменить камеру';

  @override
  String get scanTorchUnavailable => 'Вспышка недоступна';

  @override
  String get scanCameraError => 'Не удалось открыть камеру';

  @override
  String get scanUnrecognized => 'QR не распознан как данные SafeBox';

  @override
  String get scanConfirmSyncTitle => 'Запрос на синхронизацию';

  @override
  String get scanConfirmSyncBody =>
      'QR содержит запрос сопряжения с другим устройством. Начать сопряжение?';

  @override
  String get scanConfirmShareTitle => 'Приём записи';

  @override
  String get scanConfirmShareBody =>
      'QR содержит запись из другого хранилища. Принять её?';

  @override
  String get autofillSection => 'Автозаполнение';

  @override
  String get autofillEnable => 'Включить сервер автозаполнения';

  @override
  String get autofillEnableHint =>
      'Разрешить расширению браузера запрашивать пароли, пока хранилище разблокировано';

  @override
  String get autofillStatusTitle => 'Состояние';

  @override
  String get autofillStatusRunning => 'Сервер автозаполнения запущен';

  @override
  String get autofillStatusLocked =>
      'Хранилище заблокировано — автозаполнение приостановлено';

  @override
  String get autofillStatusDisabled => 'Автозаполнение выключено';

  @override
  String get autofillStatusError =>
      'Не удалось запустить сервер автозаполнения';

  @override
  String get autofillInstructions =>
      'Установите расширение SafeBox для Chrome, скачайте safebox_bridge и запустите скрипт регистрации (register_host.ps1 на Windows, register_host.sh на Linux). Замените <EXTENSION_ID> на ID из chrome://extensions.';

  @override
  String get autofillOpenFolder => 'Открыть папку bridge';

  @override
  String get autofillFolderError => 'Не удалось открыть папку';

  @override
  String get autofillCopyCommand => 'Скопировать команду регистрации';

  @override
  String get autofillCommandCopied => 'Команда скопирована';

  @override
  String get autostartEnable => 'Запускать SafeBox при старте системы';

  @override
  String get autostartEnableHint =>
      'Стартует в трее — автозаполнение работает без открытия приложения';

  @override
  String get legacyDisabledWarningTitle => 'Без восстановления';

  @override
  String get legacyWarningOk => 'Понятно';

  @override
  String get legacyKitNewSharesTitle => 'Новый комплект Digital Legacy';

  @override
  String get legacyKitNewSharesHint =>
      'Сохраните новые фрагменты и передайте их доверенным лицам. Старые фрагменты больше не действуют.';

  @override
  String get legacyKitDone => 'Готово';

  @override
  String get emergencyNotActive =>
      'Аварийное восстановление недоступно: период неактивности не истёк.';

  @override
  String get legacyDecisionTitle => 'Обновить Digital Legacy?';

  @override
  String get legacyDecisionMessage =>
      'Мастер-пароль изменён, старые фрагменты больше не подходят. Сгенерировать новый комплект или отключить Digital Legacy?';

  @override
  String get legacyRegenerateKit => 'Новый комплект';

  @override
  String get legacyDisableKit => 'Отключить';

  @override
  String get legacyDisabledNoRecovery =>
      'Digital Legacy отключён. Вы остались без аварийного восстановления.';

  @override
  String get kitRegenerationFailed =>
      'Не удалось сгенерировать новый комплект. Попробуйте ещё раз.';

  @override
  String get kitDisableFailed =>
      'Не удалось отключить Digital Legacy. Попробуйте ещё раз.';

  @override
  String undoPasswordsDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Удалено $count паролей',
      many: 'Удалено $count паролей',
      few: 'Удалено $count пароля',
      one: 'Удалён $count пароль',
    );
    return '$_temp0';
  }

  @override
  String undoCardsDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Удалено $count карт',
      many: 'Удалено $count карт',
      few: 'Удалено $count карты',
      one: 'Удалена $count карта',
    );
    return '$_temp0';
  }

  @override
  String undoNotesDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Удалено $count заметок',
      many: 'Удалено $count заметок',
      few: 'Удалено $count заметки',
      one: 'Удалена $count заметка',
    );
    return '$_temp0';
  }

  @override
  String undoIdentitiesDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Удалено $count личностей',
      many: 'Удалено $count личностей',
      few: 'Удалено $count личности',
      one: 'Удалена $count личность',
    );
    return '$_temp0';
  }

  @override
  String undoOtpsDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Удалено $count OTP-аккаунтов',
      many: 'Удалено $count OTP-аккаунтов',
      few: 'Удалено $count OTP-аккаунта',
      one: 'Удалён $count OTP-аккаунт',
    );
    return '$_temp0';
  }

  @override
  String get historyRestoreTitle => 'Восстановление';

  @override
  String historyRestoreProgress(int current, int total) {
    return 'Восстановление $current из $total…';
  }

  @override
  String get historyRestoreCancel => 'Отмена';

  @override
  String get historyRestoreCancelling => 'Отмена…';

  @override
  String historyRestoredCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Восстановлено $count записей',
      many: 'Восстановлено $count записей',
      few: 'Восстановлено $count записи',
      one: 'Восстановлена $count запись',
    );
    return '$_temp0';
  }

  @override
  String historyRestoreCancelled(int restored, int total) {
    return 'Отменено. Восстановлено $restored из $total';
  }

  @override
  String get settingsDeviceAlias => 'Имя устройства';

  @override
  String get settingsDeviceAliasHint => 'Отображается другим устройствам';

  @override
  String get moreActions => 'Ещё';

  @override
  String get settingsNavPanel => 'Панель навигации';

  @override
  String get settingsNavPanelHint => 'Выберите разделы для нижней панели';

  @override
  String get navPanelDialogHint =>
      'От 2 до 5 разделов. Остальные — в меню «Ещё».';

  @override
  String navPanelSelectedCount(int count, int max) {
    return 'Выбрано $count из $max';
  }

  @override
  String get settingsDeviceSection => 'Устройство';

  @override
  String get settingsDeviceIcon => 'Иконка устройства';

  @override
  String get settingsDeviceIconHint =>
      'Отображается при шеринге и синхронизации';

  @override
  String get deviceIconAuto => 'Авто';

  @override
  String get deviceIconPhone => 'Телефон';

  @override
  String get deviceIconTablet => 'Планшет';

  @override
  String get deviceIconLaptop => 'Ноутбук';

  @override
  String get deviceIconDesktop => 'Компьютер';

  @override
  String get deviceIconServer => 'Сервер';

  @override
  String get deviceIconWatch => 'Часы';

  @override
  String get deviceIconOther => 'Другое';

  @override
  String get settingsQrSharing => 'Шеринг по QR';

  @override
  String get settingsCsvTransfer => 'Импорт / Экспорт CSV';

  @override
  String get settingsCsvTransferHint =>
      'Незашифрованный формат для переноса записей';

  @override
  String get settingsArchives => 'Зашифрованные архивы';

  @override
  String get settingsArchivesHint => 'Экспорт и импорт с паролем';

  @override
  String get settingsConfigBackup => 'Резервная копия настроек';

  @override
  String get settingsConfigBackupHint =>
      'Экспорт и восстановление настроек приложения';

  @override
  String get settingsRepository => 'Репозиторий';

  @override
  String get settingsRepositoryHint => 'Исходный код на GitHub';

  @override
  String get settingsContacts => 'Контакты';

  @override
  String get settingsContactsHint => 'Связаться с разработчиком';

  @override
  String get settingsContactEmail => 'Email';

  @override
  String get settingsContactTelegram => 'Telegram';

  @override
  String get settingsContactWebsite => 'Сайт';

  @override
  String get settingsThirdPartyLicenses => 'Сторонние лицензии';

  @override
  String get settingsThirdPartyLicensesHint => 'Лицензии используемых пакетов';

  @override
  String get settingsLinkError => 'Не удалось открыть ссылку';

  @override
  String get settingsLicenseLoadError => 'Не удалось загрузить текст лицензии';

  @override
  String get settingsHotkeysSection => 'Горячие клавиши';

  @override
  String get hotkeysTitle => 'Горячие клавиши';

  @override
  String get hotkeysSubtitle => 'Глобальные и внутренние сочетания клавиш';

  @override
  String get hotkeyActionNewEntry => 'Новая запись';

  @override
  String get hotkeyActionFocusSearch => 'Фокус на поиск';

  @override
  String get hotkeyActionShowWindow => 'Показать окно';

  @override
  String get hotkeyActionGoBack => 'Назад';

  @override
  String get hotkeyChange => 'Изменить';

  @override
  String get hotkeyCurrent => 'Текущее';

  @override
  String get hotkeyNotAssigned => 'Не назначено';

  @override
  String get hotkeyReset => 'Сбросить по умолчанию';

  @override
  String get hotkeyResetConfirmTitle => 'Сбросить горячие клавиши?';

  @override
  String get hotkeyResetConfirmMessage =>
      'Все сочетания вернутся к значениям по умолчанию.';

  @override
  String get hotkeyRecordTitle => 'Нажмите сочетание клавиш';

  @override
  String get hotkeyRecordHint =>
      'Зажмите Ctrl, Alt, Shift или Win и нажмите клавишу. Esc — отмена.';

  @override
  String get hotkeyModifierRequired =>
      'Сочетание должно включать Ctrl, Alt или Win';

  @override
  String get hotkeyConflictTitle => 'Сочетание уже занято';

  @override
  String hotkeyConflictMessage(String action) {
    return 'Это сочетание уже используется для «$action». Поменять сочетания местами?';
  }

  @override
  String get hotkeySwap => 'Поменять';

  @override
  String get hotkeyOsRejected =>
      'Система отклонила сочетание. Возможно, оно занято другим приложением.';

  @override
  String get hotkeySaveFailed => 'Не удалось сохранить горячие клавиши';

  @override
  String hotkeyRegisterFailed(String actions) {
    return 'Не удалось зарегистрировать: $actions. Назначьте другое сочетание.';
  }

  @override
  String get legacyKitDecisionTitle => 'Цифровое наследие требует обновления';

  @override
  String get legacyKitDecisionMessage =>
      'Вы сменили мастер-пароль. Старые фрагменты восстановления (SSS) больше не подойдут к новому ключу. Необходимо обновить фрагменты или явно отключить аварийный доступ.';

  @override
  String get legacyKitDecisionUpdate => 'Обновить фрагменты';

  @override
  String get legacyKitDecisionDisable => 'Отключить аварийный доступ';

  @override
  String get legacyKitSharesTitle => 'Новые фрагменты восстановления';

  @override
  String get legacyKitSharesMessage =>
      'Сохраните эти новые фрагменты в надежных местах. Старые фрагменты больше недействительны.';

  @override
  String shareExpiresInSeconds(int seconds) {
    return 'Истекает через $seconds сек';
  }

  @override
  String get shareQrExpired => 'Код истёк';

  @override
  String get shareRefreshQr => 'Обновить QR';

  @override
  String shareWarningSeconds(int seconds) {
    return 'Код действует $seconds секунд. Не показывайте его посторонним.';
  }

  @override
  String get shareQrUsed => 'Код уже использован';

  @override
  String get cloudBackupTitle => 'Облачный бэкап';

  @override
  String get cloudBackupFolder => 'Папка для бэкапа';

  @override
  String get cloudBackupFolderNotSet => 'Не выбрана';

  @override
  String get cloudBackupRun => 'Сделать бэкап сейчас';

  @override
  String get cloudBackupRestore => 'Восстановить из бэкапа';

  @override
  String get cloudBackupLast => 'Последний бэкап';

  @override
  String get cloudBackupNever => 'Никогда';

  @override
  String get cloudBackupPasswordTitle => 'Пароль бэкапа';

  @override
  String get cloudBackupRestorePasswordTitle => 'Введите пароль бэкапа';

  @override
  String get cloudBackupPasswordHint =>
      'Этот пароль отличается от мастер-пароля. Он нигде не сохраняется. Запомните его, иначе вы не сможете восстановить бэкап.';

  @override
  String get cloudBackupPasswordTooShort =>
      'Пароль должен быть не короче 8 символов';

  @override
  String get cloudBackupSuccess => 'Бэкап успешно сохранён';

  @override
  String get cloudBackupRestoreConfirmTitle => 'Восстановить бэкап?';

  @override
  String get cloudBackupRestoreConfirmHint =>
      'Все текущие данные будут безвозвратно заменены данными из бэкапа.';

  @override
  String get cloudBackupRestoreSuccess => 'Бэкап успешно восстановлен';

  @override
  String get cloudBackupPasswordRequired => 'Введите пароль';

  @override
  String get cloudBackupSelectFile => 'Выбрать файл бэкапа';

  @override
  String get historyDeleteTitle => 'Удаление записей';

  @override
  String historyDeleteProgress(int processed, int total) {
    return 'Удалено $processed из $total...';
  }

  @override
  String get historyDeleteCancel => 'Отмена';

  @override
  String get historyDeleteCancelling => 'Отменяем...';

  @override
  String historyDeletedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Удалено $count записи',
      many: 'Удалено $count записей',
      few: 'Удалено $count записи',
      one: 'Удалена $count запись',
    );
    return '$_temp0';
  }

  @override
  String historyDeleteCancelled(int deleted, int total) {
    return 'Удаление отменено: удалено $deleted из $total';
  }

  @override
  String historyTodayAt(String time) {
    return 'Сегодня, $time';
  }

  @override
  String get crossDeviceAutofillEnable =>
      'Запрашивать пароли с других устройств';

  @override
  String get crossDeviceAutofillEnableHint =>
      'Если локально ничего не найдено, SafeBox спросит сопряжённые устройства в локальной сети.';

  @override
  String get crossDeviceAutofillRequireConfirmation =>
      'Требовать подтверждение';

  @override
  String get crossDeviceAutofillRequireConfirmationHint =>
      'Это устройство спросит вас, прежде чем отдать пароль сопряжённому устройству.';

  @override
  String get crossDeviceAutofillTimeoutLabel => 'Таймаут поиска';

  @override
  String get crossDeviceAutofillTimeoutHint =>
      'Фиксировано: 45 секунд на все устройства. Окно подтверждения на этом устройстве — 40 секунд.';

  @override
  String get crossDeviceAutofillConfirmationTitle => 'Запрос пароля';

  @override
  String crossDeviceAutofillConfirmationMessage(String peer, String host) {
    return '$peer запрашивает пароль для $host.';
  }

  @override
  String get crossDeviceAutofillConfirmationAllow => 'Разрешить';

  @override
  String get crossDeviceAutofillConfirmationDeny => 'Отклонить';

  @override
  String crossDeviceAutofillConfirmationTimeLeft(int seconds) {
    return 'Автоотказ через $seconds с';
  }

  @override
  String crossDeviceAutofillHostBody(String host) {
    return 'Сайт: $host';
  }

  @override
  String get crossDeviceAutofillSearchingTitle => 'Локально не найдено';

  @override
  String get crossDeviceAutofillSearchingBody => 'Ищу на других устройствах…';

  @override
  String get crossDeviceAutofillAddedLocally => 'Запись добавлена локально';

  @override
  String get crossDeviceAutofillTapAgain =>
      'Повторно нажмите поле ввода, чтобы использовать автозаполнение';

  @override
  String get crossDeviceAutofillNotFound => 'На других устройствах не найдено';

  @override
  String get crossDeviceAutofillDenied =>
      'Запрос отклонён на другом устройстве';

  @override
  String get crossDeviceAutofillNoAnswer =>
      'Не удалось получить ответ от других устройств';

  @override
  String get crossDeviceAutofillFailed =>
      'Не удалось выполнить поиск на других устройствах';

  @override
  String get crossDeviceAutofillUnavailable =>
      'Поиск на других устройствах недоступен';

  @override
  String get crossDeviceAutofillOpenApp =>
      'Откройте SafeBox, чтобы выполнить поиск на других устройствах';

  @override
  String get crossDeviceAutofillDisabled =>
      'Поиск на других устройствах выключен';

  @override
  String get syncErrorAutofillDenied =>
      'Другое устройство отклонило запрос пароля';

  @override
  String get crossDeviceAutofillLastLookup => 'Последний поиск';

  @override
  String get crossDeviceAutofillNever => 'ещё не выполнялся';

  @override
  String get crossDeviceAutofillReasonFound => 'найден';

  @override
  String get crossDeviceAutofillReasonDisabled => 'выключен';

  @override
  String get crossDeviceAutofillReasonLocked => 'хранилище заблокировано';

  @override
  String get crossDeviceAutofillReasonNoSession => 'нет сессии';

  @override
  String get crossDeviceAutofillReasonNotFound => 'не найдено';

  @override
  String get crossDeviceAutofillReasonDenied => 'отклонён';

  @override
  String get crossDeviceAutofillReasonTimeout => 'тайм-аут';

  @override
  String get crossDeviceAutofillReasonNetwork => 'сеть';

  @override
  String get crossDeviceAutofillReasonProtocol => 'ошибка протокола';

  @override
  String get crossDeviceAutofillReasonError => 'ошибка';

  @override
  String get crossDeviceAutofillBackgroundEnable => 'Принимать запросы в фоне';

  @override
  String get crossDeviceAutofillBackgroundEnableHint =>
      'Держит SafeBox запущенным с постоянным уведомлением, чтобы запросы доходили до свёрнутого приложения. При заблокированном хранилище пароли не передаются.';

  @override
  String get crossDeviceAutofillDesktopReceiverTitle => 'Приём запросов';

  @override
  String get crossDeviceAutofillDesktopReceiverHint =>
      'SafeBox принимает запросы, пока приложение запущено — достаточно свернуть его в трей.';

  @override
  String get crossDeviceAutofillIncomingLockedTitle => 'Запрос пароля отклонён';

  @override
  String crossDeviceAutofillIncomingLockedMessage(String peer, String host) {
    return '$peer запрашивал пароль для $host. Разблокируйте SafeBox, чтобы разрешить.';
  }

  @override
  String get loginWithUsbKey => 'Войти по USB-ключу';

  @override
  String get usbLoginTitle => 'Вход по USB-ключу';

  @override
  String get usbLoginAction => 'Разблокировать';

  @override
  String get usbLoginWrongPin => 'Неверный PIN';

  @override
  String get usbLoginMismatch =>
      'Этот USB-ключ не подходит к текущему хранилищу. Перезапишите его в настройках.';

  @override
  String get usbLoginNotFound => 'USB-ключ не найден. Подключите флешку снова.';

  @override
  String get usbLoginInvalid => 'Файл USB-ключа повреждён';

  @override
  String get usbLoginFailed => 'Не удалось войти по USB-ключу';

  @override
  String get usbPinLabel => 'PIN-код';

  @override
  String get usbPinRepeatLabel => 'Повторите PIN';

  @override
  String get usbPinInvalid => 'PIN — от 6 до 64 цифр';

  @override
  String get usbPinsDoNotMatch => 'PIN-коды не совпадают';

  @override
  String get usbKeySelectDrive => 'Флешка';

  @override
  String get usbKeyTitle => 'USB-ключ';

  @override
  String get usbKeyHint => 'Вход в хранилище по флешке и PIN-коду';

  @override
  String get usbKeyInProgress => 'В разработке';

  @override
  String get usbKeyCreate => 'Создать USB-ключ';

  @override
  String get usbKeyCreateTitle => 'Создание USB-ключа';

  @override
  String get usbKeyCreateAction => 'Создать';

  @override
  String get usbKeyRewrite => 'Перезаписать';

  @override
  String get usbKeyRewriteTitle => 'Перезапись USB-ключа';

  @override
  String get usbKeyRewriteWarning =>
      'Существующий файл ключа на этой флешке будет перезаписан.';

  @override
  String get usbKeyDelete => 'Удалить';

  @override
  String get usbKeyUnnamed => 'USB-ключ';

  @override
  String usbKeyCreatedAt(String date) {
    return 'Создан $date';
  }

  @override
  String get usbKeyLabelLabel => 'Метка флешки';

  @override
  String get usbKeyPickFolder => 'Выбрать папку';

  @override
  String get usbKeyNoDrives =>
      'Съёмные накопители не найдены. Вставьте флешку или выберите папку.';

  @override
  String get usbKeyCreatedMsg => 'USB-ключ создан';

  @override
  String get usbKeyRewrittenMsg => 'USB-ключ перезаписан';

  @override
  String get usbKeyDeletedMsg => 'USB-ключ удалён';

  @override
  String get usbKeyDeleteConfirmTitle => 'Удалить USB-ключ?';

  @override
  String usbKeyDeleteConfirm(String label) {
    return 'Файл ключа будет удалён с «$label». Вход по этой флешке станет невозможен.';
  }

  @override
  String get usbKeyWriteFailed =>
      'Не удалось записать USB-ключ. Проверьте флешку.';

  @override
  String get usbKeyDeleteFailed => 'Не удалось удалить USB-ключ';

  @override
  String get usbKeySessionLocked => 'Хранилище заблокировано';

  @override
  String get usbKeyRotationWarning =>
      'После восстановления хранилища с новой мнемоникой (ротация ключа) USB-ключ станет невалидным — его нужно перезаписать.';

  @override
  String get resetPasswordUsbKeyWarning =>
      'Если вы входите по USB-ключу: после этого сброса он станет невалидным. Перезапишите его в Настройках → Безопасность.';

  @override
  String get usbKeyGrantDrive => 'Выбрать USB-накопитель';

  @override
  String get securityAnalysisLoadError =>
      'Не удалось выполнить анализ безопасности';

  @override
  String get cloudBackupErrorStorage =>
      'Ошибка файловой системы. Проверьте папку резервных копий.';

  @override
  String get cloudBackupErrorDecrypt =>
      'Не удалось расшифровать копию: неверный пароль или повреждённый файл.';

  @override
  String get cloudBackupErrorGeneric =>
      'Операция с резервной копией не удалась.';

  @override
  String get notificationChannelSecurity => 'Безопасность';

  @override
  String get notificationChannelSecurityDescription => 'Утечки и слабые пароли';

  @override
  String get notificationChannelSync => 'Синхронизация';

  @override
  String get notificationChannelSyncDescription =>
      'Результаты обмена и запросы сопряжения';

  @override
  String get notificationChannelReminders => 'Напоминания';

  @override
  String get notificationChannelRemindersDescription =>
      'Мастер-пароль, резервные копии и аварийный доступ';

  @override
  String get autofillChannelConfirmDescription =>
      'Входящие запросы паролей от сопряжённых устройств';

  @override
  String get notificationHibpTitle => 'Обнаружены утечки';

  @override
  String notificationHibpBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Найдены утечки для $count паролей',
      many: 'Найдены утечки для $count паролей',
      few: 'Найдены утечки для $count паролей',
      one: 'Найдены утечки для $count пароля',
    );
    return '$_temp0';
  }

  @override
  String get notificationWeakReusedTitle => 'Проверка паролей';

  @override
  String notificationWeakOnlyBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Обнаружено $count слабых паролей',
      many: 'Обнаружено $count слабых паролей',
      few: 'Обнаружено $count слабых пароля',
      one: 'Обнаружен $count слабый пароль',
    );
    return '$_temp0';
  }

  @override
  String notificationReusedOnlyBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Обнаружено $count повторяющихся паролей',
      many: 'Обнаружено $count повторяющихся паролей',
      few: 'Обнаружено $count повторяющихся пароля',
      one: 'Обнаружен $count повторяющийся пароль',
    );
    return '$_temp0';
  }

  @override
  String notificationWeakReusedBody(int weak, int reused) {
    return 'Слабых паролей: $weak, повторяющихся: $reused';
  }

  @override
  String get notificationMasterPasswordTitle => 'Мастер-пароль';

  @override
  String notificationMasterPasswordAgeBody(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Мастер-пароль используется уже $days дней. Рекомендуется сменить',
      many: 'Мастер-пароль используется уже $days дней. Рекомендуется сменить',
      few: 'Мастер-пароль используется уже $days дня. Рекомендуется сменить',
      one: 'Мастер-пароль используется уже $days день. Рекомендуется сменить',
    );
    return '$_temp0';
  }

  @override
  String get notificationMasterPasswordWeakBody =>
      'Мастер-пароль слишком слабый. Рекомендуется сменить';

  @override
  String get notificationPairingTitle => 'Запрос на сопряжение';

  @override
  String notificationPairingBody(String device) {
    return 'Устройство $device запросило сопряжение';
  }

  @override
  String get notificationLegacyTitle => 'Аварийный доступ';

  @override
  String notificationLegacyInactivePart(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Вы не заходили $days дней',
      many: 'Вы не заходили $days дней',
      few: 'Вы не заходили $days дня',
      one: 'Вы не заходили $days день',
    );
    return '$_temp0';
  }

  @override
  String notificationLegacyWarningPart(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Аварийный доступ активируется через $days дней',
      many: 'Аварийный доступ активируется через $days дней',
      few: 'Аварийный доступ активируется через $days дня',
      one: 'Аварийный доступ активируется через $days день',
    );
    return '$_temp0';
  }

  @override
  String get notificationLegacyActivatedPart =>
      'Активирован режим аварийного доступа';

  @override
  String notificationSyncPushed(int count) {
    return 'отправлено $count';
  }

  @override
  String notificationSyncImported(int count) {
    return 'импортировано $count';
  }

  @override
  String notificationSyncUpdated(int count) {
    return 'обновлено $count';
  }

  @override
  String notificationSyncDeleted(int count) {
    return 'удалено $count';
  }

  @override
  String notificationSyncConflicts(int count) {
    return 'конфликты $count';
  }

  @override
  String get notificationCloudBackupTitle => 'Резервная копия';

  @override
  String notificationCloudBackupBody(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other:
          'Облачный бэкап не создавался $days дней. Рекомендуется сделать резервную копию',
      many:
          'Облачный бэкап не создавался $days дней. Рекомендуется сделать резервную копию',
      few:
          'Облачный бэкап не создавался $days дня. Рекомендуется сделать резервную копию',
      one:
          'Облачный бэкап не создавался $days день. Рекомендуется сделать резервную копию',
    );
    return '$_temp0';
  }

  @override
  String get notificationsOpenSettings => 'Открыть настройки';

  @override
  String get notificationsTitle => 'Уведомления';

  @override
  String get notificationsSubtitle => 'Категории, типы, периоды и тихие часы';

  @override
  String get notificationsGeneralSection => 'Общие';

  @override
  String get notificationsEnabled => 'Уведомления';

  @override
  String get notificationsCategorySecurity => 'Безопасность';

  @override
  String get notificationsCategorySecurityHint => 'Утечки и слабые пароли';

  @override
  String get notificationsCategorySync => 'Синхронизация';

  @override
  String get notificationsCategorySyncHint =>
      'Запросы сопряжения и итоги обмена';

  @override
  String get notificationsCategoryReminders => 'Напоминания';

  @override
  String get notificationsCategoryRemindersHint =>
      'Мастер-пароль, бэкап, аварийный доступ';

  @override
  String get notificationsTypesSecurity => 'Безопасность — типы';

  @override
  String get notificationsTypesSync => 'Синхронизация — типы';

  @override
  String get notificationsTypesReminders => 'Напоминания — типы';

  @override
  String get notificationTypeHibp => 'Обнаружены утечки (HIBP)';

  @override
  String get notificationTypeHibpHint =>
      'Также ставит метку рядом с записью в списке';

  @override
  String get notificationTypeWeakReused => 'Слабые и повторяющиеся пароли';

  @override
  String get notificationTypeWeakReusedHint => 'Сводка по результатам проверки';

  @override
  String get notificationTypeMasterPassword =>
      'Напоминание о смене мастер-пароля';

  @override
  String get notificationTypeMasterPasswordHint => 'Давность важнее слабости';

  @override
  String get notificationTypePairing => 'Запрос на сопряжение';

  @override
  String get notificationTypePairingHint => 'Только когда приложение в фоне';

  @override
  String get notificationTypeLegacyWarning => 'Приближение аварийного доступа';

  @override
  String get notificationTypeLegacyWarningHint =>
      'За 3 дня до активации, игнорирует тихие часы';

  @override
  String get notificationTypeLegacyActivation => 'Активация аварийного доступа';

  @override
  String get notificationTypeLegacyActivationHint =>
      'Критическое, игнорирует тихие часы';

  @override
  String get notificationTypeSyncCompleted => 'Завершение синхронизации';

  @override
  String get notificationTypeSyncCompletedHint =>
      'Только реальные изменения и только в фоне';

  @override
  String get notificationTypeCloudBackup => 'Напоминание об облачном бэкапе';

  @override
  String get notificationTypeCloudBackupHint =>
      'Только если выбрана папка бэкапа';

  @override
  String get notificationsPeriodsSection => 'Периоды проверок';

  @override
  String get notificationsHibpInterval => 'Проверка утечек (HIBP)';

  @override
  String get notificationsHibpIntervalHint =>
      'Выполняется только при разблокированном хранилище';

  @override
  String get notificationsWeakReusedInterval => 'Слабые и повторяющиеся пароли';

  @override
  String get notificationsMasterReminderPeriod => 'Напоминание о мастер-пароле';

  @override
  String get notificationsCloudBackupPeriod => 'Напоминание об облачном бэкапе';

  @override
  String get notificationsIntervalOff => 'Выключено';

  @override
  String notificationsEveryHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Каждые $hours часа',
      many: 'Каждые $hours часов',
      few: 'Каждые $hours часа',
      one: 'Каждый час',
    );
    return '$_temp0';
  }

  @override
  String notificationsEveryDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Раз в $days дней',
      many: 'Раз в $days дней',
      few: 'Раз в $days дня',
      one: 'Раз в $days день',
    );
    return '$_temp0';
  }

  @override
  String get notificationsQuietHoursSection => 'Тихие часы';

  @override
  String get notificationsQuietHours => 'Тихие часы';

  @override
  String get notificationsQuietHoursHint =>
      'Обычные уведомления в этот интервал не показываются';

  @override
  String get notificationsQuietHoursStart => 'Начало';

  @override
  String get notificationsQuietHoursEnd => 'Конец';

  @override
  String get notificationsQuietHoursCriticalHint =>
      'Не влияет на критические уведомления: приближение и активация аварийного доступа';

  @override
  String get notificationsChecksSection => 'Проверки вручную';

  @override
  String get notificationsRunHibp => 'Проверить утечки';

  @override
  String get notificationsRunWeakReused => 'Проверить слабые и повторяющиеся';

  @override
  String get notificationsRunReminders => 'Проверить напоминания';

  @override
  String get notificationsChecksHint =>
      'Проверки утечек и паролей требуют разблокированного хранилища';

  @override
  String get notificationsCheckDone => 'Проверка выполнена';

  @override
  String get notificationsCheckFailed => 'Не удалось выполнить проверку';

  @override
  String get notificationsUnlockRequired => 'Сначала разблокируйте хранилище';

  @override
  String get passwordLeakedBadge => 'Найден в утечке';

  @override
  String get passwordLeakedWarningTitle => 'Пароль найден в утечках';

  @override
  String get passwordLeakedWarningMessage =>
      'Этот пароль встречается в известных базах утечек. Рекомендуется сменить его.';

  @override
  String get passwordLeakedWarningAction => 'Сменить';

  @override
  String get vaultSearchHint => 'Поиск записей';

  @override
  String get vaultSearchClear => 'Очистить поиск';

  @override
  String get vaultFiltersTitle => 'Фильтры';

  @override
  String get vaultFiltersApply => 'Применить';

  @override
  String get vaultFiltersReset => 'Сбросить';

  @override
  String get vaultFilterSort => 'Сортировать';

  @override
  String get vaultFilterSortName => 'По имени';

  @override
  String get vaultFilterSortUpdated => 'По последнему изменению';

  @override
  String get vaultFilterSortStrength => 'По надёжности';

  @override
  String get vaultFilterTags => 'Теги';

  @override
  String get vaultFilterFavorites => 'Только избранное';

  @override
  String get vaultFilterStrength => 'Надежность пароля';

  @override
  String get vaultFilterStrengthAll => 'Любой';

  @override
  String get vaultFilterStrengthWeak => 'Слабый';

  @override
  String get vaultFilterStrengthMedium => 'Средний';

  @override
  String get vaultFilterStrengthStrong => 'Сильный';

  @override
  String get vaultFilterTotp => 'Двухфакторный код';

  @override
  String get vaultFilterTotpAny => 'Все';

  @override
  String get vaultFilterTotpWith => 'С кодом';

  @override
  String get vaultFilterTotpWithout => 'Без кода';

  @override
  String get vaultFilterDate => 'Диапазон дат';

  @override
  String get vaultFilterDateCreated => 'Дата создания';

  @override
  String get vaultFilterDateUpdated => 'Дата изменения';

  @override
  String get vaultFilterDateAny => 'Любой диапазон';

  @override
  String get vaultFilterDatePick => 'Выбрать';

  @override
  String get vaultFilterDateClear => 'Очистить диапазон';

  @override
  String get vaultFilterDateRangeTitle => 'Выбрать диапазон дат';

  @override
  String get vaultFilterDateRangeSave => 'Готово';

  @override
  String get vaultFilterDateFrom => 'Начало';

  @override
  String get vaultFilterDateTo => 'Конец';

  @override
  String get vaultFilterBank => 'Банк';

  @override
  String get vaultFilterIssuer => 'Издатель';

  @override
  String get vaultFilterAlgorithm => 'Алгоритм';

  @override
  String get vaultFilterLength => 'Объём текста';

  @override
  String get vaultFilterContacts => 'Контакты';

  @override
  String get vaultFilterOptions => 'Дополнительно';

  @override
  String get recoveryKitDownloadButton => 'Скачать Recovery Kit (PDF)';

  @override
  String get recoveryKitWarningTitle => 'Файл содержит секреты';

  @override
  String get recoveryKitWarningMessage =>
      'PDF будет содержать мнемонику и секретные фрагменты в открытом виде. Храните его отдельно от этого устройства и никому не передавайте. Безопаснее — распечатать и хранить в сейфе.';

  @override
  String get recoveryKitSaved => 'Recovery Kit сохранён';

  @override
  String get recoveryKitFailed => 'Не удалось создать Recovery Kit';

  @override
  String get recoveryKitPdfTitle => 'SafeBox — Recovery Kit';

  @override
  String recoveryKitPdfVersion(String version) {
    return 'Версия $version';
  }

  @override
  String recoveryKitPdfDevice(String device) {
    return 'Устройство: $device';
  }

  @override
  String recoveryKitPdfDate(String date) {
    return 'Создан: $date';
  }

  @override
  String get recoveryKitPdfInstructionsTitle => 'Как восстановить доступ';

  @override
  String get recoveryKitPdfMnemonicInstruction =>
      'Вариант 1 — мнемоника: на экране входа выберите «Забыли пароль», введите все слова по порядку и задайте новый мастер-пароль.';

  @override
  String recoveryKitPdfSssInstruction(int threshold, int total) {
    return 'Вариант 2 — секретные фрагменты (Digital Legacy): соберите минимум $threshold из $total фрагментов, откройте «Экстренное восстановление», отсканируйте или введите их и задайте новый мастер-пароль.';
  }

  @override
  String recoveryKitPdfMnemonicTitle(int count) {
    return 'Мнемоника ($count слов)';
  }

  @override
  String recoveryKitPdfSharesTitle(int threshold, int total) {
    return 'Фрагменты SSS: всего $total, нужно $threshold';
  }

  @override
  String recoveryKitPdfShareLabel(int index, int total) {
    return 'Фрагмент $index из $total';
  }

  @override
  String get recoveryKitPdfScanHint =>
      'Отсканируйте QR-код или введите значение ниже вручную.';

  @override
  String get recoveryKitPdfWarning =>
      'Храните этот файл отдельно от устройства. Не передавайте третьим лицам. Безопаснее — распечатать и хранить в сейфе.';

  @override
  String get settingsWindowsHello => 'Вход по Windows Hello';

  @override
  String get settingsWindowsHelloHint =>
      'Разблокировка SafeBox через Windows Hello (PIN или биометрия)';

  @override
  String get loginWithWindowsHello => 'Войти с Windows Hello';

  @override
  String get windowsHelloPromptEnable =>
      'Подтвердите Windows Hello, чтобы включить вход';

  @override
  String get windowsHelloPromptUnlock =>
      'Разблокируйте SafeBox через Windows Hello';

  @override
  String get notificationsPermissionDenied =>
      'Разрешение не выдано. Включите уведомления в настройках системы: Приложения → SafeBox → Уведомления.';

  @override
  String get notificationsEnabledHint => 'Утечки, синхронизация и напоминания.';

  @override
  String get navPanelOrderHint =>
      'Перетаскивайте разделы за ручку, чтобы изменить порядок.';

  @override
  String get navPanelAvailableSections => 'Доступные разделы';

  @override
  String get navPanelDragHandle => 'Переместить раздел';

  @override
  String get accessibilityAutofillEnable =>
      'Автозаполнение через специальные возможности';

  @override
  String get accessibilityAutofillEnableHint =>
      'Плавающая иконка SafeBox над полями пароля в других приложениях. Работает там, где системное автозаполнение недоступно.';

  @override
  String get accessibilityAutofillStatusTitle => 'Состояние сервиса';

  @override
  String get accessibilityAutofillStatusEnabled =>
      'Включён в системных настройках';

  @override
  String get accessibilityAutofillStatusDisabled =>
      'Выключен. Включите SafeBox в настройках специальных возможностей.';

  @override
  String get accessibilityAutofillStatusError =>
      'Не удалось получить статус сервиса. Нажмите, чтобы повторить.';

  @override
  String get accessibilityAutofillOpenSettings =>
      'Открыть настройки специальных возможностей';

  @override
  String get accessibilityAutofillDescription =>
      'Android требует разрешение специальных возможностей для плавающей иконки. SafeBox только определяет сфокусированные поля ввода и заполняет данные после выбора записи. Ваш ввод не записывается.';

  @override
  String get accessibilityAutofillToggleError =>
      'Не удалось сохранить настройку';

  @override
  String get settingsClipboardSection => 'Буфер обмена';

  @override
  String get clipboardClearEnabled => 'Очищать буфер после копирования';

  @override
  String get clipboardClearEnabledHint =>
      'Автоматически стирать sensitive-значения';

  @override
  String get clipboardClearSeconds => 'Очищать через';

  @override
  String clipboardSecondsFmt(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds секунд',
      few: '$seconds секунды',
      one: '$seconds секунду',
    );
    return '$_temp0';
  }

  @override
  String get clipboardClearMode => 'Режим очистки';

  @override
  String get clipboardModeSafe => 'Безопасный';

  @override
  String get clipboardModeAggressive => 'Агрессивный';

  @override
  String get clipboardModeSafeDesc =>
      'Проверять, что значение не менялось перед очисткой (в фоне на Android 10+ и на Wayland проверка недоступна)';

  @override
  String get clipboardModeAggressiveDesc =>
      'Всегда очищать буфер по таймеру (может затереть значения, скопированные другими приложениями)';

  @override
  String get clipboardWaylandWarning => 'Обнаружен Wayland';

  @override
  String get clipboardWaylandWarningHint =>
      'Очищаются только скопированные этим приложением значения; новые копии из других приложений отследить нельзя';

  @override
  String clipboardCopiedSensitive(int seconds) {
    return 'Скопировано. Буфер очистится через $seconds сек';
  }

  @override
  String get loginWithFace => 'Войти по лицу';

  @override
  String get loginWithFingerprint => 'Войти по отпечатку';

  @override
  String get loginWithBiometricsGeneric => 'Войти по биометрии';

  @override
  String get settingsFaceUnlock => 'Разблокировка лицом';

  @override
  String get settingsFingerprint => 'Вход по отпечатку';

  @override
  String get settingsBiometricsGeneric => 'Биометрический вход';

  @override
  String get otpLinkConfirmTitle => 'Добавить OTP-аккаунт из ссылки?';

  @override
  String get otpLinkAlreadyExists => 'Такой OTP-аккаунт уже есть';

  @override
  String get otpFieldType => 'Тип';

  @override
  String get otpTypeTotp => 'По времени (TOTP)';

  @override
  String get otpTypeHotp => 'По счётчику (HOTP)';

  @override
  String get otpFieldCounter => 'Счётчик';

  @override
  String get otpNextCode => 'Следующий код';

  @override
  String get settingsPrivacyCover => 'Скрывать содержимое при сворачивании';

  @override
  String get settingsPrivacyCoverHint =>
      'Показывать экран-заглушку вместо данных в переключателе приложений и при потере фокуса окна';

  @override
  String get privacyCoverHidden => 'Содержимое скрыто';

  @override
  String get securityPresetSection => 'Быстрая настройка безопасности';

  @override
  String get securityPresetSectionHint =>
      'Готовые профили защиты. Ручное изменение отдельных настроек переведёт уровень в «Свой».';

  @override
  String get securityPresetWeak => 'Слабый';

  @override
  String get securityPresetMedium => 'Средний';

  @override
  String get securityPresetStrong => 'Сильный';

  @override
  String get securityPresetCustom => 'Свой';

  @override
  String get securityPresetWeakHint => 'Минимум ограничений';

  @override
  String get securityPresetMediumHint => 'Баланс защиты и удобства';

  @override
  String get securityPresetStrongHint => 'Максимальная защита';

  @override
  String securityPresetCurrent(String preset) {
    return 'Текущий уровень: $preset';
  }

  @override
  String securityPresetConfirmTitle(String preset) {
    return 'Применить пресет «$preset»?';
  }

  @override
  String get securityPresetConfirmHint => 'Будут изменены следующие настройки:';

  @override
  String get securityPresetNoChanges =>
      'Настройки уже соответствуют этому пресету.';

  @override
  String get securityPresetApply => 'Применить';

  @override
  String securityPresetApplied(String preset) {
    return 'Пресет «$preset» применён';
  }

  @override
  String get securityPresetApplyError => 'Не удалось применить пресет';

  @override
  String get securityPresetBiometricsOffer =>
      'После применения будет предложено включить биометрию.';

  @override
  String get securityPresetBiometricsRemoveHint =>
      'Сохранённый пароль для биометрии будет удалён.';

  @override
  String get securityPresetFieldAutoLock => 'Автоблокировка';

  @override
  String get securityPresetFieldBiometrics => 'Биометрия';

  @override
  String get securityPresetFieldScreenshot => 'Защита скриншотов';

  @override
  String get securityPresetFieldPrivacyCover => 'Privacy-заглушка';

  @override
  String get securityPresetFieldClipboard => 'Очистка буфера обмена';

  @override
  String get securityPresetFieldCrossDevice => 'Cross-device autofill';

  @override
  String get securityPresetFieldCrossDeviceConfirmation =>
      'Подтверждение autofill';

  @override
  String get securityPresetFieldCrossDeviceBackground =>
      'Фоновый приём autofill';

  @override
  String get securityPresetFieldNotifications => 'Уведомления';

  @override
  String get securityPresetFieldWeakReused => 'Напоминания о слабых паролях';

  @override
  String get securityPresetOn => 'Вкл';

  @override
  String get securityPresetOff => 'Выкл';

  @override
  String get securityPresetNever => 'Никогда';

  @override
  String securityPresetMinutes(int minutes) {
    return '$minutes мин';
  }

  @override
  String securityPresetSeconds(int seconds) {
    return '$seconds с';
  }

  @override
  String get securityPresetNotificationsAll => 'Вкл (все категории)';

  @override
  String get settingsAdvancedSection => 'Расширенные настройки';

  @override
  String get settingsShowAdvanced => 'Показать расширенные настройки';

  @override
  String get settingsShowAdvancedHint =>
      'Уведомления, буфер обмена, autofill, хоткеи, устройство и другое';

  @override
  String get screenshotProtectionRestartTitle => 'Требуется перезапуск';

  @override
  String get screenshotProtectionRestartMessage =>
      'Изменение защиты скриншотов вступит в силу после перезапуска приложения.';

  @override
  String get screenshotProtectionRestartNow => 'Перезапустить';

  @override
  String get screenshotProtectionRestartLater => 'Позже';

  @override
  String get screenshotProtectionUnsupported =>
      'Защита скриншотов не поддерживается на этой платформе.';

  @override
  String get screenshotProtectionApplyError =>
      'Не удалось применить защиту скриншотов.';
}
