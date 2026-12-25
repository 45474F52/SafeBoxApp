import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/providers/contracts.dart';

import 'package:safebox/domain/entities/audit_event.dart';

enum AuditLogFilter { all, logins, errors, changes }

class AuditLogData {
  const AuditLogData({
    required this.events,
    required this.offset,
    required this.canLoadMore,
    this.filter = AuditLogFilter.all,
    this.isLoadingMore = false,
    this.errorKey,
  });

  final List<AuditEvent> events;
  final AuditLogFilter filter;
  final int offset;
  final bool canLoadMore;
  final bool isLoadingMore;
  final String? errorKey;

  AuditLogData copyWith({
    List<AuditEvent>? events,
    AuditLogFilter? filter,
    int? offset,
    bool? canLoadMore,
    bool? isLoadingMore,
    String? errorKey,
  }) {
    return AuditLogData(
      events: events ?? this.events,
      offset: offset ?? this.offset,
      filter: filter ?? this.filter,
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

  void setFilter(AuditLogFilter? filter) {
    final current = state.value;
    if (current == null || current.filter == filter) return;
    state = AsyncData(current.copyWith(filter: filter));
  }

  List<AuditEvent> filteredEvents(AuditLogData data) {
    if (data.filter == AuditLogFilter.all) return data.events;
    return data.events
        .where((e) => _matches(e.type, data.filter))
        .toList(growable: false);
  }

  bool _matches(AuditEventType type, AuditLogFilter filter) {
    return switch (filter) {
      AuditLogFilter.all => true,
      AuditLogFilter.logins => _isLogin(type),
      AuditLogFilter.errors => _isError(type),
      AuditLogFilter.changes => _isChange(type),
    };
  }

  bool _isLogin(AuditEventType type) {
    return type == AuditEventType.unlockSuccess ||
        type == AuditEventType.unlockFailure ||
        type == AuditEventType.lockoutTriggered ||
        type == AuditEventType.biometricsEnabled ||
        type == AuditEventType.biometricsDisabled ||
        type == AuditEventType.usbKeyCreated ||
        type == AuditEventType.usbKeyDeleted ||
        type == AuditEventType.usbUnlockSuccess ||
        type == AuditEventType.usbUnlockFailure ||
        type == AuditEventType.emergencyAccessActivated;
  }

  bool _isError(AuditEventType type) {
    return type == AuditEventType.unlockFailure ||
        type == AuditEventType.lockoutTriggered ||
        type == AuditEventType.usbUnlockFailure ||
        type == AuditEventType.syncFailed;
  }

  bool _isChange(AuditEventType type) {
    return type == AuditEventType.masterPasswordCreated ||
        type == AuditEventType.masterPasswordChanged ||
        type == AuditEventType.biometricsEnabled ||
        type == AuditEventType.biometricsDisabled ||
        type == AuditEventType.usbKeyCreated ||
        type == AuditEventType.usbKeyDeleted ||
        type == AuditEventType.vaultCleared ||
        type == AuditEventType.backupCreated ||
        type == AuditEventType.backupRestored ||
        type == AuditEventType.emergencyAccessActivated ||
        type == AuditEventType.syncCompleted;
  }
}
