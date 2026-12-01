import 'dart:convert';
import 'dart:isolate';

import 'package:csv/csv.dart';
import 'package:riverpod/riverpod.dart';
import 'package:safebox/core/utils/sensitive.dart';
import 'package:safebox/domain/entities/password_item.dart';
import 'package:safebox/domain/repositories/passwords_repository.dart';
import 'package:uuid/uuid.dart';

final importPasswordsUseCaseProvider = Provider<ImportPasswords>(
  (ref) => ImportPasswords(ref.watch(passwordsRepositoryProvider)),
);

/// Итог импорта. [errors] — технические построчные строки, не l10n.
final class ImportResult {
  const ImportResult({
    required this.total,
    required this.imported,
    required this.skipped,
    required this.errors,
  });

  final int total;
  final int imported;
  final int skipped;
  final List<String> errors;
}

final class ImportPasswords {
  const ImportPasswords(this._repository);

  final PasswordsRepository _repository;

  static const _isolateRowThreshold = 500;

  Future<ImportResult> call(List<int> fileBytes) async {
    final parsed = _lineCount(fileBytes) > _isolateRowThreshold
        ? await Isolate.run(() => _parseCsv(fileBytes))
        : await _parseCsv(fileBytes);

    if (parsed.headerError != null) {
      return ImportResult(
        total: parsed.dataRowCount,
        imported: 0,
        skipped: parsed.dataRowCount,
        errors: [parsed.headerError!],
      );
    }

    final now = DateTime.now().toUtc();
    const uuid = Uuid();
    final items = <PasswordItem>[];
    final errors = <String>[];

    for (int i = 0; i < parsed.rows.length; i++) {
      final row = parsed.rows[i];
      final rowNumber = i + 2; // строка 1 — заголовок
      final login = row['login'] ?? '';
      final password = row['password'] ?? '';
      if (login.isEmpty) {
        errors.add('Row $rowNumber: empty login');
        continue;
      }
      if (password.isEmpty) {
        errors.add('Row $rowNumber: empty password');
        continue;
      }
      items.add(
        PasswordItem(
          id: uuid.v4(),
          title: row['title'] ?? '',
          login: login,
          password: Sensitive(password),
          url: row['url'] ?? '',
          notes: Sensitive(row['notes'] ?? ''),
          tags: _parseTags(row['tags'] ?? ''),
          favorite: false,
          strengthScore: 0,
          createdAt: now,
          updatedAt: now,
          deletedAt: null,
        ),
      );
    }

    if (items.isNotEmpty) {
      await _repository.addAll(items);
    }

    return ImportResult(
      total: parsed.dataRowCount,
      imported: items.length,
      skipped: parsed.dataRowCount - items.length,
      errors: errors,
    );
  }
}

/// Дешёвая оценка числа строк до полного парсинга.
int _lineCount(List<int> bytes) {
  int count = 0;
  for (final byte in bytes) {
    if (byte == 0x0A) count++;
  }
  return count;
}

final class _ParsedCsv {
  const _ParsedCsv({
    required this.rows,
    required this.dataRowCount,
    this.headerError,
  });

  final List<Map<String, String>> rows;
  final int dataRowCount;
  final String? headerError;
}

Future<_ParsedCsv> _parseCsv(List<int> bytes) async {
  final table =
      (await Stream.value(bytes)
              .transform(const Utf8Decoder(allowMalformed: true))
              .transform(
                Csv(
                  fieldDelimiter: ',',
                  quoteCharacter: '"',
                  dynamicTyping: false,
                ).decoder,
              )
              .toList())
          .map((row) => row.map((cell) => cell.toString().trim()).toList())
          .where((row) => row.any((cell) => cell.isNotEmpty))
          .toList();
  if (table.isEmpty) return const _ParsedCsv(rows: [], dataRowCount: 0);

  final columns = _mapColumns(table.first);
  final dataRowCount = table.length - 1;
  if (!columns.containsKey('password')) {
    return _ParsedCsv(
      rows: const [],
      dataRowCount: dataRowCount,
      headerError: 'Header: password column not found',
    );
  }

  final rows = <Map<String, String>>[
    for (var i = 1; i < table.length; i++)
      {
        for (final entry in columns.entries)
          entry.key: entry.value < table[i].length ? table[i][entry.value] : '',
      },
  ];
  return _ParsedCsv(rows: rows, dataRowCount: dataRowCount);
}

// Порядок категорий важен: password/login раньше title ('name' ⊂ 'username').
// Ключевые слова внутри категории — по приоритету ('username' раньше 'login',
// чтобы bitwarden-овский 'login_uri' не ушёл в login).
const _columnKeywords = <String, List<String>>{
  'password': ['password', 'pass', 'pwd', 'пароль'],
  'login': ['username', 'login', 'user', 'email', 'логин'],
  'url': ['url', 'website', 'site', 'uri', 'link', 'сайт'],
  'notes': ['note', 'comment', 'description', 'extra', 'заметк', 'коммент'],
  'tags': [
    'tag',
    'group',
    'folder',
    'category',
    'тег',
    'групп',
    'категор',
    'папк',
  ],
  'title': ['title', 'name', 'account', 'имя', 'назван'],
};

Map<String, int> _mapColumns(List<String> header) {
  final normalized = header
      .map(
        (h) => h.toLowerCase().replaceAll(
          RegExp(r'[^\p{L}\p{N}]', unicode: true),
          '',
        ),
      )
      .toList();
  final used = <int>{};
  final columns = <String, int>{};
  for (final entry in _columnKeywords.entries) {
    int? found;
    for (final keyword in entry.value) {
      for (int i = 0; i < normalized.length; i++) {
        if (!used.contains(i) && normalized[i].contains(keyword)) {
          found = i;
          break;
        }
      }
      if (found != null) break;
    }
    if (found != null) {
      columns[entry.key] = found;
      used.add(found);
    }
  }
  return columns;
}

List<String> _parseTags(String raw) => raw
    .split(RegExp(r'[;,]'))
    .map((t) => t.trim())
    .where((t) => t.isNotEmpty)
    .toSet()
    .toList();
