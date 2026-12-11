import 'package:material_ui/material_ui.dart';

/// In-app клавиатура: ввод идёт мимо системного IME.
/// Dumb-виджет: только символы и callbacks. Фокус не забирает
/// (canRequestFocus: false) — поле остаётся сфокусированным.
class SecureKeyboard extends StatefulWidget {
  const SecureKeyboard({
    super.key,
    required this.onChar,
    required this.onBackspace,
    required this.onDone,
  });

  final ValueChanged<String> onChar;
  final VoidCallback onBackspace;
  final VoidCallback onDone;

  @override
  State<SecureKeyboard> createState() => _SecureKeyboardState();
}

enum _KeyboardPage { letters, symbols, symbolsExtra }

class _SecureKeyboardState extends State<SecureKeyboard> {
  static const _keyHeight = 44.0;
  static const _keyRadius = 8.0;
  static const _keyGap = 2.0;

  static const _digits = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '0'];
  static const _rowQ = ['q', 'w', 'e', 'r', 't', 'y', 'u', 'i', 'o', 'p'];
  static const _rowA = ['a', 's', 'd', 'f', 'g', 'h', 'j', 'k', 'l'];
  static const _rowZ = ['z', 'x', 'c', 'v', 'b', 'n', 'm'];
  static const _symA = ['-', '/', ':', ';', '(', ')', '\$', '&', '@', '"'];
  static const _symB = ['.', ',', '?', '!', "'", '_', '+', '=', '#', '%'];
  static const _symC = ['[', ']', '{', '}', '\\', '|', '~', '`', '<', '>'];
  static const _symD = ['^', '*', '(', ')', '[', ']', '{', '}', '<', '>'];

  _KeyboardPage _page = _KeyboardPage.letters;
  bool _shift = false;

  void _emit(String ch) {
    final upper = _shift && _page == _KeyboardPage.letters;
    widget.onChar(upper ? ch.toUpperCase() : ch);
    if (_shift) setState(() => _shift = false);
  }

  void _nextPage() => setState(() {
    _page = switch (_page) {
      _KeyboardPage.letters => _KeyboardPage.symbols,
      _KeyboardPage.symbols => _KeyboardPage.symbolsExtra,
      _KeyboardPage.symbolsExtra => _KeyboardPage.letters,
    };
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textStyle = Theme.of(context).textTheme.titleMedium;

    Widget key({
      int flex = 2,
      String? label,
      IconData? icon,
      required VoidCallback onTap,
      bool active = false,
    }) {
      return Expanded(
        flex: flex,
        child: Padding(
          padding: const EdgeInsets.all(_keyGap),
          child: Material(
            color: active
                ? scheme.primaryContainer
                : scheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(_keyRadius),
            child: InkWell(
              canRequestFocus: false,
              borderRadius: BorderRadius.circular(_keyRadius),
              onTap: onTap,
              child: SizedBox(
                height: _keyHeight,
                child: Center(
                  child: icon != null
                      ? Icon(icon, size: 20, color: scheme.onSurface)
                      : Text(label!, style: textStyle),
                ),
              ),
            ),
          ),
        ),
      );
    }

    Widget charKey(String ch) => key(label: ch, onTap: () => _emit(ch));
    Widget row(List<Widget> children) => Row(children: children);
    const spacer = Expanded(flex: 1, child: SizedBox());

    final pageLabel = switch (_page) {
      _KeyboardPage.letters => '?123',
      _KeyboardPage.symbols => '#+=',
      _KeyboardPage.symbolsExtra => 'ABC',
    };

    final spaceKey = key(
      flex: 11,
      icon: Icons.space_bar,
      onTap: () => widget.onChar(' '),
    );
    final doneKey = key(
      flex: 3,
      icon: Icons.check,
      onTap: widget.onDone,
      active: true,
    );
    final backspaceKey = key(
      flex: 3,
      icon: Icons.backspace_outlined,
      onTap: widget.onBackspace,
    );
    final pageKey = key(flex: 3, label: pageLabel, onTap: _nextPage);
    final digitRow = row([for (final d in _digits) charKey(d)]);

    final rows = switch (_page) {
      _KeyboardPage.letters => [
        digitRow,
        row([for (final c in _rowQ) charKey(c)]),
        row([spacer, for (final c in _rowA) charKey(c), spacer]),
        row([
          key(
            flex: 3,
            icon: Icons.keyboard_capslock,
            active: _shift,
            onTap: () => setState(() => _shift = !_shift),
          ),
          for (final c in _rowZ) charKey(c),
          backspaceKey,
        ]),
        row([pageKey, spaceKey, doneKey]),
      ],
      _KeyboardPage.symbols => [
        digitRow,
        row([for (final c in _symA) charKey(c)]),
        row([for (final c in _symB) charKey(c)]),
        row([pageKey, backspaceKey, spaceKey, doneKey]),
      ],
      _KeyboardPage.symbolsExtra => [
        digitRow,
        row([for (final c in _symC) charKey(c)]),
        row([for (final c in _symD) charKey(c)]),
        row([pageKey, backspaceKey, spaceKey, doneKey]),
      ],
    };

    return Column(mainAxisSize: MainAxisSize.min, children: rows);
  }
}
