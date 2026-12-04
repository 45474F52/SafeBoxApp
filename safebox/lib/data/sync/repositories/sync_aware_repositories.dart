import 'package:safebox/data/sync/repositories/sync_aware_vault_repository.dart';
import 'package:safebox/domain/entities/bank_card.dart';
import 'package:safebox/domain/entities/identity.dart';
import 'package:safebox/domain/entities/otp_account.dart';
import 'package:safebox/domain/entities/password_item.dart';
import 'package:safebox/domain/entities/secure_note.dart';
import 'package:safebox/domain/entities/vault_entity_type.dart';
import 'package:safebox/domain/repositories/cards_repository.dart';
import 'package:safebox/domain/repositories/identities_repository.dart';
import 'package:safebox/domain/repositories/notes_repository.dart';
import 'package:safebox/domain/repositories/otp_repository.dart';
import 'package:safebox/domain/repositories/passwords_repository.dart';

final class SyncAwarePasswordsRepository
    extends SyncAwareVaultRepository<PasswordItem>
    implements PasswordsRepository {
  SyncAwarePasswordsRepository({
    required super.inner,
    required super.state,
    required super.nodeId,
    required super.notify,
  }) : super(
         type: VaultEntityType.password,
         withClock: (item, clock) => item.copyWith(vectorClock: clock),
       );
}

final class SyncAwareCardsRepository extends SyncAwareVaultRepository<BankCard>
    implements CardsRepository {
  SyncAwareCardsRepository({
    required super.inner,
    required super.state,
    required super.nodeId,
    required super.notify,
  }) : super(
         type: VaultEntityType.card,
         withClock: (item, clock) => item.copyWith(vectorClock: clock),
       );
}

final class SyncAwareNotesRepository
    extends SyncAwareVaultRepository<SecureNote>
    implements NotesRepository {
  SyncAwareNotesRepository({
    required super.inner,
    required super.state,
    required super.nodeId,
    required super.notify,
  }) : super(
         type: VaultEntityType.note,
         withClock: (item, clock) => item.copyWith(vectorClock: clock),
       );
}

final class SyncAwareIdentitiesRepository
    extends SyncAwareVaultRepository<Identity>
    implements IdentitiesRepository {
  SyncAwareIdentitiesRepository({
    required super.inner,
    required super.state,
    required super.nodeId,
    required super.notify,
  }) : super(
         type: VaultEntityType.identity,
         withClock: (item, clock) => item.copyWith(vectorClock: clock),
       );
}

final class SyncAwareOtpRepository extends SyncAwareVaultRepository<OtpAccount>
    implements OtpRepository {
  SyncAwareOtpRepository({
    required super.inner,
    required super.state,
    required super.nodeId,
    required super.notify,
  }) : super(
         type: VaultEntityType.otp,
         withClock: (item, clock) => item.copyWith(vectorClock: clock),
       );
}
