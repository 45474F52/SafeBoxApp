import 'dart:math';

import 'package:flutter/material.dart';

final class SecureKeyboard extends StatefulWidget {
  final TextEditingController textController;
  final VoidCallback? onBackspace;
  final VoidCallback? onDone;
  final bool obscureText;
  final int maxLength;
  final Color? backgroundColor;
  final Color? keyBackgroundColor;
  final Color? keyTextColor;
  final double? keyHeight;
  final double? keyWidth;
  final bool randomizeLayout;
  final Function(String)? onKeyPressed;

  const SecureKeyboard({
    super.key,
    required this.textController,
    this.onBackspace,
    this.onDone,
    this.obscureText = true,
    this.maxLength = 64,
    this.backgroundColor,
    this.keyBackgroundColor,
    this.keyTextColor,
    this.keyHeight,
    this.keyWidth,
    this.randomizeLayout = true,
    this.onKeyPressed,
  });

  @override
  State<StatefulWidget> createState() => _SecureKeyboardState();
}

enum KeyboardMode {
  letters,
  numbers,
  symbols,
}

final class _SecureKeyboardState extends State<SecureKeyboard> {
  late KeyboardMode _currentMode;
  late List<List<String>> _keyboardLayout;
  final Random _random = Random();
  bool _isUppercase = true;

  final Map<KeyboardMode, List<String>> _defaultKeys = {
    KeyboardMode.letters: [
      'Q', 'W', 'E', 'R', 'T', 'Y', 'U', 'I', 'O', 'P',
      'A', 'S', 'D', 'F', 'G', 'H', 'J', 'K', 'L',
      'Z', 'X', 'C', 'V', 'B', 'N', 'M',
    ],
    KeyboardMode.numbers: [
      '1', '2', '3', '4', '5', '6', '7', '8', '9', '0',
    ],
    KeyboardMode.symbols: [
      '!', '@', '#', r'$', '%', '^', '&', '*', '(', ')',
      '-', '_', '=', '+', '[', ']', '{', '}', '\\', '|',
      ';', ':', "'", '"', ',', '.', '<', '>', '/', '?',
    ],
  };

  @override
  void initState() {
    super.initState();
    _currentMode = KeyboardMode.numbers;
    _updateKeyboardLayout();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    
    final isTablet = screenWidth > 600;
    final isLandscape = 
        MediaQuery.of(context).orientation == Orientation.landscape;
    
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth;
        
        final double keyHeight = widget.keyHeight ?? 
            (isTablet ? 70 : (isLandscape ? 45 : 55));
        final double fontSize = (widget.keyWidth ?? 50) * 0.4;
        
        return Container(
          color: widget.backgroundColor ?? Colors.grey[900],
          padding: EdgeInsets.symmetric(
            vertical: isTablet ? 12 : 8, 
            horizontal: isTablet ? 8 : 4
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildModeSwitcher(isTablet),
              const SizedBox(height: 8),
              ..._buildKeyboardRows(availableWidth, keyHeight, fontSize),
              const SizedBox(height: 8),
              _buildBottomRow(keyHeight, fontSize),
            ],
          ),
        );
      },
    );
  }

  // ФИКС: Новый метод для расчёта гибкой ширины
  double _calculateKeyWidth(double availableWidth, int keysInRow) {
    // Отнимаем отступы: горизонтальные паддинги контейнера + отступы между клавишами
    final horizontalPadding = 8.0; // 4px слева + 4px справа
    final marginsBetweenKeys = (keysInRow - 1) * 6.0; // 3px с каждой стороны = 6px отступ между клавишами
    
    final usableWidth = availableWidth - horizontalPadding - marginsBetweenKeys;
    final calculatedWidth = usableWidth / keysInRow;
    
    // Ограничиваем размер, но не меньше 35px для маленьких экранов
    return calculatedWidth.clamp(35.0, 80.0);
  }

  void _updateKeyboardLayout() {
    List<String> keys = List.from(_getCurrentKeys());
    
    if (widget.randomizeLayout) {
      keys.shuffle(_random);
    }
    
    // ФИКС: Динамическое количество клавиш в строке в зависимости от режима
    final int maxKeysPerRow = _getMaxKeysPerRow();
    _keyboardLayout = [];
    
    for (int i = 0; i < keys.length; i += maxKeysPerRow) {
      int end = (i + maxKeysPerRow < keys.length) 
          ? i + maxKeysPerRow 
          : keys.length;
      _keyboardLayout.add(keys.sublist(i, end));
    }
    
    setState(() {});
  }

  List<String> _getCurrentKeys() {
    if (_currentMode == KeyboardMode.letters) {
      final keys = _defaultKeys[KeyboardMode.letters]!;
      return _isUppercase 
          ? keys.map((k) => k.toUpperCase()).toList()
          : keys.map((k) => k.toLowerCase()).toList();
    }
    return _defaultKeys[_currentMode]!;
  }

  int _getMaxKeysPerRow() {
    switch (_currentMode) {
      case KeyboardMode.letters:
        final screenWidth = MediaQuery.of(context).size.width;
        return screenWidth < 480 ? 6 : 8;
      case KeyboardMode.numbers:
        return 5; // 5 цифр в строке для удобства
      case KeyboardMode.symbols:
        // ФИКС: Для символов уменьшаем количество до 6-7
        final screenWidth = MediaQuery.of(context).size.width;
        return screenWidth < 480 ? 6 : 8;
    }
  }

  void _onKeyPressed(String key) {
    if (widget.textController.text.length < widget.maxLength) {
      final newText = widget.textController.text + key;
      widget.textController.value = TextEditingValue(
        text: newText,
        selection: TextSelection.collapsed(offset: newText.length),
      );
      widget.onKeyPressed?.call(key);
    }
  }

  void _onBackspace() {
    final text = widget.textController.text;
    if (text.isNotEmpty) {
      final newText = text.substring(0, text.length - 1);
      widget.textController.value = TextEditingValue(
        text: newText,
        selection: TextSelection.collapsed(offset: newText.length),
      );
      widget.onBackspace?.call();
    }
  }

  void _changeMode(KeyboardMode mode) {
    setState(() {
      _currentMode = mode;
      _isUppercase = true;
      _updateKeyboardLayout();
    });
  }

  void _toggleCase() {
    setState(() {
      _isUppercase = !_isUppercase;
      _updateKeyboardLayout();
    });
  }

  Widget _buildModeSwitcher(bool isTablet) {
    final buttonFontSize = isTablet ? 18.0 : 14.0;
    
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildModeButton('ABC', KeyboardMode.letters, buttonFontSize),
        _buildModeButton('123', KeyboardMode.numbers, buttonFontSize),
        _buildModeButton('#+=', KeyboardMode.symbols, buttonFontSize),
      ],
    );
  }

  Widget _buildModeButton(String label, KeyboardMode mode, double fontSize) {
    final isActive = _currentMode == mode;
    return Expanded(
      child: GestureDetector(
        onTap: () => _changeMode(mode),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isActive 
                ? Theme.of(context).colorScheme.primaryContainer
                : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildKeyboardRows(double availableWidth, double keyHeight, double fontSize) {
    List<Widget> rows = [];
    
    for (var rowKeys in _keyboardLayout) {
      final keysInRow = rowKeys.length;
      // ФИКС: Рассчитываем ширину для каждой конкретной строки
      final keyWidth = _calculateKeyWidth(availableWidth, keysInRow);
      
      rows.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: rowKeys.map((key) => 
              _buildKey(key, keyWidth, keyHeight, fontSize)
            ).toList(),
          ),
        ),
      );
    }
    return rows;
  }

  Widget _buildKey(String key, double width, double height, double fontSize) {
    return SizedBox(
      width: width,
      height: height,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        child: Material(
          color: widget.keyBackgroundColor ?? Colors.grey[800],
          borderRadius: BorderRadius.circular(8),
          child: InkWell(
            onTap: () => _onKeyPressed(key),
            borderRadius: BorderRadius.circular(8),
            child: Center(
              child: Text(
                key,
                style: TextStyle(
                  color: widget.keyTextColor ?? Colors.white,
                  fontSize: fontSize.clamp(14.0, 24.0),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomRow(double keyHeight, double fontSize) {
    final isTablet = MediaQuery.of(context).size.width > 600;
    final screenWidth = MediaQuery.of(context).size.width;
    
    // ФИКС: Адаптивная ширина нижних клавиш
    final double bottomKeyWidth = isTablet ? 90 : (screenWidth < 380 ? 55 : 70);
    
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        // Кнопка пробела (только в режиме букв)
        if (_currentMode == KeyboardMode.letters)
          Expanded(
            flex: 3,
            child: _buildSpecialKey(
              'Space',
              () => _onKeyPressed(' '),
              icon: Icons.space_bar,
              height: keyHeight,
              width: null,
              fontSize: fontSize,
            ),
          ),
        
        // Кнопка переключения регистра (только в режиме букв)
        if (_currentMode == KeyboardMode.letters)
          _buildSpecialKey(
            'Shift',
            _toggleCase,
            icon: Icons.arrow_upward,
            height: keyHeight,
            width: bottomKeyWidth,
            fontSize: fontSize,
          ),
        
        // Кнопка Backspace
        _buildSpecialKey(
          '⌫',
          _onBackspace,
          icon: Icons.backspace,
          height: keyHeight,
          width: bottomKeyWidth,
          fontSize: fontSize,
        ),
        
        // Кнопка Done/Enter
        _buildSpecialKey(
          '↵',
          () {
            widget.onDone?.call();
            FocusScope.of(context).unfocus();
          },
          icon: Icons.check,
          height: keyHeight,
          width: bottomKeyWidth,
          fontSize: fontSize,
        ),
      ],
    );
  }

  Widget _buildSpecialKey(
    String label, 
    VoidCallback onTap, 
    {IconData? icon, required double height, double? width, required double fontSize}
  ) {
    return Container(
      width: width ?? 70,
      height: height,
      margin: const EdgeInsets.symmetric(horizontal: 3),
      child: Material(
        color: widget.keyBackgroundColor?.withAlpha(178) ?? Colors.grey[700],
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Center(
            child: icon != null
                ? Icon(icon, color: Colors.white, size: fontSize + 2)
                : Text(
                    label,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: fontSize,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}