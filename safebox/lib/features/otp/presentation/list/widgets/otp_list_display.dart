import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/app/providers/contracts.dart';
import 'package:safebox/core/utils/sensitive.dart';
import 'package:safebox/domain/entities/otp_account.dart';
import 'package:safebox/features/otp/application/otp_code_generator.dart';
import 'package:safebox/features/otp/application/otp_hotp_controller.dart';

const Duration _kTick = Duration(seconds: 1);
const double _kRingSize = 28;
const double _kRingStroke = 3;
const int _kExpiringSeconds = 5;
const BorderRadius _kCodeRadius = BorderRadius.all(Radius.circular(8));
const EdgeInsets _kCodePadding = EdgeInsets.symmetric(
  horizontal: 6,
  vertical: 4,
);
const SizedBox _kGap = SizedBox(width: 4);

/// Код + обратный отсчёт (TOTP) / счётчик + «следующий код» (HOTP).
/// Тикер локальный: setState перерисовывает только этот виджет.
class OtpCodeDisplay extends ConsumerStatefulWidget {
  const OtpCodeDisplay({super.key, required this.account});

  final OtpAccount account;

  @override
  ConsumerState<OtpCodeDisplay> createState() => _OtpCodeDisplayState();
}

class _OtpCodeDisplayState extends ConsumerState<OtpCodeDisplay> {
  Timer? _ticker;
  String? _code;
  int _step = -1;
  int _remaining = 0;

  bool get _isHotp => widget.account.type == OtpType.hotp;

  @override
  void initState() {
    super.initState();
    _recompute(DateTime.now().millisecondsSinceEpoch);
    if (!_isHotp) {
      _ticker = Timer.periodic(_kTick, (_) => _onTick());
    }
  }

  @override
  void didUpdateWidget(covariant OtpCodeDisplay oldWidget) {
    super.didUpdateWidget(oldWidget);
    final a = widget.account;
    final b = oldWidget.account;
    if (a.secret.value != b.secret.value ||
        a.type != b.type ||
        a.algorithm != b.algorithm ||
        a.digits != b.digits ||
        a.periodSeconds != b.periodSeconds ||
        a.counter != b.counter) {
      setState(() => _recompute(DateTime.now().millisecondsSinceEpoch));
    }
    if (a.type != b.type) {
      _ticker?.cancel();
      _ticker = null;
      if (!_isHotp) {
        _ticker = Timer.periodic(_kTick, (_) => _onTick());
      }
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _ticker = null;
    super.dispose();
  }

  void _recompute(int nowMs) {
    final period = widget.account.periodSeconds;
    _code = OtpCodeGenerator.generate(widget.account, nowMs: nowMs);
    _step = OtpCodeGenerator.step(period, nowMs: nowMs);
    _remaining = OtpCodeGenerator.remainingSeconds(period, nowMs: nowMs);
  }

  void _onTick() {
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final period = widget.account.periodSeconds;
    final step = OtpCodeGenerator.step(period, nowMs: nowMs);
    final remaining = OtpCodeGenerator.remainingSeconds(period, nowMs: nowMs);
    if (step == _step && remaining == _remaining) return;
    setState(() {
      // Новый период — перегенерация, отсчёт начинается заново.
      if (step != _step) {
        _code = OtpCodeGenerator.generate(widget.account, nowMs: nowMs);
        _step = step;
      }
      _remaining = remaining;
    });
  }

  Future<void> _copy() async {
    final code = _code;
    if (code == null || code.isEmpty) return;
    final messenger = ScaffoldMessenger.of(context);
    final text = context.l10n.otpCopied;
    await ref.read(clipboardServiceProvider).copySensitive(Sensitive(code));
    if (!mounted) return;
    messenger.showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final code = _code;
    final color = !_isHotp && _remaining <= _kExpiringSeconds
        ? scheme.error
        : scheme.primary;
    if (_isHotp) {
      final busy = ref.watch(otpHotpControllerProvider);
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            borderRadius: _kCodeRadius,
            onTap: code == null ? null : _copy,
            child: Padding(
              padding: _kCodePadding,
              child: code == null
                  ? Text(
                      context.l10n.otpCodeUnavailable,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.error,
                      ),
                    )
                  : Text(
                      OtpCodeGenerator.format(code),
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: color,
                        letterSpacing: 1.2,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
            ),
          ),
          _kGap,
          Text(
            '#${widget.account.counter}',
            style: theme.textTheme.labelSmall?.copyWith(
              color: scheme.onSurfaceVariant,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          SizedBox(
            width: _kRingSize,
            height: _kRingSize,
            child: IconButton(
              padding: EdgeInsets.zero,
              iconSize: 20,
              tooltip: context.l10n.otpNextCode,
              onPressed: busy
                  ? null
                  : () => ref
                        .read(otpHotpControllerProvider.notifier)
                        .increment(widget.account),
              icon: const Icon(Icons.refresh),
            ),
          ),
        ],
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          borderRadius: _kCodeRadius,
          onTap: code == null ? null : _copy,
          child: Padding(
            padding: _kCodePadding,
            child: code == null
                ? Text(
                    context.l10n.otpCodeUnavailable,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.error,
                    ),
                  )
                : Text(
                    OtpCodeGenerator.format(code),
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: color,
                      letterSpacing: 1.2,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
          ),
        ),
        _kGap,
        _CountdownRing(
          remaining: _remaining,
          period: widget.account.periodSeconds,
          color: color,
          semanticsLabel: context.l10n.otpSecondsLeft(_remaining),
        ),
      ],
    );
  }
}

class _CountdownRing extends StatelessWidget {
  const _CountdownRing({
    required this.remaining,
    required this.period,
    required this.color,
    required this.semanticsLabel,
  });

  final int remaining;
  final int period;
  final Color color;
  final String semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      label: semanticsLabel,
      child: SizedBox(
        width: _kRingSize,
        height: _kRingSize,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CircularProgressIndicator(
              value: period <= 0 ? 0 : remaining / period,
              strokeWidth: _kRingStroke,
              color: color,
              backgroundColor: theme.colorScheme.outlineVariant,
            ),
            Text(
              '$remaining',
              style: theme.textTheme.labelSmall?.copyWith(
                color: color,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
