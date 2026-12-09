import 'package:safebox/core/error/share_exception.dart';
import 'package:safebox/core/utils/vault_item_titles.dart';
import 'package:safebox/data/mappers/bank_card_dto.dart';
import 'package:safebox/data/mappers/identity_dto.dart';
import 'package:safebox/data/mappers/otp_account_dto.dart';
import 'package:safebox/data/mappers/password_item_dto.dart';
import 'package:safebox/data/mappers/secure_note_dto.dart';
import 'package:safebox/domain/entities/bank_card.dart';
import 'package:safebox/domain/entities/identity.dart';
import 'package:safebox/domain/entities/otp_account.dart';
import 'package:safebox/domain/entities/password_item.dart';
import 'package:safebox/domain/entities/secure_note.dart';
import 'package:safebox/domain/entities/vault_entity_type.dart';
import 'package:safebox/domain/entities/vault_item.dart';

/// Entity <-> JSON для шеринга через существующие DTO-mapper'ы.
final class ShareItemCodec {
  const ShareItemCodec();

  Map<String, dynamic> encode(VaultEntityType type, VaultItem item) =>
      switch (type) {
        VaultEntityType.password => PasswordItemMapper.fromEntity(
          item as PasswordItem,
        ).toJson(),
        VaultEntityType.card => BankCardMapper.fromEntity(
          item as BankCard,
        ).toJson(),
        VaultEntityType.note => SecureNoteMapper.fromEntity(
          item as SecureNote,
        ).toJson(),
        VaultEntityType.identity => IdentityMapper.fromEntity(
          item as Identity,
        ).toJson(),
        VaultEntityType.otp => OtpAccountMapper.fromEntity(
          item as OtpAccount,
        ).toJson(),
      };

  VaultItem decode(VaultEntityType type, Map<String, dynamic> json) {
    try {
      return switch (type) {
        VaultEntityType.password => PasswordItemMapper.toEntity(
          PasswordItemDto.fromJson(json),
        ),
        VaultEntityType.card => BankCardMapper.toEntity(
          BankCardDto.fromJson(json),
        ),
        VaultEntityType.note => SecureNoteMapper.toEntity(
          SecureNoteDto.fromJson(json),
        ),
        VaultEntityType.identity => IdentityMapper.toEntity(
          IdentityDto.fromJson(json),
        ),
        VaultEntityType.otp => OtpAccountMapper.toEntity(
          OtpAccountDto.fromJson(json),
        ),
      };
    } on ShareException {
      rethrow;
    } catch (_) {
      throw const ShareFormatException();
    }
  }

  ({String title, String? subtitle}) preview(
    VaultEntityType type,
    VaultItem item,
  ) {
    final title = VaultItemTitles.titleOf(item);
    final subtitle = switch (type) {
      VaultEntityType.password => _nonEmpty((item as PasswordItem).login),
      VaultEntityType.card => _nonEmpty((item as BankCard).holderName),
      VaultEntityType.otp => _nonEmpty((item as OtpAccount).account),
      _ => null,
    };
    return (title: title, subtitle: subtitle == title ? null : subtitle);
  }

  static String? _nonEmpty(String value) => value.isEmpty ? null : value;
}
