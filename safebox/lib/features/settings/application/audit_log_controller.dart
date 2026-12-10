import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:safebox/domain/entities/audit_event.dart';
import 'package:safebox/domain/repositories/audit_log_repository.dart';

class AuditLogData {
  const AuditLogData({
    required this.events,
    required this.offset,
    required this.canLoadMore,
    this.isLoadingMore = false,
    this.errorKey,
  });

  final List<AuditEvent> events;
  final int offset;
  final bool canLoadMore;
  final bool isLoadingMore;
  final String? errorKey;

  AuditLogData copyWith({
    List<AuditEvent>? events,
    int? offset,
    bool? canLoadMore,
    bool? isLoadingMore,
    String? errorKey,
  }) {
    return AuditLogData(
      events: events ?? this.events,
      offset: offset ?? this.offset,
      canLoadMore: canLoadMore ?? this.canLoadMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      errorKey: errorKey,
    );
  }
}

final auditLogControllerProvider =
    AsyncNotifierProvider.autoDispose<AuditLogController, AuditLogData>(
      AuditLogController.new,
    );

final class AuditLogController extends AsyncNotifier<AuditLogData> {
  static const int _pageSize = 100;

  @override
  Future<AuditLogData> build() async {
    final repository = ref.read(auditLogRepositoryProvider);
    final events = await repository.getEvents(limit: _pageSize, offset: 0);

    return AuditLogData(
      events: events,
      offset: events.length,
      canLoadMore: events.length == _pageSize,
    );
  }

  Future<void> loadMore() async {
    final current = state.value;
    if (current == null) return;
    if (!current.canLoadMore) return;
    if (current.isLoadingMore) return;

    state = AsyncData(current.copyWith(isLoadingMore: true, errorKey: null));

    try {
      final repository = ref.read(auditLogRepositoryProvider);
      final more = await repository.getEvents(
        limit: _pageSize,
        offset: current.offset,
      );

      state = AsyncData(
        current.copyWith(
          events: [...current.events, ...more],
          offset: current.offset + more.length,
          canLoadMore: more.length == _pageSize,
          isLoadingMore: false,
          errorKey: null,
        ),
      );
    } catch (_) {
      state = AsyncData(
        current.copyWith(
          isLoadingMore: false,
          errorKey: 'auditLogLoadMoreFailed',
        ),
      );
    }
  }

  Future<String?> clear() async {
    try {
      await ref.read(auditLogRepositoryProvider).clear();

      state = AsyncData(
        const AuditLogData(
          events: <AuditEvent>[],
          offset: 0,
          canLoadMore: false,
        ),
      );

      return null;
    } catch (_) {
      return 'auditLogClearFailed';
    }
  }
}
