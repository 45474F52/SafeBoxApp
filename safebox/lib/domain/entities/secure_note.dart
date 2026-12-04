import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:safebox/core/utils/sensitive.dart';
import 'package:safebox/domain/entities/vault_item.dart';
import 'package:uuid/uuid.dart';

part 'secure_note.freezed.dart';

@Freezed(toStringOverride: false)
abstract class SecureNote with _$SecureNote implements VaultItem {
  const SecureNote._();

  const factory SecureNote({
    required String id,
    @Default('') String title,
    required Sensitive<String> content,
    @Default(<String>[]) List<String> tags,
    @Default(false) bool favorite,
    required DateTime createdAt,
    required DateTime updatedAt,
    DateTime? deletedAt,
    @Default(<String, int>{}) Map<String, int> vectorClock,
  }) = _SecureNote;

  factory SecureNote.create({
    String title = '',
    required Sensitive<String> content,
    List<String> tags = const [],
    bool favorite = false,
  }) {
    final now = DateTime.now().toUtc();
    return SecureNote(
      id: const Uuid().v4(),
      title: title,
      content: content,
      tags: tags,
      favorite: favorite,
      createdAt: now,
      updatedAt: now,
    );
  }

  @override
  String toString() => 'SecureNote(id: $id)';
}
