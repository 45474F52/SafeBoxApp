import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/domain/entities/vault_entity_type.dart';
import 'package:safebox/domain/export_import/export_service.dart';
import 'package:safebox/domain/session/vault_busy.dart';

typedef ExportOutcome = ({int exported, bool cancelled, String? errorKey});

/// Состояние — isExporting.
final exportControllerProvider = NotifierProvider<ExportController, bool>(
  ExportController.new,
);

final class ExportController extends Notifier<bool> {
  @override
  bool build() => false;

  Future<ExportOutcome> exportCsv({
    required VaultEntityType entityType,
    required String fieldDelimiter,
    required bool withBom,
  }) async {
    if (state) return (exported: 0, cancelled: true, errorKey: null);
    state = true;
    // Системный диалог уводит приложение в фон — авто-lock не должен стрелять.
    final busy = ref.read(vaultBusyProvider.notifier)..begin();
    try {
      final result = await ref
          .read(exportServiceProvider)
          .exportEntityCsv(
            entityType,
            fieldDelimiter: fieldDelimiter,
            withBom: withBom,
          );
      if (result.exported == 0) {
        return (exported: 0, cancelled: false, errorKey: 'exportEmpty');
      }
      if (!result.saved) {
        return (exported: 0, cancelled: true, errorKey: null);
      }
      return (exported: result.exported, cancelled: false, errorKey: null);
    } catch (e) {
      AppLogger.error('CSV export failed (${e.runtimeType})');
      return (exported: 0, cancelled: false, errorKey: 'exportFailed');
    } finally {
      busy.end();
      state = false;
    }
  }
}
