import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:safebox/core/utils/sensitive.dart';
import 'package:safebox/domain/entities/address.dart';
import 'package:safebox/domain/entities/identity_document.dart';
import 'package:safebox/domain/entities/vault_item.dart';
import 'package:uuid/uuid.dart';

part 'identity.freezed.dart';

@Freezed(toStringOverride: false)
abstract class Identity with _$Identity implements VaultItem {
  const Identity._();

  const factory Identity({
    required String id,
    @Default('') String firstName,
    @Default('') String lastName,
    @Default('') String middleName,
    @Default('') String email,
    @Default('') String phone,
    @Default(Address()) Address address,
    @Default(<IdentityDocument>[]) List<IdentityDocument> documents,
    Sensitive<String>? notes,
    @Default(<String>[]) List<String> tags,
    @Default(false) bool favorite,
    required DateTime createdAt,
    required DateTime updatedAt,
    DateTime? deletedAt,
    @Default(<String, int>{}) Map<String, int> vectorClock,
  }) = _Identity;

  factory Identity.create({
    String firstName = '',
    String lastName = '',
    String middleName = '',
    String email = '',
    String phone = '',
    Address address = const Address(),
    List<IdentityDocument> documents = const [],
    Sensitive<String>? notes,
    List<String> tags = const [],
    bool favorite = false,
  }) {
    final now = DateTime.now().toUtc();
    return Identity(
      id: const Uuid().v4(),
      firstName: firstName,
      lastName: lastName,
      middleName: middleName,
      email: email,
      phone: phone,
      address: address,
      documents: documents,
      notes: notes,
      tags: tags,
      favorite: favorite,
      createdAt: now,
      updatedAt: now,
    );
  }

  @override
  String toString() => 'Identity(id: $id)';
}
