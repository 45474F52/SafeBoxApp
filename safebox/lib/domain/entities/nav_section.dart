enum NavSection {
  passwords,
  otp,
  cards,
  notes,
  identities,
  history,
  sync,
  settings;

  static const int minBottomBar = 2;
  static const int maxBottomBar = 5;

  static const List<NavSection> defaultBottomBar = [
    passwords,
    cards,
    history,
    sync,
    settings,
  ];

  /// Порядок списка = порядок отображения табов.
  /// Дедупликация с сохранением первого вхождения; пустой список → дефолты;
  /// короткий добивается дефолтами до [minBottomBar]; длинный обрезается
  /// до [maxBottomBar]. Защита инварианта на границе хранилища.
  static List<NavSection> normalizeBottomBar(Iterable<NavSection> sections) {
    final result = <NavSection>[];
    for (final section in sections) {
      if (!result.contains(section)) result.add(section);
    }
    if (result.isEmpty) return defaultBottomBar;
    for (final section in defaultBottomBar) {
      if (result.length >= minBottomBar) break;
      if (!result.contains(section)) result.add(section);
    }
    if (result.length > maxBottomBar) {
      result.removeRange(maxBottomBar, result.length);
    }
    return List.unmodifiable(result);
  }
}
