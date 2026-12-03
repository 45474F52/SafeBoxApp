import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:safebox/core/utils/sensitive.dart';

part 'recovery_kit.freezed.dart';

@freezed
abstract class RecoveryKit with _$RecoveryKit {
  const factory RecoveryKit({
    required Sensitive<String> mnemonic,
    required List<Sensitive<String>> shares,
    required int threshold,
    required int total,
  }) = _RecoveryKit;
}
