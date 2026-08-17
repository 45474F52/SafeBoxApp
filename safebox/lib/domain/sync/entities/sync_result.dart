import 'package:safebox/domain/sync/entities/sync_result_type.dart';

final class SyncResult {
  final SyncResultType type;
  final String message;

  const SyncResult({required this.type, required this.message});
  
  const SyncResult._done({required String message}) : this(type: SyncResultType.done, message: message);
  const SyncResult._cancelled({required String message}) : this(type: SyncResultType.cancelled, message: message);
  const SyncResult._error({required String message}) : this(type: SyncResultType.error, message: message);

  const factory SyncResult.done({required String message}) = SyncResult._done;
  const factory SyncResult.cancelled({required String message}) = SyncResult._cancelled;
  const factory SyncResult.error({required String message}) = SyncResult._error;
}