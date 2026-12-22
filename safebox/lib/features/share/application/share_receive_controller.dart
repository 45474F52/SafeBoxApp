import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/providers/contracts.dart';
import 'package:safebox/core/error/share_exception.dart';
import 'package:safebox/core/error/vault_exception.dart';
import 'package:safebox/features/share/application/share_receive_view_state.dart';
import 'package:share_plus/share_plus.dart';

final shareReceiveControllerProvider =
    NotifierProvider.autoDispose<ShareReceiveController, ShareReceiveViewState>(
      ShareReceiveController.new,
    );

class ShareReceiveController extends Notifier<ShareReceiveViewState> {
  @override
  ShareReceiveViewState build() => const ShareReceiveViewState();

  /// Принимает QR и сразу расшифровывает: ключ внутри payload.
  Future<void> setQrData(String raw) async {
    final trimmed = raw.trim();
    if (trimmed.isEmpty || state.isBusy) return;
    await _decrypt(trimmed);
  }

  Future<void> save() async {
    final received = state.received;
    if (received == null || state.isBusy) return;
    state = state.copyWith(isBusy: true, errorMessageKey: null);
    try {
      await ref.read(shareRepositoryProvider).saveReceivedShare(received);
      // Payload не держим дольше необходимого.
      state = state.copyWith(isBusy: false, isSaved: true, received: null);
    } catch (_) {
      _fail('shareSaveFailed');
    }
  }

  /// Декодирование QR из файла-изображения.
  Future<void> decodeQrFromImage(String path) async {
    if (state.isBusy) return;
    state = state.copyWith(isBusy: true, errorMessageKey: null);
    final String? raw;
    try {
      final bytes = await XFile(path).readAsBytes();
      raw = await ref.read(qrImageDecoderPortProvider).decode(bytes);
    } catch (_) {
      _fail('shareQrDecodeFailed');
      return;
    }
    if (raw == null || raw.isEmpty) {
      _fail('shareQrDecodeFailed');
      return;
    }
    await _decrypt(raw.trim());
  }

  void dismissError() => state = state.copyWith(errorMessageKey: null);

  Future<void> _decrypt(String qr) async {
    state = ShareReceiveViewState(qrData: qr, isBusy: true);
    try {
      final received = await ref
          .read(shareRepositoryProvider)
          .receiveShare(qrData: qr);
      // Сырой QR больше не нужен: остаётся только превью.
      state = state.copyWith(isBusy: false, received: received, qrData: null);
    } on ShareExpiredException {
      _fail('shareExpired');
    } on ShareReusedException {
      _fail('shareQrUsed');
    } on VaultException {
      _fail('shareInvalidQr');
    } on ShareException {
      _fail('shareInvalidQr');
    } catch (_) {
      _fail('shareInvalidQr');
    }
  }

  void _fail(String key) =>
      state = state.copyWith(isBusy: false, errorMessageKey: key, qrData: null);
}
