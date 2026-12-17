import 'package:safebox/domain/entities/sync_decision.dart';
import 'package:safebox/domain/entities/sync_result.dart';

abstract interface class SyncRepository {
  Future<SyncResult> sync(SyncDecision decision);
}
