import 'package:riverpod/riverpod.dart';
import 'package:safebox/domain/entities/otp_account.dart';
import 'package:safebox/domain/repositories/vault_item_repository.dart';

/// Генерация кодов — не ответственность репозитория.
abstract interface class OtpRepository
    implements VaultItemRepository<OtpAccount> {}

final otpRepositoryProvider = Provider<OtpRepository>(
  (ref) =>
      throw UnimplementedError('OtpRepository: нужен override в app/providers'),
);
