import 'package:json_annotation/json_annotation.dart';
import 'package:safebox/core/error/vault_exception.dart';
import 'package:safebox/core/utils/sensitive.dart';
import 'package:safebox/data/mappers/bank_card_dto.dart';
import 'package:safebox/data/mappers/dto_utils.dart';
import 'package:safebox/data/mappers/identity_dto.dart';
import 'package:safebox/data/mappers/otp_account_dto.dart';
import 'package:safebox/data/mappers/password_item_dto.dart';
import 'package:safebox/data/mappers/secure_note_dto.dart';
import 'package:safebox/domain/entities/history_entry.dart';
import 'package:safebox/domain/entities/history_snapshot.dart';
import 'package:safebox/domain/entities/vault_entity_type.dart';
import 'package:safebox/domain/sync/vector_clock.dart';

part 'history_entry_dto.g.dart';

@JsonSerializable(explicitToJson: true, includeIfNull: false)
final class HistoryEntryDto {
  const HistoryEntryDto({
    required this.id,
    required this.entityType,
    required this.entityId,
    required this.action,
    required this.title,
    required this.snapshot,
    required this.createdAt,
    this.previous,
    this.vectorClock,
    this.conflictWinnerNodeId,
  });

  factory HistoryEntryDto.fromJson(Map<String, dynamic> json) =>
      _$HistoryEntryDtoFromJson(json);

  final String id;
  final String entityType;
  final String entityId;
  final String action;
  final String title;
  final Map<String, dynamic> snapshot;
  final String createdAt;
  final Map<String, dynamic>? previous;
  final Map<String, int>? vectorClock;
  final String? conflictWinnerNodeId;

  Map<String, dynamic> toJson() => _$HistoryEntryDtoToJson(this);
}

abstract final class HistoryEntryMapper {
  static HistoryEntry toEntity(HistoryEntryDto dto) {
    final type = _type(dto.entityType);
    return HistoryEntry(
      id: dto.id,
      entityType: type,
      entityId: dto.entityId,
      action: DtoUtils.enumOr(
        HistoryAction.values,
        dto.action,
        HistoryAction.updated,
      ),
      title: dto.title,
      snapshot: Sensitive(_snapshotFrom(type, dto.snapshot)),
      createdAt: DtoUtils.requiredDate(dto.createdAt),
      previous: dto.previous == null
          ? null
          : Sensitive(_snapshotFrom(type, dto.previous!)),
      vectorClock: VectorClock.sanitize(dto.vectorClock),
      conflictWinnerNodeId: dto.conflictWinnerNodeId,
    );
  }

  static HistoryEntryDto fromEntity(HistoryEntry entry) => HistoryEntryDto(
    id: entry.id,
    entityType: entry.entityType.name,
    entityId: entry.entityId,
    action: entry.action.name,
    title: entry.title,
    snapshot: _snapshotTo(entry.snapshot.value),
    createdAt: DtoUtils.encodeDate(entry.createdAt),
    previous: entry.previous == null
        ? null
        : _snapshotTo(entry.previous!.value),
    vectorClock: entry.vectorClock,
    conflictWinnerNodeId: entry.conflictWinnerNodeId,
  );

  static VaultEntityType _type(String name) {
    for (final type in VaultEntityType.values) {
      if (type.name == name) return type;
    }
    throw VaultException('history: unknown entity type "$name"');
  }

  static HistorySnapshot _snapshotFrom(
    VaultEntityType type,
    Map<String, dynamic> json,
  ) {
    switch (type) {
      case VaultEntityType.password:
        return HistorySnapshot.password(
          PasswordItemMapper.toEntity(PasswordItemDto.fromJson(json)),
        );
      case VaultEntityType.card:
        return HistorySnapshot.card(
          BankCardMapper.toEntity(BankCardDto.fromJson(json)),
        );
      case VaultEntityType.otp:
        return HistorySnapshot.otp(
          OtpAccountMapper.toEntity(OtpAccountDto.fromJson(json)),
        );
      case VaultEntityType.note:
        return HistorySnapshot.note(
          SecureNoteMapper.toEntity(SecureNoteDto.fromJson(json)),
        );
      case VaultEntityType.identity:
        return HistorySnapshot.identity(
          IdentityMapper.toEntity(IdentityDto.fromJson(json)),
        );
    }
  }

  static Map<String, dynamic> _snapshotTo(HistorySnapshot snapshot) {
    switch (snapshot) {
      case PasswordSnapshot(:final item):
        return PasswordItemMapper.fromEntity(item).toJson();
      case CardSnapshot(:final item):
        return BankCardMapper.fromEntity(item).toJson();
      case OtpSnapshot(:final item):
        return OtpAccountMapper.fromEntity(item).toJson();
      case NoteSnapshot(:final item):
        return SecureNoteMapper.fromEntity(item).toJson();
      case IdentitySnapshot(:final item):
        return IdentityMapper.fromEntity(item).toJson();
    }

    throw ArgumentError.value(snapshot);
  }
}
