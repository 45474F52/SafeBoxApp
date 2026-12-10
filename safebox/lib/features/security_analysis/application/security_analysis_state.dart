import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:safebox/domain/security/security_report.dart';

part 'security_analysis_state.freezed.dart';

// Расширение состояния для поддержки HIBP
@freezed
sealed class SecurityAnalysisState with _$SecurityAnalysisState {
  const factory SecurityAnalysisState({
    required SecurityReport report,
    @Default(false) bool isCheckingHibp,
    @Default(0) int hibpChecked,
    @Default(0) int hibpTotal,
    @Default(0) int hibpFound,
    @Default(false) bool hibpNetworkError,
  }) = _SecurityAnalysisState;
}
