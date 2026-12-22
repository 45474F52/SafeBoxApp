import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Прогресс удаления из истории. null = ничего не идёт.
final class HistoryDeleteProgress {
  const HistoryDeleteProgress({
    required this.total,
    this.processed = 0,
    this.failed = 0,
    this.cancelRequested = false,
    this.isDone = false,
    this.cancelled = false,
  });

  final int total;
  final int processed;
  final int failed;
  final bool cancelRequested;
  final bool isDone;
  final bool cancelled;

  HistoryDeleteProgress copyWith({
    int? processed,
    int? failed,
    bool? cancelRequested,
    bool? isDone,
    bool? cancelled,
  }) => HistoryDeleteProgress(
    total: total,
    processed: processed ?? this.processed,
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

  void update({required int processed}) {
    if (!ref.mounted) return;
    final s = state;
    if (s == null || s.isDone) return;
    state = s.copyWith(processed: processed);
  }

  void finish({
    required int processed,
    required int failed,
    required bool cancelled,
  }) {
    if (!ref.mounted) return;
    state = HistoryDeleteProgress(
      total: state?.total ?? (processed + failed),
      processed: processed,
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
