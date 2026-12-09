import 'package:material_ui/material_ui.dart';

/// Универсальный класс для работы с цветами приложения.
/// 
/// Все цвета автоматически адаптируются под светлую/тёмную тему.
/// Для изменения главного цвета приложения - измените [primaryColor] в [AppTheme].
class AppColors {
  AppColors._(); // Приватный конструктор

  // ==================== ФОНОВЫЕ ЦВЕТА ====================

  /// Основной фон экрана (Scaffold background)
  static Color getSurface(BuildContext context) {
    return Theme.of(context).colorScheme.surface;
  }

  /// Фон карточек и панелей
  static Color getCardBackground(BuildContext context) {
    return Theme.of(context).colorScheme.surfaceContainerHighest;
  }

  /// Фон полей ввода
  static Color getInputBackground(BuildContext context) {
    return Theme.of(context).colorScheme.surfaceContainerHighest;
  }

  /// Фон диалогов
  static Color getDialogBackground(BuildContext context) {
    return Theme.of(context).colorScheme.surface;
  }

  /// Фон для выделенных элементов (selected items)
  static Color getSelectedBackground(BuildContext context) {
    return Theme.of(context).colorScheme.primaryContainer.withAlpha(77);
  }

  // ==================== ЦВЕТА ТЕКСТА ====================

  /// Основной текст (заголовки, важный контент)
  static Color getTextPrimary(BuildContext context) {
    return Theme.of(context).colorScheme.onSurface;
  }

  /// Вторичный текст (подписи, описания)
  static Color getTextSecondary(BuildContext context) {
    return Theme.of(context).colorScheme.onSurfaceVariant;
  }

  /// Текст на акцентном фоне (кнопки, badges)
  static Color getTextOnPrimary(BuildContext context) {
    return Theme.of(context).colorScheme.onPrimary;
  }

  /// Текст на контейнере (primaryContainer)
  static Color getTextOnPrimaryContainer(BuildContext context) {
    return Theme.of(context).colorScheme.onPrimaryContainer;
  }

  /// Текст ошибок
  static Color getTextError(BuildContext context) {
    return Theme.of(context).colorScheme.error;
  }

  /// Текст на фоне ошибки
  static Color getTextOnErrorContainer(BuildContext context) {
    return Theme.of(context).colorScheme.onErrorContainer;
  }

  /// Disabled текст
  static Color getTextDisabled(BuildContext context) {
    return Theme.of(context).colorScheme.onSurface.withAlpha(97);
  }

  // ==================== ЦВЕТА ИКОНОК ====================

  /// Основная иконка
  static Color getIconPrimary(BuildContext context) {
    return Theme.of(context).colorScheme.onSurface;
  }

  /// Вторичная иконка
  static Color getIconSecondary(BuildContext context) {
    return Theme.of(context).colorScheme.onSurfaceVariant;
  }

  /// Иконка на акцентном фоне
  static Color getIconOnPrimary(BuildContext context) {
    return Theme.of(context).colorScheme.onPrimary;
  }

  /// Иконка на контейнере
  static Color getIconOnPrimaryContainer(BuildContext context) {
    return Theme.of(context).colorScheme.onPrimaryContainer;
  }

  /// Иконка ошибки
  static Color getIconError(BuildContext context) {
    return Theme.of(context).colorScheme.error;
  }

  /// Disabled иконка
  static Color getIconDisabled(BuildContext context) {
    return Theme.of(context).colorScheme.onSurface.withAlpha(97);
  }

  // ==================== АКЦЕНТНЫЕ ЦВЕТА ====================

  /// Главный акцентный цвет (кнопки, активные элементы)
  static Color getPrimary(BuildContext context) {
    return Theme.of(context).colorScheme.primary;
  }

  /// Фон акцентного контейнера
  static Color getPrimaryContainer(BuildContext context) {
    return Theme.of(context).colorScheme.primaryContainer;
  }

  /// Цвет успеха (зелёный)
  static Color getSuccess(BuildContext context) {
    // В тёмной теме зелёный может быть слишком ярким
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? Colors.green.shade400 : Colors.green.shade700;
  }

  /// Фон успеха
  static Color getSuccessContainer(BuildContext context) {
    return getSuccess(context).withAlpha(26);
  }

  /// Цвет предупреждения (оранжевый)
  static Color getWarning(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? Colors.orange.shade400 : Colors.orange.shade700;
  }

  /// Фон предупреждения
  static Color getWarningContainer(BuildContext context) {
    return getWarning(context).withAlpha(26);
  }

  /// Цвет ошибки (красный)
  static Color getError(BuildContext context) {
    return Theme.of(context).colorScheme.error;
  }

  /// Фон ошибки
  static Color getErrorContainer(BuildContext context) {
    return Theme.of(context).colorScheme.errorContainer;
  }

  /// Информационный цвет (синий)
  static Color getInfo(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? Colors.blue.shade400 : Colors.blue.shade700;
  }

  /// Фон информации
  static Color getInfoContainer(BuildContext context) {
    return getInfo(context).withAlpha(26);
  }

  // ==================== ГРАНИЦЫ И РАЗДЕЛИТЕЛИ ====================

  /// Основная граница
  static Color getBorder(BuildContext context) {
    return Theme.of(context).colorScheme.outline;
  }

  /// Лёгкая граница (для карточек)
  static Color getBorderLight(BuildContext context) {
    return Theme.of(context).colorScheme.outlineVariant;
  }

  /// Разделитель (Divider)
  static Color getDivider(BuildContext context) {
    return Theme.of(context).colorScheme.outlineVariant.withAlpha(128);
  }

  // ==================== ПРОГРЕСС-БАРЫ И ИНДИКАТОРЫ ====================

  /// Фон прогресс-бара
  static Color getProgressBackground(BuildContext context) {
    return Theme.of(context).colorScheme.surfaceContainerHighest;
  }

  /// Трек слайдера
  static Color getSliderTrack(BuildContext context) {
    return Theme.of(context).colorScheme.surfaceContainerHighest;
  }

  // ==================== ТЕНИ И ОВЕРЛЕИ ====================

  /// Тень для карточек
  static Color getShadow(BuildContext context) {
    return Colors.black.withAlpha(26);
  }

  /// Оверлей для модалок
  static Color getScrim(BuildContext context) {
    return Theme.of(context).colorScheme.scrim;
  }

  // ==================== СПЕЦИАЛЬНЫЕ МЕТОДЫ ====================

  /// Получить цвет с прозрачностью
  static Color withAlpha(BuildContext context, Color color, int alpha) {
    return color.withAlpha(alpha);
  }

  /// Получить адаптивный цвет (разный для светлой/тёмной темы)
  static Color getAdaptiveColor(
    BuildContext context, {
    required Color light,
    required Color dark,
  }) {
    return Theme.of(context).brightness == Brightness.dark ? dark : light;
  }

  /// Получить цвет для strength indicator (пароли)
  static Color getPasswordStrengthColor(double strength) {
    if (strength >= 0.8) return Colors.green;
    if (strength >= 0.5) return Colors.orange;
    return Colors.red;
  }

  /// Получить цвет для таймера OTP
  static Color getOtpTimerColor(int secondsLeft) {
    if (secondsLeft < 5) return Colors.red;
    if (secondsLeft < 10) return Colors.orange;
    if (secondsLeft < 15) return Colors.amber;
    return Colors.green;
  }
}

/// Extension для удобного доступа к цветам из BuildContext
extension AppColorsExtension on BuildContext {
  AppColorsHelper get colors => AppColorsHelper(this);
}

/// Helper класс для ещё более удобного использования
class AppColorsHelper {
  final BuildContext _context;
  AppColorsHelper(this._context);

  // Фоны
  Color get surface => AppColors.getSurface(_context);
  Color get cardBackground => AppColors.getCardBackground(_context);
  Color get inputBackground => AppColors.getInputBackground(_context);
  Color get dialogBackground => AppColors.getDialogBackground(_context);
  Color get selectedBackground => AppColors.getSelectedBackground(_context);

  // Текст
  Color get textPrimary => AppColors.getTextPrimary(_context);
  Color get textSecondary => AppColors.getTextSecondary(_context);
  Color get textOnPrimary => AppColors.getTextOnPrimary(_context);
  Color get textOnPrimaryContainer => AppColors.getTextOnPrimaryContainer(_context);
  Color get textError => AppColors.getTextError(_context);
  Color get textOnErrorContainer => AppColors.getTextOnErrorContainer(_context);
  Color get textDisabled => AppColors.getTextDisabled(_context);

  // Иконки
  Color get iconPrimary => AppColors.getIconPrimary(_context);
  Color get iconSecondary => AppColors.getIconSecondary(_context);
  Color get iconOnPrimary => AppColors.getIconOnPrimary(_context);
  Color get iconOnPrimaryContainer => AppColors.getIconOnPrimaryContainer(_context);
  Color get iconError => AppColors.getIconError(_context);
  Color get iconDisabled => AppColors.getIconDisabled(_context);

  // Акценты
  Color get primary => AppColors.getPrimary(_context);
  Color get primaryContainer => AppColors.getPrimaryContainer(_context);
  Color get success => AppColors.getSuccess(_context);
  Color get successContainer => AppColors.getSuccessContainer(_context);
  Color get warning => AppColors.getWarning(_context);
  Color get warningContainer => AppColors.getWarningContainer(_context);
  Color get error => AppColors.getError(_context);
  Color get errorContainer => AppColors.getErrorContainer(_context);
  Color get info => AppColors.getInfo(_context);
  Color get infoContainer => AppColors.getInfoContainer(_context);

  // Границы
  Color get border => AppColors.getBorder(_context);
  Color get borderLight => AppColors.getBorderLight(_context);
  Color get divider => AppColors.getDivider(_context);

  // Прогресс
  Color get progressBackground => AppColors.getProgressBackground(_context);
  Color get sliderTrack => AppColors.getSliderTrack(_context);

  // Тени
  Color get shadow => AppColors.getShadow(_context);
  Color get scrim => AppColors.getScrim(_context);
}