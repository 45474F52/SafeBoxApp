import 'package:safebox/core/crypto/random_service.dart';
import 'package:safebox/core/error/share_exception.dart';
import 'package:safebox/data/mappers/share_item_codec.dart';
import 'package:safebox/data/share/share_payload.dart';
import 'package:safebox/data/share/share_service.dart';
import 'package:safebox/domain/entities/bank_card.dart';
import 'package:safebox/domain/entities/identity.dart';
import 'package:safebox/domain/entities/otp_account.dart';
import 'package:safebox/domain/entities/password_item.dart';
import 'package:safebox/domain/entities/received_share.dart';
import 'package:safebox/domain/entities/secure_note.dart';
import 'package:safebox/domain/entities/share_ticket.dart';
import 'package:safebox/domain/entities/vault_entity_type.dart';
import 'package:safebox/domain/entities/vault_item.dart';
import 'package:safebox/domain/repositories/cards_repository.dart';
import 'package:safebox/domain/repositories/identities_repository.dart';
import 'package:safebox/domain/repositories/notes_repository.dart';
import 'package:safebox/domain/repositories/otp_repository.dart';
import 'package:safebox/domain/repositories/passwords_repository.dart';
import 'package:safebox/domain/repositories/share_repository.dart';
import 'package:safebox/domain/repositories/vault_item_repository.dart';

final class ShareRepositoryImpl implements ShareRepository {
  ShareRepositoryImpl({
    required PasswordsRepository passwords,
    required CardsRepository cards,
    required NotesRepository notes,
    required IdentitiesRepository identities,
    required OtpRepository otp,
    required ShareService shareService,
    required RandomService random,
    ShareItemCodec codec = const ShareItemCodec(),
  }) : _passwords = passwords,
       _cards = cards,
       _notes = notes,
       _identities = identities,
       _otp = otp,
       _shareService = shareService,
       _random = random,
       _codec = codec;

  final PasswordsRepository _passwords;
  final CardsRepository _cards;
  final NotesRepository _notes;
  final IdentitiesRepository _identities;
  final OtpRepository _otp;
  final ShareService _shareService;
  final RandomService _random;
  final ShareItemCodec _codec;

  @override
  Future<ShareTicket> createShare({
    required VaultEntityType entityType,
    required String entityId,
    Duration validFor = const Duration(minutes: 5),
  }) async {
    final item = await _repoFor(entityType).getById(entityId);
    if (item == null || item.isDeleted) {
      throw const ShareItemNotFoundException();
    }
    final result = await _shareService.generateShareQr(
      entityType: entityType.name,
      data: _codec.encode(entityType, item),
      validFor: validFor,
    );
    return ShareTicket(
      qrData: result.qrData,
      decryptionKey: result.decryptionKey,
      expiresAt: result.expiresAt,
    );
  }

  @override
  Future<ReceivedShare> receiveShare({
    required String qrData,
    required String decryptionKey,
  }) async {
    final json = await _shareService.decryptShare(
      qrData: qrData,
      decryptionKey: decryptionKey,
    );
    final payload = SharePayload.fromJson(json);
    final type = _typeFromWire(payload.entityType);
    final entity = _rebase(type, _codec.decode(type, payload.data));
    final preview = _codec.preview(type, entity);
    return ReceivedShare(
      entityType: type,
      item: entity,
      title: preview.title,
      subtitle: preview.subtitle,
    );
  }

  @override
  Future<void> saveReceivedShare(ReceivedShare share) {
    // addAll: одна атомарная запись БЕЗ per-item history (контракт).
    // QR-импорт не попадает в журнал; history/repos не меняются.
    // Типизированные ветки обязательны: List<VaultItem> не пройдёт
    // ковариантную проверку параметра addAll(List<T>) в рантайме.
    final item = share.item;
    return switch (share.entityType) {
      VaultEntityType.password => _passwords.addAll([item as PasswordItem]),
      VaultEntityType.card => _cards.addAll([item as BankCard]),
      VaultEntityType.note => _notes.addAll([item as SecureNote]),
      VaultEntityType.identity => _identities.addAll([item as Identity]),
      VaultEntityType.otp => _otp.addAll([item as OtpAccount]),
    };
  }

  VaultItemRepository<VaultItem> _repoFor(VaultEntityType type) =>
      switch (type) {
        VaultEntityType.password => _passwords,
        VaultEntityType.card => _cards,
        VaultEntityType.note => _notes,
        VaultEntityType.identity => _identities,
        VaultEntityType.otp => _otp,
      };

  /// Новый id, свежие метки, чистый vectorClock — это локальное создание,
  /// а не sync-запись. id отправителя не переносим (коллизии).
  VaultItem _rebase(VaultEntityType type, VaultItem item) {
    final now = DateTime.now().toUtc();
    final id = _newId();
    return switch (type) {
      VaultEntityType.password => (item as PasswordItem).copyWith(
        id: id,
        createdAt: now,
        updatedAt: now,
        deletedAt: null,
        vectorClock: const {},
        favorite: false,
      ),
      VaultEntityType.card => (item as BankCard).copyWith(
        id: id,
        createdAt: now,
        updatedAt: now,
        deletedAt: null,
        vectorClock: const {},
        favorite: false,
      ),
      VaultEntityType.note => (item as SecureNote).copyWith(
        id: id,
        createdAt: now,
        updatedAt: now,
        deletedAt: null,
        vectorClock: const {},
        favorite: false,
      ),
      VaultEntityType.identity => (item as Identity).copyWith(
        id: id,
        createdAt: now,
        updatedAt: now,
        deletedAt: null,
        vectorClock: const {},
        favorite: false,
      ),
      VaultEntityType.otp => (item as OtpAccount).copyWith(
        id: id,
        createdAt: now,
        updatedAt: now,
        deletedAt: null,
        vectorClock: const {},
        favorite: false,
      ),
    };
  }

  VaultEntityType _typeFromWire(String wire) {
    for (final t in VaultEntityType.values) {
      if (t.name == wire) return t;
    }
    throw const ShareFormatException();
  }

  /// 128 бит случайности. Если в проекте есть IdGenerator — подставь его.
  String _newId() => List.generate(
    16,
    (_) => _random.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ).join();
}
