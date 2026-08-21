import 'dart:async';
import 'package:flutter/material.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/app/l10n/strings.dart';
import 'package:safebox/app/theme/app_colors.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/domain/vault/contracts/storable_item.dart';

final class UndoManager<T extends StorableItem<T>> {
  UndoManager._internal();

  static final Map<Type, dynamic> _instances = {};

  factory UndoManager() {
    final type = T;
    if (!_instances.containsKey(type)) {
      _instances[type] = UndoManager<T>._internal();
    }
    return _instances[type] as UndoManager<T>;
  }

  final Map<String, _UndoOperation<T>> _operations = {};

  Future<void> deleteWithUndo({
    required BuildContext context,
    required T item,
    required Future<void> Function() onDelete,
    required Future<void> Function(T) onRestore,
    required String Function(T) getItemInfo,
    Duration duration = const Duration(seconds: 10),
  }) async {
    final operationId = item.id;

    _operations[operationId]?.cancel();

    onDelete().catchError((e) {
      AppLogger.error('Ошибка удаления: $e');
    });

    final operation = _UndoOperation<T>(
      id: operationId,
      item: item,
      duration: duration,
      getItemInfo: getItemInfo,
      onRestore: () => onRestore(item),
      onComplete: () => _operations.remove(operationId),
    );

    _operations[operationId] = operation;

    operation.showSnackbar(context);
  }

  void undo(String operationId) {
    _operations[operationId]?.undo();
  }

  void dismiss(String operationId) {
    _operations[operationId]?.dismiss();
  }

  void dispose() {
    for (final operation in _operations.values) {
      operation.cancel();
    }
    _operations.clear();
  }

  static void disposeGlobal() {
    for (var instance in _instances.values.cast<UndoManager>()) {
      instance.dispose();
    }
  }
}

final class _UndoOperation<T extends StorableItem<T>> {
  final String id;
  final T item;
  final Duration duration;
  final String Function(T) getItemInfo;
  final Future<void> Function() onRestore;
  final void Function() onComplete;

  Timer? _timer;
  int _remainingSeconds = 0;
  bool _isCompleted = false;
  bool _isDismissed = false;
  ScaffoldFeatureController<SnackBar, SnackBarClosedReason>? _snackBarController;
  
  VoidCallback? _onUpdateUi;

  _UndoOperation({
    required this.id,
    required this.item,
    required this.duration,
    required this.getItemInfo,
    required this.onRestore,
    required this.onComplete,
  }) {
    _remainingSeconds = duration.inSeconds;
  }

  void showSnackbar(BuildContext context) {
    if (_isCompleted || _isDismissed) return;

    final strings = Strings.of(context);
    final itemInfo = getItemInfo(item);

    _snackBarController = ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: _buildUndoContent(context, strings, itemInfo),
        duration: duration + const Duration(milliseconds: 100),
        behavior: SnackBarBehavior.floating,
        showCloseIcon: true,
        closeIconColor: context.colors.textOnPrimary, // ✅ вместо Colors.white70
        dismissDirection: DismissDirection.horizontal,
        action: SnackBarAction(
          label: strings.cancel.toUpperCase(),
          textColor: context.colors.success, // ✅ вместо Colors.greenAccent
          onPressed: () {
            undo();
          },
        ),
        onVisible: () {
          _startCountdown();
        },
      ),
    );

    _snackBarController!.closed.then((reason) {
      if (reason == SnackBarClosedReason.dismiss || 
          reason == SnackBarClosedReason.timeout) {
        _complete();
      }
    });
  }

  Widget _buildUndoContent(BuildContext context, AppLocalizations strings, String itemInfo) {
    return StatefulBuilder(
      builder: (context, setSnackbarState) {
        _onUpdateUi = () {
          if (context.mounted && !_isCompleted && !_isDismissed) {
            setSnackbarState(() {
              // Просто перерисовываем
            });
          }
        };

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
                    color: context.colors.borderLight, // ✅ вместо Colors.grey[400]
                  ),
                  CircularProgressIndicator(
                    value: _remainingSeconds / duration.inSeconds,
                    strokeWidth: 3.0,
                    color: context.colors.success, // ✅ вместо Colors.green
                    backgroundColor: Colors.transparent,
                  ),
                  Text(
                    '$_remainingSeconds',
                    style: TextStyle(
                      fontSize: 14.0,
                      fontWeight: FontWeight.bold,
                      color: context.colors.textOnPrimary, // ✅ вместо Colors.white
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                '${strings.delete}: $itemInfo',
                style: TextStyle(
                  fontSize: 14.0,
                  fontWeight: FontWeight.bold,
                  color: context.colors.textOnPrimary, // ✅ добавлено
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        );
      },
    );
  }

  void _startCountdown() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_isCompleted || _isDismissed) {
        timer.cancel();
        return;
      }

      _remainingSeconds--;
      
      _onUpdateUi?.call();

      if (_remainingSeconds <= 0) {
        timer.cancel();
        _complete();
      }
    });
  }

  void undo() {
    if (_isCompleted || _isDismissed) return;

    _timer?.cancel();
    _snackBarController?.close();
    
    onRestore().then((_) {
      // Опционально: показать уведомление о восстановлении
    });
    
    _complete();
  }

  void dismiss() {
    if (_isCompleted || _isDismissed) return;
    
    _isDismissed = true;
    _timer?.cancel();
    _snackBarController?.close();
    _complete();
  }

  void cancel() {
    _timer?.cancel();
    _snackBarController?.close();
    _complete();
  }

  void _complete() {
    if (_isCompleted) return;
    
    _isCompleted = true;
    onComplete();
  }
}