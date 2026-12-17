import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Прогресс массового восстановления из истории. null = ничего не идёт.
/// Immutable, пересоздаётся на каждый publish (стиль UndoQueueState).
final class HistoryRestoreProgress {
  const HistoryRestoreProgress({
    required this.total,
    this.processed = 0,
    this.restored = 0,
    this.failed = 0,
    this.cancelRequested = false,
    this.isDone = false,
    this.cancelled = false,
  });

  final int total;

  /// Обработано (успех + ошибки) — для progressbar и «X из Y».
  final int processed;
  final int restored;
  final int failed;
  final bool cancelRequested;
  final bool isDone;
  final bool cancelled;

  HistoryRestoreProgress copyWith({
    int? processed,
    int? restored,
    int? failed,
    bool? cancelRequested,
    bool? isDone,
    bool? cancelled,
  }) => HistoryRestoreProgress(
    total: total,
    processed: processed ?? this.processed,
    restored: restored ?? this.restored,
    failed: failed ?? this.failed,
    cancelRequested: cancelRequested ?? this.cancelRequested,
    isDone: isDone ?? this.isDone,
    cancelled: cancelled ?? this.cancelled,
  );
}

/// Screen-scoped: живёт, пока экран истории слушает прогресс.
final historyRestoreProgressProvider =
    NotifierProvider.autoDispose<
      HistoryRestoreProgressController,
      HistoryRestoreProgress?
    >(HistoryRestoreProgressController.new);

final class HistoryRestoreProgressController
    extends Notifier<HistoryRestoreProgress?> {
  @override
  HistoryRestoreProgress? build() => null;

  void begin({required int total}) =>
      state = HistoryRestoreProgress(total: total);

  void markCancelRequested() {
    final s = state;
    if (s == null || s.isDone) return;
    state = s.copyWith(cancelRequested: true);
  }

  void update({required int processed, required int restored}) {
    final s = state;
    if (s == null || s.isDone) return;
    state = s.copyWith(processed: processed, restored: restored);
  }

  void finish({
    required int restored,
    required int total,
    required int failed,
    required bool cancelled,
  }) {
    state = HistoryRestoreProgress(
      total: total,
      processed: restored + failed,
      restored: restored,
      failed: failed,
      cancelled: cancelled,
      isDone: true,
    );
  }

  void clear() => state = null;
}
