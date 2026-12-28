import 'package:safebox/core/utils/sensitive.dart';
import 'package:safebox/core/utils/vault_item_titles.dart';
import 'package:safebox/data/export_import/csv_table.dart';
import 'package:safebox/domain/entities/address.dart';
import 'package:safebox/domain/entities/bank_card.dart';
import 'package:safebox/domain/entities/identity.dart';
import 'package:safebox/domain/entities/identity_document.dart';
import 'package:safebox/domain/entities/otp_account.dart';
import 'package:safebox/domain/entities/password_item.dart';
import 'package:safebox/domain/entities/secure_note.dart';

const _tagsKeywords = [
  'tag',
  'group',
  'folder',
  'category',
  'тег',
  'групп',
  'категор',
  'папк',
];
const _favoriteKeywords = ['favorite', 'favourite', 'fav', 'избранн'];
const _notesKeywords = [
  'note',
  'comment',
  'description',
  'extra',
  'заметк',
  'коммент',
];

/// Сообщения FormatException — технические, БЕЗ значений полей (секреты).
abstract final class PasswordCsvMapper {
  static const headers = [
    'title',
    'login',
    'password',
    'url',
    'notes',
    'tags',
    'favorite',
    'totpSeed',
  ];

  static const columnKeywords = <String, List<String>>{
    'password': ['password', 'pass', 'pwd', 'пароль'],
    'login': ['username', 'login', 'user', 'email', 'логин'],
    'url': ['url', 'website', 'site', 'uri', 'link', 'сайт'],
    'notes': _notesKeywords,
    'tags': _tagsKeywords,
    'title': ['title', 'name', 'account', 'имя', 'назван'],
    'favorite': _favoriteKeywords,
    'totpSeed': ['totp', 'seed', 'otp', 'двухфактор'],
  };
  static const requiredAll = ['password'];
  static const requiredAny = <String>[];

  static Map<String, dynamic> toRow(PasswordItem item, String tagSeparator) => {
    'title': item.title,
    'login': item.login,
    'password': item.password.value,
    'url': item.url,
    'notes': item.notes?.value ?? '',
    'tags': item.tags.join(tagSeparator),
    'favorite': item.favorite,
    'totpSeed': item.totpSeed?.value ?? '',
  };

  static PasswordItem fromRow(Map<String, String> row) {
    final login = row['login'] ?? '';
    final password = row['password'] ?? '';
    if (login.isEmpty) throw const FormatException('empty login');
    if (password.isEmpty) throw const FormatException('empty password');
    final notes = row['notes'] ?? '';
    final totp = row['totpSeed'] ?? '';
    return PasswordItem.create(
      title: row['title'] ?? '',
      login: login,
      password: Sensitive(password),
      url: row['url'] ?? '',
      notes: notes.isEmpty ? null : Sensitive(notes),
      totpSeed: totp.isEmpty ? null : Sensitive(totp),
      tags: parseTags(row['tags'] ?? ''),
      favorite: parseBoolFlag(row['favorite']),
    );
  }
}

abstract final class CardCsvMapper {
  static const headers = [
    'title',
    'number',
    'expiry',
    'cvv',
    'holder',
    'bank',
    'notes',
    'tags',
    'favorite',
  ];

  // holder/cvv раньше number/title: 'cardholderName' не должен уйти в number.
  static const columnKeywords = <String, List<String>>{
    'cvv': ['cvv', 'cvc', 'securitycode', 'code', 'код'],
    'expiryMonth': ['expmonth', 'expirymonth', 'month', 'месяц'],
    'expiryYear': ['expyear', 'expiryyear', 'year', 'год'],
    'expiry': [
      'expiry',
      'expiration',
      'expires',
      'exp',
      'valid',
      'срок',
      'действ',
    ],
    'holder': [
      'cardholder',
      'holder',
      'owner',
      'nameoncard',
      'владелец',
      'держатель',
    ],
    'bank': ['bank', 'issuer', 'банк'],
    'number': ['cardnumber', 'number', 'номер', 'карт', 'card'],
    'title': ['title', 'name', 'назван', 'имя'],
    'notes': _notesKeywords,
    'tags': _tagsKeywords,
    'favorite': _favoriteKeywords,
  };
  static const requiredAll = ['number'];
  static const requiredAny = <String>[];

  static Map<String, dynamic> toRow(BankCard item, String tagSeparator) => {
    'title': VaultItemTitles.titleOf(item),
    'number': item.number.value,
    'expiry': formatExpiry(item.expiryMonth, item.expiryYear),
    'cvv': item.cvv?.value ?? '',
    'holder': item.holderName,
    'bank': item.bank,
    'notes': item.notes?.value ?? '',
    'tags': item.tags.join(tagSeparator),
    'favorite': item.favorite,
  };

  static BankCard fromRow(Map<String, String> row) {
    final number = (row['number'] ?? '').replaceAll(RegExp(r'[\s-]'), '');
    if (number.isEmpty) throw const FormatException('empty card number');
    final (month, year) = _expiry(row);
    final cvv = row['cvv'] ?? '';
    final notes = row['notes'] ?? '';
    return BankCard.create(
      number: Sensitive(number),
      cvv: cvv.isEmpty ? null : Sensitive(cvv),
      expiryMonth: month,
      expiryYear: year,
      holderName: row['holder'] ?? '',
      bank: row['bank'] ?? '', // title — производная, не источник
      notes: notes.isEmpty ? null : Sensitive(notes),
      tags: parseTags(row['tags'] ?? ''),
      favorite: parseBoolFlag(row['favorite']),
    );
  }

  static (int, int) _expiry(Map<String, String> row) {
    final raw = row['expiry'] ?? '';
    if (raw.isNotEmpty) {
      final parsed = parseExpiry(raw);
      if (parsed == null) throw const FormatException('invalid expiry');
      return (parsed.month, parsed.year);
    }
    final month = int.tryParse(row['expiryMonth'] ?? '');
    final yearRaw = int.tryParse(row['expiryYear'] ?? '');
    if (month == null || yearRaw == null || month < 1 || month > 12) {
      throw const FormatException('invalid expiry');
    }
    return (month, yearRaw < 100 ? 2000 + yearRaw : yearRaw);
  }
}

abstract final class NoteCsvMapper {
  static const headers = ['title', 'content', 'tags', 'favorite'];

  static const columnKeywords = <String, List<String>>{
    'content': [
      'content',
      'note',
      'text',
      'body',
      'содержим',
      'текст',
      'заметк',
    ],
    'title': ['title', 'name', 'subject', 'назван', 'имя', 'заголовок', 'тема'],
    'tags': _tagsKeywords,
    'favorite': _favoriteKeywords,
  };
  static const requiredAll = ['content'];
  static const requiredAny = <String>[];

  static Map<String, dynamic> toRow(SecureNote item, String tagSeparator) => {
    'title': item.title,
    'content': item.content.value,
    'tags': item.tags.join(tagSeparator),
    'favorite': item.favorite,
  };

  static SecureNote fromRow(Map<String, String> row) {
    final content = row['content'] ?? '';
    if (content.isEmpty) throw const FormatException('empty content');
    return SecureNote.create(
      title: row['title'] ?? '',
      content: Sensitive(content),
      tags: parseTags(row['tags'] ?? ''),
      favorite: parseBoolFlag(row['favorite']),
    );
  }
}

abstract final class IdentityCsvMapper {
  static const headers = [
    'title',
    'fullName',
    'email',
    'phone',
    'address',
    'passport',
    'inn',
    'notes',
    'tags',
    'favorite',
  ];

  // firstName/lastName/middleName раньше fullName: 'name' ⊂ 'firstName'.
  static const columnKeywords = <String, List<String>>{
    'firstName': ['firstname', 'имя'],
    'lastName': ['lastname', 'фамилия'],
    'middleName': ['middlename', 'отчество'],
    'fullName': ['fullname', 'фио', 'name'],
    'email': ['email', 'mail', 'почта'],
    'phone': ['phone', 'tel', 'телефон'],
    'address': ['address', 'addr', 'адрес'],
    'passport': ['passport', 'паспорт'],
    'inn': ['inn', 'инн', 'taxid', 'tax'],
    'notes': _notesKeywords,
    'tags': _tagsKeywords,
    'favorite': _favoriteKeywords,
    'title': ['title', 'назван', 'заголовок'],
  };
  static const requiredAll = <String>[];
  static const requiredAny = ['fullName', 'firstName', 'lastName', 'title'];

  static Map<String, dynamic> toRow(Identity item, String tagSeparator) {
    final fullName = [
      item.lastName,
      item.firstName,
      item.middleName,
    ].where((p) => p.isNotEmpty).join(' ');
    return {
      'title': VaultItemTitles.titleOf(item),
      'fullName': fullName,
      'email': item.email,
      'phone': item.phone,
      'address': _addressToCsv(item.address),
      'passport': _documentNumber(item, DocumentType.passport),
      'inn': _documentNumber(item, DocumentType.taxId),
      'notes': item.notes?.value ?? '',
      'tags': item.tags.join(tagSeparator),
      'favorite': item.favorite,
    };
  }

  static Identity fromRow(Map<String, String> row) {
    var first = row['firstName'] ?? '';
    var last = row['lastName'] ?? '';
    var middle = row['middleName'] ?? '';
    final fullName = row['fullName'] ?? '';
    final full = fullName.isNotEmpty ? fullName : (row['title'] ?? '');

    if (first.isEmpty && last.isEmpty && middle.isEmpty) {
      if (full.isEmpty) throw const FormatException('empty name');
      final parts = full
          .split(RegExp(r'\s+'))
          .where((p) => p.isNotEmpty)
          .toList();
      if (parts.length >= 3) {
        last = parts[0]; // «Фамилия Имя Отчество»
        first = parts[1];
        middle = parts.skip(2).join(' ');
      } else if (parts.length == 2) {
        first = parts[0];
        last = parts[1];
      } else {
        first = parts[0];
      }
    }

    final notes = row['notes'] ?? '';
    final passport = row['passport'] ?? '';
    final inn = row['inn'] ?? '';
    return Identity.create(
      firstName: first,
      lastName: last,
      middleName: middle,
      email: row['email'] ?? '',
      phone: row['phone'] ?? '',
      address: _addressFromCsv(row['address'] ?? ''),
      documents: [
        if (passport.isNotEmpty)
          _documentFromCsv(DocumentType.passport, passport),
        if (inn.isNotEmpty) _documentFromCsv(DocumentType.taxId, inn),
      ],
      notes: notes.isEmpty ? null : Sensitive(notes),
      tags: parseTags(row['tags'] ?? ''),
      favorite: parseBoolFlag(row['favorite']),
    );
  }

  static String _addressToCsv(Address address) => [
    address.country,
    address.region,
    address.city,
    address.street,
    address.postalCode,
  ].where((p) => p.isNotEmpty).join(', ');

  static Address _addressFromCsv(String raw) =>
      raw.isEmpty ? const Address() : Address(street: raw);

  static IdentityDocument _documentFromCsv(DocumentType type, String number) =>
      IdentityDocument(type: type, number: Sensitive(number));

  static String _documentNumber(Identity item, DocumentType type) {
    for (final document in item.documents) {
      if (document.type == type) return document.number.value;
    }
    return '';
  }
}

abstract final class OtpCsvMapper {
  static const headers = [
    'issuer',
    'account',
    'secret',
    'type',
    'algorithm',
    'digits',
    'period',
    'counter',
    'tags',
    'favorite',
  ];

  static const columnKeywords = <String, List<String>>{
    'secret': ['secret', 'seed', 'key', 'totp', 'секрет', 'ключ'],
    'issuer': ['issuer', 'service', 'provider', 'сервис', 'провайдер'],
    'account': [
      'account',
      'username',
      'login',
      'user',
      'email',
      'аккаунт',
      'логин',
      'почта',
    ],
    'type': ['type', 'kind', 'тип'],
    'algorithm': ['algorithm', 'algo', 'алгоритм'],
    'digits': ['digits', 'length', 'цифр', 'длина'],
    'period': ['period', 'interval', 'step', 'seconds', 'период', 'шаг'],
    'counter': ['counter', 'счётчик', 'счетчик'],
    'tags': _tagsKeywords,
    'favorite': _favoriteKeywords,
  };
  static const requiredAll = ['secret'];
  static const requiredAny = <String>[];

  static Map<String, dynamic> toRow(OtpAccount item, String tagSeparator) => {
    'issuer': item.issuer,
    'account': item.account,
    'secret': item.secret.value,
    'type': item.type.name,
    'algorithm': item.algorithm.name,
    'digits': item.digits,
    'period': item.periodSeconds,
    'counter': item.counter,
    'tags': item.tags.join(tagSeparator),
    'favorite': item.favorite,
  };

  static OtpAccount fromRow(Map<String, String> row) {
    final secret = (row['secret'] ?? '').trim();
    if (secret.isEmpty) throw const FormatException('empty secret');
    final typeRaw = (row['type'] ?? '').trim().toLowerCase();
    final type = switch (typeRaw) {
      '' || 'totp' => OtpType.totp,
      'hotp' => OtpType.hotp,
      _ => throw const FormatException('invalid otp type'),
    };
    final algoRaw = (row['algorithm'] ?? '').trim().toLowerCase().replaceAll(
      RegExp(r'[-_\s]'),
      '',
    );
    final algorithm = switch (algoRaw) {
      '' || 'sha1' => OtpAlgorithm.sha1,
      'sha256' => OtpAlgorithm.sha256,
      'sha512' => OtpAlgorithm.sha512,
      _ => throw const FormatException('invalid algorithm'),
    };
    final digits = _intOrDefault(row['digits'], 6, 'invalid digits');
    if (digits < 6 || digits > 8) {
      throw const FormatException('invalid digits');
    }
    final period = _intOrDefault(row['period'], 30, 'invalid period');
    final counter = _counterOrZero(row['counter']);
    return OtpAccount.create(
      secret: Sensitive(secret),
      issuer: row['issuer'] ?? '',
      account: row['account'] ?? '',
      type: type,
      algorithm: algorithm,
      digits: digits,
      periodSeconds: period,
      counter: counter,
      tags: parseTags(row['tags'] ?? ''),
      favorite: parseBoolFlag(row['favorite']),
    );
  }

  static int _intOrDefault(String? raw, int fallback, String error) {
    final trimmed = (raw ?? '').trim();
    if (trimmed.isEmpty) return fallback;
    final value = int.tryParse(trimmed);
    if (value == null || value <= 0) throw FormatException(error);
    return value;
  }

  /// HOTP-счётчик: 0 допустим (в отличие от period/digits).
  static int _counterOrZero(String? raw) {
    final trimmed = (raw ?? '').trim();
    if (trimmed.isEmpty) return 0;
    final value = int.tryParse(trimmed);
    if (value == null || value < 0) {
      throw const FormatException('invalid counter');
    }
    return value;
  }
}
