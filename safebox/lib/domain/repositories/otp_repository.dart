import 'package:safebox/domain/entities/otp_account.dart';
import 'package:safebox/domain/repositories/vault_item_repository.dart';

abstract interface class OtpRepository
    implements VaultItemRepository<OtpAccount> {}
