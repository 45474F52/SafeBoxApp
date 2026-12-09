import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/core/error/share_exception.dart';
import 'package:safebox/core/error/vault_exception.dart';
import 'package:safebox/domain/repositories/share_repository.dart';
import 'package:safebox/features/share/application/share_receive_view_state.dart';

final shareReceiveControllerProvider =
    NotifierProvider.autoDispose<ShareReceiveController, ShareReceiveViewState>(
      ShareReceiveController.new,
    );

class ShareReceiveController extends Notifier<ShareReceiveViewState> {
  @override
  ShareReceiveViewState build() => const ShareReceiveViewState();

  /// Новый скан сбрасывает превью и ошибки.
  void setQrData(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return;
    state = ShareReceiveViewState(qrData: trimmed);
  }

  Future<void> decrypt(String decryptionKey) async {
    final qr = state.qrData;
    if (!state.canDecrypt || qr == null || decryptionKey.trim().isEmpty) return;
    state = state.copyWith(isBusy: true, errorMessageKey: null);
    try {
      final received = await ref
          .read(shareRepositoryProvider)
          .receiveShare(qrData: qr, decryptionKey: decryptionKey.trim());
      state = state.copyWith(isBusy: false, received: received);
    } on ShareExpiredException {
      _fail('shareExpired');
    } on VaultException {
      _fail('shareWrongKey');
    } on ShareException {
      _fail('shareInvalidQr');
    } catch (_) {
      _fail('shareInvalidQr');
    }
  }

  Future<void> save() async {
    final received = state.received;
    if (received == null || state.isBusy) return;
    state = state.copyWith(isBusy: true, errorMessageKey: null);
    try {
      await ref.read(shareRepositoryProvider).saveReceivedShare(received);
      // Payload не держим дольше необходимого.
      state = state.copyWith(
        isBusy: false,
        isSaved: true,
        qrData: null,
        received: null,
      );
    } catch (_) {
      _fail('shareSaveFailed');
    }
  }

  void dismissError() => state = state.copyWith(errorMessageKey: null);

  void _fail(String key) =>
      state = state.copyWith(isBusy: false, errorMessageKey: key);
}
