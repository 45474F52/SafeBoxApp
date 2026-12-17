import 'package:safebox/domain/vault/integrity_report.dart';

/// Read-only диагностика хранилища.
abstract interface class VaultIntegrityService {
  Future<IntegrityReport> run();
}
