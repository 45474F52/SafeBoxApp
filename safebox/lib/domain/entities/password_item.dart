import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:safebox/core/utils/sensitive.dart';
import 'package:safebox/domain/entities/vault_item.dart';
import 'package:uuid/uuid.dart';

part 'password_item.freezed.dart';

/// [strengthScore] предвычисляется контроллером до сохранения (0..1).
/// В build() и компараторах сортировки не пересчитывается.
@Freezed(toStringOverride: false)
abstract class PasswordItem with _$PasswordItem implements VaultItem {
  const PasswordItem._();

  @Assert('strengthScore >= 0 && strengthScore <= 1')
  const factory PasswordItem({
    required String id,
    @Default('') String login,
    required Sensitive<String> password,
    @Default('') String url,
    @Default('') String title,
    Sensitive<String>? notes,
    Sensitive<String>? totpSeed,
    @Default(<String>[]) List<String> tags,
    @Default(false) bool favorite,
    @Default(0) double strengthScore,
    required DateTime createdAt,
    required DateTime updatedAt,
    DateTime? deletedAt,
    @Default(<String, int>{}) Map<String, int> vectorClock,
  }) = _PasswordItem;

  /// Новая запись: uuid v4 + UTC-метки генерируются централизованно.
  factory PasswordItem.create({
    String login = '',
    required Sensitive<String> password,
    String url = '',
    String title = '',
    Sensitive<String>? notes,
    Sensitive<String>? totpSeed,
    List<String> tags = const [],
    bool favorite = false,
    double strengthScore = 0,
  }) {
    final now = DateTime.now().toUtc();
    return PasswordItem(
      id: const Uuid().v4(),
      login: login,
      password: password,
      url: url,
      title: title,
      notes: notes,
      totpSeed: totpSeed,
      tags: tags,
      favorite: favorite,
      strengthScore: strengthScore,
      createdAt: now,
      updatedAt: now,
    );
  }

  @override
  String toString() => 'PasswordItem(id: $id)';
}
