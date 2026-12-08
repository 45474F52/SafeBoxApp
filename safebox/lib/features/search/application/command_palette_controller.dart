import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/core/utils/vault_item_titles.dart';
import 'package:safebox/domain/entities/bank_card.dart';
import 'package:safebox/domain/entities/identity.dart';
import 'package:safebox/domain/entities/otp_account.dart';
import 'package:safebox/domain/entities/password_item.dart';
import 'package:safebox/domain/entities/secure_note.dart';
import 'package:safebox/domain/entities/vault_entity_type.dart';
import 'package:safebox/domain/repositories/cards_repository.dart';
import 'package:safebox/domain/repositories/identities_repository.dart';
import 'package:safebox/domain/repositories/notes_repository.dart';
import 'package:safebox/domain/repositories/otp_repository.dart';
import 'package:safebox/domain/repositories/passwords_repository.dart';

/// Одна строка выдачи. Секретов не содержит: только публичные поля.
final class CommandPaletteEntry {
  const CommandPaletteEntry({
    required this.id,
    required this.type,
    required this.title,
    required this.subtitle,
    required this.updatedAt,
    required this.favorite,
    required this.haystack,
  });

  final String id;
  final VaultEntityType type;
  final String title;
  final String subtitle;
  final DateTime updatedAt;
  final bool favorite;

  /// Предвычисленный lowercase-индекс поиска.
  final String haystack;

  String get route => Uri(
    path: switch (type) {
      VaultEntityType.password => '/vault/passwords/edit',
      VaultEntityType.card => '/vault/cards/edit',
      VaultEntityType.note => '/vault/notes/edit',
      VaultEntityType.identity => '/vault/identities/edit',
      VaultEntityType.otp => '/vault/otp/edit',
    },
    queryParameters: {'id': id},
  ).toString();
}

final class CommandPaletteState {
  const CommandPaletteState({
    this.query = '',
    this.results = const [],
    this.isSearching = false,
    this.indexed = 0,
  });

  final String query;
  final List<CommandPaletteEntry> results;
  final bool isSearching;
  final int indexed;

  CommandPaletteState copyWith({
    String? query,
    List<CommandPaletteEntry>? results,
    bool? isSearching,
    int? indexed,
  }) => CommandPaletteState(
    query: query ?? this.query,
    results: results ?? this.results,
    isSearching: isSearching ?? this.isSearching,
    indexed: indexed ?? this.indexed,
  );
}

/// Screen-scoped: индекс живёт, пока открыта палитра.
final commandPaletteControllerProvider =
    AsyncNotifierProvider.autoDispose<
      CommandPaletteController,
      CommandPaletteState
    >(CommandPaletteController.new);

final class CommandPaletteController
    extends AsyncNotifier<CommandPaletteState> {
  static const Duration _debounce = Duration(milliseconds: 300);
  static const int _limit = 50;

  Timer? _timer;
  List<CommandPaletteEntry> _index = const [];

  @override
  Future<CommandPaletteState> build() async {
    ref.onDispose(() => _timer?.cancel());
    _index = await _loadIndex();
    return CommandPaletteState(indexed: _index.length);
  }

  void setQuery(String value) {
    _timer?.cancel();
    final current = state.value ?? const CommandPaletteState();
    final trimmed = value.trim();

    if (trimmed.isEmpty) {
      state = AsyncData(
        current.copyWith(query: value, results: const [], isSearching: false),
      );
      return;
    }

    state = AsyncData(current.copyWith(query: value, isSearching: true));
    _timer = Timer(_debounce, () {
      if (!ref.mounted) return;
      final base = state.value ?? const CommandPaletteState();
      state = AsyncData(
        base.copyWith(results: _filter(trimmed), isSearching: false),
      );
    });
  }

  Future<List<CommandPaletteEntry>> _loadIndex() async {
    // Стартуем параллельно, типы сохраняем.
    final passwordsFuture = ref.read(passwordsRepositoryProvider).getAll();
    final cardsFuture = ref.read(cardsRepositoryProvider).getAll();
    final notesFuture = ref.read(notesRepositoryProvider).getAll();
    final identitiesFuture = ref.read(identitiesRepositoryProvider).getAll();
    final otpFuture = ref.read(otpRepositoryProvider).getAll();

    final entries = <CommandPaletteEntry>[
      for (final item in await passwordsFuture) _password(item),
      for (final item in await cardsFuture) _card(item),
      for (final item in await notesFuture) _note(item),
      for (final item in await identitiesFuture) _identity(item),
      for (final item in await otpFuture) _otp(item),
    ];
    return List.unmodifiable(entries);
  }

  CommandPaletteEntry _password(PasswordItem item) => CommandPaletteEntry(
    id: item.id,
    type: VaultEntityType.password,
    title: VaultItemTitles.titleOf(item),
    subtitle: _join([item.login, item.url]),
    updatedAt: item.updatedAt,
    favorite: item.favorite,
    haystack: _haystack([item.title, item.login, item.url, ...item.tags]),
  );

  CommandPaletteEntry _card(BankCard item) {
    final expiry =
        '${item.expiryMonth.toString().padLeft(2, '0')}/'
        '${(item.expiryYear % 100).toString().padLeft(2, '0')}';
    return CommandPaletteEntry(
      id: item.id,
      type: VaultEntityType.card,
      title: VaultItemTitles.titleOf(item),
      // Цифры номера/CVV не показываем и не ищем.
      subtitle: _join([item.holderName, expiry]),
      updatedAt: item.updatedAt,
      favorite: item.favorite,
      haystack: _haystack([item.bank, item.holderName, ...item.tags]),
    );
  }

  CommandPaletteEntry _note(SecureNote item) => CommandPaletteEntry(
    id: item.id,
    type: VaultEntityType.note,
    title: VaultItemTitles.titleOf(item),
    subtitle: '', // UI покажет дату: контент секретный
    updatedAt: item.updatedAt,
    favorite: item.favorite,
    haystack: _haystack([item.title, ...item.tags]),
  );

  CommandPaletteEntry _identity(Identity item) => CommandPaletteEntry(
    id: item.id,
    type: VaultEntityType.identity,
    title: VaultItemTitles.titleOf(item),
    subtitle: _join([item.email, item.phone]),
    updatedAt: item.updatedAt,
    favorite: item.favorite,
    haystack: _haystack([
      item.lastName,
      item.firstName,
      item.middleName,
      item.email,
      item.phone,
      ...item.tags,
    ]),
  );

  CommandPaletteEntry _otp(OtpAccount item) => CommandPaletteEntry(
    id: item.id,
    type: VaultEntityType.otp,
    title: VaultItemTitles.titleOf(item),
    subtitle: item.account,
    updatedAt: item.updatedAt,
    favorite: item.favorite,
    haystack: _haystack([item.issuer, item.account, ...item.tags]),
  );

  String _join(List<String> parts) =>
      parts.where((p) => p.trim().isNotEmpty).join(' • ');

  String _haystack(List<String> parts) =>
      parts.where((p) => p.isNotEmpty).join(' ').toLowerCase();

  List<CommandPaletteEntry> _filter(String query) {
    final tokens = query.toLowerCase().split(RegExp(r'\s+'))
      ..removeWhere((t) => t.isEmpty);
    if (tokens.isEmpty) return const [];

    final matched = <(int, CommandPaletteEntry)>[];
    for (final entry in _index) {
      var ok = true;
      for (final token in tokens) {
        if (!entry.haystack.contains(token)) {
          ok = false;
          break;
        }
      }
      if (!ok) continue;
      final title = entry.title.toLowerCase();
      final rank = title.startsWith(tokens.first)
          ? 0
          : (title.contains(tokens.first) ? 1 : 2);
      matched.add((rank, entry));
    }

    matched.sort((a, b) {
      final byRank = a.$1.compareTo(b.$1);
      if (byRank != 0) return byRank;
      if (a.$2.favorite != b.$2.favorite) return a.$2.favorite ? -1 : 1;
      return a.$2.title.toLowerCase().compareTo(b.$2.title.toLowerCase());
    });

    return List.unmodifiable(matched.take(_limit).map((e) => e.$2));
  }
}
