// ignore_for_file: unnecessary_this

import 'package:safebox/domain/vault/contracts/i_pinnable.dart';
import 'package:safebox/domain/sync/contracts/i_synchronizable.dart';
import 'package:safebox/domain/vault/contracts/storable_item.dart';
import 'package:uuid/uuid.dart';

class PasswordItem extends StorableItem<PasswordItem> implements IPinnable {
  @override
  final String id;
  final String login;
  final String password;
  final String url;
  final String description;
  final DateTime updatedAt;
  @override
  final DateTime? deletedAt;

  bool _pinned = false;

  PasswordItem._(
    this.id,
    this.login,
    this.password,
    this.url,
    this.description,
    String tags,
    this.updatedAt,
    this.deletedAt,
    this._pinned,
  ) : super(tags);

  factory PasswordItem.nullObject() =>
      PasswordItem._('', '', '', '', '', '', DateTime.now().toUtc(), null, false);

  PasswordItem({
    String? id,
    required this.login,
    required this.password,
    required this.url,
    required this.description,
    required String tags,
    DateTime? updatedAt,
    this.deletedAt,
    bool pinned = false,
  }) : this._pinned = pinned,
       this.id = id ?? Uuid().v4(),
       this.updatedAt = updatedAt ?? DateTime.now().toUtc(),
       super(tags);

  factory PasswordItem.fromJson(Map<String, dynamic> json) {
    return PasswordItem(
      id: json['id'] as String,
      login: json['login'] as String,
      password: json['password'] as String,
      url: json['url'] as String,
      description: json['description'] as String,
      tags: json['tags'] as String,
      updatedAt: DateTime.parse(json['updated_at'] as String),
      deletedAt: DateTime.tryParse(
        json['deleted_at'] == null ? '' : json['deleted_at'] as String,
      ),
      pinned: json['pinned'] == null ? false : json['pinned'] as bool,
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'login': login,
      'password': password,
      'url': url,
      'description': description,
      'tags': tags,
      'updated_at': updatedAt.toIso8601String(),
      'deleted_at': deletedAt?.toIso8601String(),
      'pinned': _pinned,
    };
  }

  @override
  PasswordItem copyWith({
    bool nullAsValue = false,
    String? id,
    String? login,
    String? password,
    String? url,
    String? description,
    String? tags,
    DateTime? updatedAt,
    DateTime? deletedAt,
    bool? pinned,
  }) {
    return PasswordItem(
      id: id ?? this.id,
      login: login ?? this.login,
      password: password ?? this.password,
      url: url ?? this.url,
      description: description ?? this.description,
      tags: tags ?? this.tags,
      updatedAt: nullAsValue ? updatedAt : updatedAt ?? DateTime.now().toUtc(),
      deletedAt: nullAsValue ? deletedAt : deletedAt ?? this.deletedAt,
      pinned: pinned ?? this._pinned,
    );
  }

  @override
  String toString() => '[$url:$login]';

  @override
  bool operator ==(Object other) {
    if (other is PasswordItem) {
      return other.id == this.id;
    }
    return super == other;
  }

  @override
  int get hashCode => Object.hash(id, updatedAt);

  @override
  String get identifier => id;

  @override
  bool get isDeleted => deletedAt != null;

  @override
  DateTime get lastUpdate => updatedAt;

  @override
  bool get pinState => this._pinned;

  @override
  void togglePin() => this._pinned = !_pinned;

  @override
  bool isSameContent(ISynchronizable other) {
    if (other is PasswordItem) {
      final isSameUrl = this.url.trim().toLowerCase() == other.url.trim().toLowerCase();
      final isSameLogin = this.login.trim() == other.login.trim();
      final isSamePassword = this.password.trim() == other.password.trim();

      return isSameUrl && isSameLogin && isSamePassword;
    }
    return false;
  }
}
