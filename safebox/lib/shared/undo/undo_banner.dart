import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';

import 'undo_controller.dart';
import 'undo_messages.dart';
import 'undo_state.dart';

/// Токены плашки. Вынести в theme-токены при рефакторинге app/theme.
abstract final class _Tokens {
  static const animation = Duration(milliseconds: 220);
  static const outerPadding = EdgeInsets.symmetric(horizontal: 16, vertical: 8);
  static const contentPadding = EdgeInsets.fromLTRB(16, 12, 16, 0);
  static const radius = BorderRadius.all(Radius.circular(12));
  static const elevation = 3.0;
  static const gap = 8.0;
  static const barHeight = 3.0;
}

/// Обёртка: ref + l10n. Вся геометрия и рендер — в dumb [_UndoBannerView].
class UndoBanner extends ConsumerStatefulWidget {
  const UndoBanner({super.key});

  @override
  ConsumerState<UndoBanner> createState() => _UndoBannerState();
}

class _UndoBannerState extends ConsumerState<UndoBanner> {
  /// Последнее непустое содержимое — чтобы анимация исчезновения
  /// проигрывалась с контентом, а не с пустотой.
  _BannerData? _last;

  /// Ключ Dismissible фиксируется на время показа и меняется только
  /// при новом показе. Иначе после dismissTop() виджет с dismissed-ключом
  /// остаётся в дереве на время анимации → ассерт Flutter.
  int? _shownId;

  /// Пока идёт анимация ухода, контент держим в дереве.
  bool _leaving = false;
  Timer? _leaveTimer;

  @override
  void dispose() {
    _leaveTimer?.cancel();
    super.dispose();
  }

  void _scheduleLeave() {
    if (_leaving) return;
    _leaving = true;
    _leaveTimer?.cancel();
    _leaveTimer = Timer(_Tokens.animation, () {
      if (!mounted) return;
      setState(() {
        _leaving = false;
        _last = null;
        _shownId = null;
      });
    });
  }

  void _cancelLeave() {
    _leaveTimer?.cancel();
    _leaveTimer = null;
    _leaving = false;
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(undoControllerProvider);
    final current = state.current;
    final controller = ref.read(undoControllerProvider.notifier);

    final visible = current != null;

    if (current != null) {
      final texts = resolveUndoTexts(
        context.l10n,
        current.messageKey,
        count: current.count,
      );

      final String message;
      final String primaryLabel;
      final String secondaryLabel;
      final Future<void> Function() onPrimary;
      final Future<void> Function() onSecondary;

      switch (state.failure) {
        case null:
          message = texts.message;
          primaryLabel = context.l10n.undoCancel;
          secondaryLabel = texts.commitLabel;
          onPrimary = controller.undoNow;
          onSecondary = controller.commitNow;
        case UndoAction.commit:
          message = context.l10n.undoCommitFailed;
          primaryLabel = context.l10n.undoRetry;
          secondaryLabel = context.l10n.undoCancel;
          onPrimary = controller.commitNow;
          onSecondary = () async => controller.dismissTop();
        case UndoAction.undo:
          message = context.l10n.undoUndoFailed;
          primaryLabel = context.l10n.undoRetry;
          secondaryLabel = context.l10n.undoCancel;
          onPrimary = controller.undoNow;
          onSecondary = () async => controller.dismissTop();
      }

      _cancelLeave();
      _shownId = current.id;
      _last = _BannerData(
        id: current.id,
        message: message,
        progress: current.progress,
        isError: state.failure != null,
        moreCount: state.waitingCount,
        primaryLabel: primaryLabel,
        secondaryLabel: secondaryLabel,
        onPrimary: onPrimary,
        onSecondary: onSecondary,
      );
    } else if (_last != null) {
      _scheduleLeave();
    }

    final data = _last;

    return IgnorePointer(
      ignoring: !visible || state.isBusy,
      child: AnimatedSlide(
        offset: visible ? Offset.zero : const Offset(0, 1),
        duration: _Tokens.animation,
        curve: Curves.easeOutCubic,
        child: AnimatedOpacity(
          opacity: visible ? 1 : 0,
          duration: _Tokens.animation,
          child: data == null
              ? const SizedBox.shrink()
              : _UndoBannerView(
                  // Ключ стабилен на весь показ, включая анимацию ухода.
                  operationId: _shownId ?? data.id,
                  message: data.message,
                  progress: data.progress,
                  busy: state.isBusy,
                  isError: data.isError,
                  moreLabel: data.moreCount > 0
                      ? context.l10n.undoMore(data.moreCount)
                      : null,
                  primaryLabel: data.primaryLabel,
                  secondaryLabel: data.secondaryLabel,
                  onPrimary: data.onPrimary,
                  onSecondary: data.onSecondary,
                  onDismiss: controller.dismissTop,
                ),
        ),
      ),
    );
  }
}

final class _BannerData {
  const _BannerData({
    required this.id,
    required this.message,
    required this.progress,
    required this.isError,
    required this.moreCount,
    required this.primaryLabel,
    required this.secondaryLabel,
    required this.onPrimary,
    required this.onSecondary,
  });

  final int id;
  final String message;
  final double progress;
  final bool isError;
  final int moreCount;
  final String primaryLabel;
  final String secondaryLabel;
  final Future<void> Function() onPrimary;
  final Future<void> Function() onSecondary;
}

class _UndoBannerView extends StatelessWidget {
  const _UndoBannerView({
    required this.operationId,
    required this.message,
    required this.progress,
    required this.busy,
    required this.isError,
    required this.moreLabel,
    required this.primaryLabel,
    required this.secondaryLabel,
    required this.onPrimary,
    required this.onSecondary,
    required this.onDismiss,
  });

  final int operationId;
  final String message;
  final double progress;
  final bool busy;
  final bool isError;
  final String? moreLabel;
  final String primaryLabel;
  final String secondaryLabel;
  final Future<void> Function() onPrimary;
  final Future<void> Function() onSecondary;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final background = isError
        ? scheme.errorContainer
        : scheme.surfaceContainerHighest;
    final foreground = isError ? scheme.onErrorContainer : scheme.onSurface;
    final actionColor = isError ? scheme.onErrorContainer : scheme.primary;

    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: _Tokens.outerPadding,
          child: Dismissible(
            key: ValueKey(operationId),
            direction: DismissDirection.endToStart,
            // Уходим сами через AnimatedSlide родителя: системная
            // resize-анимация Dismissible конфликтовала бы с ней.
            resizeDuration: null,
            dismissThresholds: const {DismissDirection.endToStart: 0.4},
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 24.0),
              decoration: BoxDecoration(
                color: scheme.error,
                borderRadius: _Tokens.radius,
              ),
              child: Icon(Icons.delete_outline, color: scheme.onError),
            ),
            onDismissed: (_) => onDismiss(),
            child: Material(
              color: background,
              elevation: _Tokens.elevation,
              borderRadius: _Tokens.radius,
              clipBehavior: Clip.antiAlias,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: _Tokens.contentPadding,
                    child: Row(
                      children: [
                        Expanded(
                          child: AnimatedSwitcher(
                            duration: _Tokens.animation,
                            child: Text(
                              message,
                              key: ValueKey<String>('$operationId-$isError'),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: foreground,
                              ),
                            ),
                          ),
                        ),
                        if (moreLabel != null) ...[
                          const SizedBox(width: _Tokens.gap),
                          Text(
                            moreLabel!,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: foreground,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: busy ? null : () => unawaited(onPrimary()),
                        style: TextButton.styleFrom(
                          foregroundColor: actionColor,
                        ),
                        child: Text(primaryLabel),
                      ),
                      const SizedBox(width: _Tokens.gap),
                      TextButton(
                        onPressed: busy ? null : () => unawaited(onSecondary()),
                        style: TextButton.styleFrom(
                          foregroundColor: actionColor,
                        ),
                        child: Text(secondaryLabel),
                      ),
                      const SizedBox(width: _Tokens.gap),
                    ],
                  ),
                  SizedBox(
                    height: _Tokens.barHeight,
                    child: isError
                        ? null
                        : LinearProgressIndicator(
                            value: busy ? null : progress,
                            minHeight: _Tokens.barHeight,
                            backgroundColor: Colors.transparent,
                            color: actionColor,
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
