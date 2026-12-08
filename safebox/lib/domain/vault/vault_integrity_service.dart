import 'package:riverpod/riverpod.dart';
import 'package:safebox/domain/vault/integrity_report.dart';

/// Read-only диагностика хранилища.
abstract interface class VaultIntegrityService {
  Future<IntegrityReport> run();
}

final vaultIntegrityServiceProvider = Provider<VaultIntegrityService>(
  (ref) => throw UnimplementedError(
    'VaultIntegrityService: нужен override в app/providers',
  ),
);
