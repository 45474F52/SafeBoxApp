enum NavSection {
  passwords,
  otp,
  cards,
  notes,
  identities,
  history,
  settings,
  sync;

  static const int minBottomBar = 2;
  static const int maxBottomBar = 5;

  static const List<NavSection> defaultBottomBar = [
    passwords,
    cards,
    notes,
    history,
    settings,
  ];
}
