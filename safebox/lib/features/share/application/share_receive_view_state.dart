import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:safebox/domain/entities/received_share.dart';

part 'share_receive_view_state.freezed.dart';

@Freezed(toStringOverride: false)
abstract class ShareReceiveViewState with _$ShareReceiveViewState {
  const ShareReceiveViewState._();

  const factory ShareReceiveViewState({
    @Default(false) bool isBusy,
    @Default(false) bool isSaved,
    String? qrData,
    ReceivedShare? received,
    String? errorMessageKey,
  }) = _ShareReceiveViewState;

  bool get canDecrypt =>
      !isBusy && received == null && (qrData?.isNotEmpty ?? false);

  @override
  String toString() =>
      'ShareReceiveViewState(isBusy: $isBusy, isSaved: $isSaved, '
      'hasQr: ${qrData != null}, hasPreview: ${received != null})';
}
