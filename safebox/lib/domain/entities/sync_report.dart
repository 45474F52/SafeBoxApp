import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:safebox/domain/entities/sync_conflict.dart';

part 'sync_report.freezed.dart';

@freezed
abstract class SyncReport with _$SyncReport {
  const SyncReport._();

  const factory SyncReport({
    @Default(0) int imported,
    @Default(0) int updated,
    @Default(0) int deleted,
    @Default(0) int skippedSelf,
    @Default(0) int skippedDuplicate,
    @Default(0) int pulled,
    @Default(0) int pushed,
    @Default(<SyncConflict>[]) List<SyncConflict> conflicts,
  }) = _SyncReport;

  bool get hasConflicts => conflicts.isNotEmpty;

  bool get hasVisibleChanges =>
      pushed > 0 ||
      imported > 0 ||
      updated > 0 ||
      deleted > 0 ||
      skippedSelf > 0 ||
      skippedDuplicate > 0 ||
      conflicts.isNotEmpty;

  SyncReport plus(SyncReport other) => SyncReport(
    imported: imported + other.imported,
    updated: updated + other.updated,
    deleted: deleted + other.deleted,
    skippedSelf: skippedSelf + other.skippedSelf,
    skippedDuplicate: skippedDuplicate + other.skippedDuplicate,
    pulled: pulled + other.pulled,
    pushed: pushed + other.pushed,
    conflicts: [...conflicts, ...other.conflicts],
  );
}
