import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:safebox/core/utils/sensitive.dart';
import 'package:safebox/domain/entities/vault_item.dart';
import 'package:uuid/uuid.dart';

part 'bank_card.freezed.dart';

/// Срок — month/year, без фиктивного дня (на карте только MM/YY).
@Freezed(toStringOverride: false)
abstract class BankCard with _$BankCard implements VaultItem {
  const BankCard._();

  @Assert('expiryMonth >= 1 && expiryMonth <= 12')
  @Assert('expiryYear > 0')
  const factory BankCard({
    required String id,
    required Sensitive<String> number,
    Sensitive<String>? cvv,
    required int expiryMonth,
    required int expiryYear,
    @Default('') String holderName,
    @Default('') String bank,
    Sensitive<String>? notes,
    @Default(<String>[]) List<String> tags,
    @Default(false) bool favorite,
    required DateTime createdAt,
    required DateTime updatedAt,
    DateTime? deletedAt,
    @Default(<String, int>{}) Map<String, int> vectorClock,
  }) = _BankCard;

  factory BankCard.create({
    required Sensitive<String> number,
    Sensitive<String>? cvv,
    required int expiryMonth,
    required int expiryYear,
    String holderName = '',
    String bank = '',
    Sensitive<String>? notes,
    List<String> tags = const [],
    bool favorite = false,
  }) {
    final now = DateTime.now().toUtc();
    return BankCard(
      id: const Uuid().v4(),
      number: number,
      cvv: cvv,
      expiryMonth: expiryMonth,
      expiryYear: expiryYear,
      holderName: holderName,
      bank: bank,
      notes: notes,
      tags: tags,
      favorite: favorite,
      createdAt: now,
      updatedAt: now,
    );
  }

  @override
  String toString() => 'BankCard(id: $id)';
}
