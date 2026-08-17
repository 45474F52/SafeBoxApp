import 'dart:async';

import 'package:flutter/material.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/app/l10n/strings.dart';
import 'package:safebox/models/data_types/stack.dart' as data_structure;

final class UndoNotification {
  final _operationStack = data_structure.Stack<_Operation>();
  _Operation? _current;

  void startAction({
    required BuildContext context,
    required Duration undoDuration,
    required String item,
    required void Function() beforeTimer,
    required void Function() afterTimer,
    required void Function() undo,
  }) {
    _current?.pause();

    final operation = _Operation(
      context: context,
      duration: undoDuration,
      item: item,
      beforeTimer: beforeTimer,
      afterTimer: afterTimer,
      undo: undo,
      onComplete: _onOperationComplete
    );

    _operationStack.push(operation);
    _current = operation;
    operation.start();
  }

  void _onOperationComplete() {
    if (_operationStack.isNotEmpty) {
      _operationStack.pop();
    }

    if (_operationStack.isNotEmpty) {
      _current = _operationStack.peek;
      _current!.resume();
    } else {
      _current = null;
    }
  }

  void dispose() {
    while (_operationStack.isNotEmpty) {
      final operation = _operationStack.pop();
      operation.cancel();
    }
  }
}

final class _Operation {
  final BuildContext context;
  final Duration duration;
  final String item;
  final void Function() beforeTimer;
  final void Function() afterTimer;
  final void Function() undo;
  final void Function() onComplete;

  Timer? _undoTimer;
  Timer? _countdownTimer;
  int _remainingSeconds = 0;
  bool _isPaused = false;
  bool _isCompleted = false;

  late final AppLocalizations _strings;
  late final ScaffoldMessengerState _scaffoldMessenger;

  _Operation({
    required this.context,
    required this.duration,
    required this.item,
    required this.beforeTimer,
    required this.afterTimer,
    required this.undo,
    required this.onComplete,
  }) {
    _scaffoldMessenger = ScaffoldMessenger.of(context);
    _strings = Strings.of(context);
  }

  void start() {
    if (_isCompleted) {
      return;
    }

    beforeTimer();
    _remainingSeconds = duration.inSeconds;
    _showUndoSnackbar();
    _undoTimer = Timer(duration, _completeOperation);
  }

  void pause() {
    if (_isPaused || _isCompleted) {
      return;
    }

    _countdownTimer?.cancel();
    _undoTimer?.cancel();
    _scaffoldMessenger.hideCurrentSnackBar();
    _isPaused = true;
  }

  void resume() {
    if (!_isPaused || _isCompleted) {
      return;
    }

    _isPaused = false;
    _countdownTimer?.cancel();
    _startCountdownTimer();
    _showUndoSnackbar();
    _undoTimer = Timer(Duration(seconds: _remainingSeconds), _completeOperation);
  }

  void _startCountdownTimer() {
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_isPaused || _isCompleted) {
        timer.cancel();
        return;
      }

      _updateSnackbarState();

      if (_remainingSeconds <= 0) {
        timer.cancel();
        _completeOperation();
      }
    });
  }

  void _updateSnackbarState() {
    _scaffoldMessenger.hideCurrentSnackBar();
    Future.delayed(Duration.zero, () {
      if (!_isPaused && !_isCompleted) {
        _showUndoSnackbar();
      }
    });
  }

  void cancel() {
    if (_isCompleted) {
      return;
    }
    
    _countdownTimer?.cancel();
    _undoTimer?.cancel();
    _scaffoldMessenger.hideCurrentSnackBar();
    _isCompleted = true;
    onComplete();
  }

  void _completeOperation() {
    if (_isCompleted) {
      return;
    }
    
    _isCompleted = true;
    _scaffoldMessenger.hideCurrentSnackBar();
    afterTimer();
    onComplete();
  }

  void _showUndoSnackbar() {
    _scaffoldMessenger.showSnackBar(
      SnackBar(
        content: _buildUndoContent(),
        duration: Duration(seconds: _remainingSeconds + 1),
        behavior: SnackBarBehavior.floating,
        showCloseIcon: true,
        dismissDirection: DismissDirection.horizontal,
        action: SnackBarAction(
          label: _strings.cancel.toUpperCase(),
          onPressed: () {
            _cancelOperation();
          },
        ),
      ),
    );
  }

  Widget _buildUndoContent() {
    return StatefulBuilder(
      builder: (context, setState) {
        _countdownTimer?.cancel();

        _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
          if (!context.mounted || _isPaused || _isCompleted) {
            timer.cancel();
            return;
          }

          setState(() => _remainingSeconds--);

          if (_remainingSeconds <= 0) {
            timer.cancel();
            _completeOperation();
          }
        });

        return Row(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              width: 40.0,
              height: 40.0,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CircularProgressIndicator(
                    value: 1.0,
                    strokeWidth: 3.0,
                    color: Colors.grey[400],
                  ),
                  CircularProgressIndicator(
                    value: _remainingSeconds / duration.inSeconds,
                    strokeWidth: 3.0,
                    color: Colors.green,
                  ),
                  Text(
                    '$_remainingSeconds',
                    style: TextStyle(
                      fontSize: 14.0,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16.0),
            Expanded(
              child: Text(
                '${_strings.delete}: $item',
                style: const TextStyle(fontSize: 14.0, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );
  }

  void _cancelOperation() {
    cancel();
    undo();
  }
}
