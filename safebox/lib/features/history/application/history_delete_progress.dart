import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Прогресс удаления из истории. null = ничего не идёт.
/// Immutable, пересоздаётся на каждый publish (стиль HistoryRestoreProgress).
final class HistoryDeleteProgress {
  const HistoryDeleteProgress({
    required this.total,
    this.processed = 0,
    this.deleted = 0,
    this.failed = 0,
    this.cancelRequested = false,
    this.isDone = false,
    this.cancelled = false,
  });

  final int total;

  /// Обработано (успех + ошибки) — для progressbar и «X из Y».
  final int processed;

  /// Успешно удалено — для итогового snackbar.
  final int deleted;
  final int failed;
  final bool cancelRequested;
  final bool isDone;
  final bool cancelled;

  HistoryDeleteProgress copyWith({
    int? processed,
    int? deleted,
    int? failed,
    bool? cancelRequested,
    bool? isDone,
    bool? cancelled,
  }) => HistoryDeleteProgress(
    total: total,
    processed: processed ?? this.processed,
    deleted: deleted ?? this.deleted,
    failed: failed ?? this.failed,
    cancelRequested: cancelRequested ?? this.cancelRequested,
    isDone: isDone ?? this.isDone,
    cancelled: cancelled ?? this.cancelled,
  );
}

final historyDeleteProgressProvider =
    NotifierProvider.autoDispose<
      HistoryDeleteProgressController,
      HistoryDeleteProgress?
    >(HistoryDeleteProgressController.new);

final class HistoryDeleteProgressController
    extends Notifier<HistoryDeleteProgress?> {
  @override
  HistoryDeleteProgress? build() => null;

  void begin({required int total}) {
    if (!ref.mounted) return;
    state = HistoryDeleteProgress(total: total);
  }

  void markCancelRequested() {
    if (!ref.mounted) return;
    final s = state;
    if (s == null || s.isDone) return;
    state = s.copyWith(cancelRequested: true);
  }

  void update({required int processed, required int deleted}) {
    if (!ref.mounted) return;
    final s = state;
    if (s == null || s.isDone) return;
    state = s.copyWith(processed: processed, deleted: deleted);
  }

  void finish({
    required int deleted,
    required int total,
    required int failed,
    required bool cancelled,
  }) {
    if (!ref.mounted) return;
    state = HistoryDeleteProgress(
      total: total,
      processed: deleted + failed,
      deleted: deleted,
      failed: failed,
      cancelled: cancelled,
      isDone: true,
    );
  }

  void clear() {
    if (!ref.mounted) return;
    state = null;
  }
}
