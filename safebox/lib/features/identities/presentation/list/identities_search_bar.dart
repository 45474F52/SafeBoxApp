import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/l10n/app_localizations.dart';

class IdentitiesSearchBar extends StatefulWidget {
  const IdentitiesSearchBar({
    super.key,
    required this.initialValue,
    required this.onChanged,
  });

  final String initialValue;
  final ValueChanged<String> onChanged;

  @override
  State<IdentitiesSearchBar> createState() => _IdentitiesSearchBarState();
}

class _IdentitiesSearchBarState extends State<IdentitiesSearchBar> {
  late final TextEditingController _ctl;

  @override
  void initState() {
    super.initState();
    _ctl = TextEditingController(text: widget.initialValue);
    // Без listener'а кнопка очистки не появляется при вводе.
    _ctl.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    if (mounted) setState(() {});
  }

  @override
  void didUpdateWidget(covariant IdentitiesSearchBar oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.initialValue != widget.initialValue &&
        _ctl.text != widget.initialValue) {
      _ctl.text = widget.initialValue;
    }
  }

  @override
  void dispose() {
    _ctl.removeListener(_onTextChanged);
    _ctl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);

    return TextField(
      controller: _ctl,
      textInputAction: TextInputAction.search,
      onChanged: widget.onChanged,
      decoration: InputDecoration(
        prefixIcon: const Icon(Icons.search),
        suffixIcon: _ctl.text.isEmpty
            ? null
            : IconButton(
                icon: const Icon(Icons.close),
                onPressed: () {
                  _ctl.clear();
                  widget.onChanged('');
                },
              ),
        hintText: strings.identitiesSearchHint,
        border: const OutlineInputBorder(),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
      ),
    );
  }
}