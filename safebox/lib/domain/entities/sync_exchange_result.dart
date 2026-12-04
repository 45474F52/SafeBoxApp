import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:safebox/domain/entities/sync_report.dart';

part 'sync_exchange_result.freezed.dart';

@freezed
abstract class SyncExchangeResult with _$SyncExchangeResult {
  const factory SyncExchangeResult({
    required String status,
    required int revision,
    @Default(SyncReport()) SyncReport report,
  }) = _SyncExchangeResult;
}
