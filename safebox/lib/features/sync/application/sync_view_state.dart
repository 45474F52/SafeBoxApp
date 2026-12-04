import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:safebox/domain/entities/sync_report.dart';

part 'sync_view_state.freezed.dart';

@freezed
abstract class SyncViewState with _$SyncViewState {
  const factory SyncViewState({
    @Default(false) bool busy,
    String? messageKey,
    @Default(false) bool isError,
    SyncReport? report,
  }) = _SyncViewState;
}
