import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:safebox/domain/entities/sync_conflict.dart';

part 'sync_report.freezed.dart';

@freezed
abstract class SyncReport with _$SyncReport {
  const SyncReport._();

  const factory SyncReport({
    @Default(0) int applied,
    @Default(0) int skipped,
    @Default(0) int purged,
    @Default(0) int pushed,
    @Default(0) int pulled,
    @Default(<SyncConflict>[]) List<SyncConflict> conflicts,
  }) = _SyncReport;

  bool get hasConflicts => conflicts.isNotEmpty;

  SyncReport plus(SyncReport other) => SyncReport(
    applied: applied + other.applied,
    skipped: skipped + other.skipped,
    purged: purged + other.purged,
    pushed: pushed + other.pushed,
    pulled: pulled + other.pulled,
    conflicts: [...conflicts, ...other.conflicts],
  );
}
