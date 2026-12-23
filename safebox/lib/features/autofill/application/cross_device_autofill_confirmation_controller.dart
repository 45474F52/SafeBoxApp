import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/providers/providers.dart';
import 'package:safebox/domain/autofill/cross_device_autofill_contracts.dart';
import 'package:safebox/domain/session/session_state.dart';
import 'package:uuid/uuid.dart';

/// Состояние диалога подтверждения (presentation-state, не entity).
final class CrossDeviceAutofillConfirmationRequest {
  const CrossDeviceAutofillConfirmationRequest({
    required this.id,
    required this.peerAlias,
    required this.host,
    required this.expiresAt,
  });

  final String id;
  final String peerAlias;
  final String host;
  final DateTime expiresAt;
}

final crossDeviceAutofillConfirmationProvider =
    NotifierProvider<
      CrossDeviceAutofillConfirmationController,
      CrossDeviceAutofillConfirmationRequest?
    >(CrossDeviceAutofillConfirmationController.new);

/// Один активный запрос. Всё остальное — fail closed.
final class CrossDeviceAutofillConfirmationController
    extends Notifier<CrossDeviceAutofillConfirmationRequest?> {
  Completer<bool>? _pending;
  String? _pendingId;
  Timer? _timer;

  @override
  CrossDeviceAutofillConfirmationRequest? build() {
    ref.onDispose(_dispose);
    ref.listen(sessionControllerProvider, (_, next) {
      if (next is! SessionUnlocked) _resolve(false);
    });
    return null;
  }

  Future<bool> request({
    required String peerAlias,
    required String host,
    required Duration timeout,
  }) {
    if (state != null) return Future<bool>.value(false);
    if (ref.read(sessionControllerProvider) is! SessionUnlocked) {
      return Future<bool>.value(false);
    }
    final id = const Uuid().v4();
    final completer = Completer<bool>();
    _pending = completer;
    _pendingId = id;
    state = CrossDeviceAutofillConfirmationRequest(
      id: id,
      peerAlias: peerAlias,
      host: host,
      expiresAt: DateTime.now().add(timeout),
    );
    _timer = Timer(timeout, () => _resolve(false));
    return completer.future;
  }

  void allow(String id) {
    if (id == _pendingId) _resolve(true);
  }

  void deny(String id) {
    if (id == _pendingId) _resolve(false);
  }

  void _resolve(bool approved) {
    final completer = _pending;
    _timer?.cancel();
    _timer = null;
    _pending = null;
    _pendingId = null;
    if (state != null) state = null;
    if (completer != null && !completer.isCompleted) {
      completer.complete(approved);
    }
  }

  void _dispose() {
    _timer?.cancel();
    _timer = null;
    final completer = _pending;
    _pending = null;
    _pendingId = null;
    if (completer != null && !completer.isCompleted) {
      completer.complete(false);
    }
  }
}

/// Адаптер domain-контракта: только диалог.
/// Уведомление о входящем запросе шлёт SyncServer — иначе было бы два сигнала.
final class CrossDeviceAutofillConfirmationAdapter
    implements CrossDeviceAutofillConfirmationService {
  CrossDeviceAutofillConfirmationAdapter({required Ref ref}) : _ref = ref;

  final Ref _ref;

  @override
  Future<bool> requestConfirmation({
    required String peerAlias,
    required String host,
    required Duration timeout,
  }) async {
    if (_ref.read(sessionControllerProvider) is! SessionUnlocked) return false;
    return _ref
        .read(crossDeviceAutofillConfirmationProvider.notifier)
        .request(peerAlias: peerAlias, host: host, timeout: timeout);
  }
}
