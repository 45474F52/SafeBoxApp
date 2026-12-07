import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/data/security/asset_security_patterns_loader.dart';
import 'package:safebox/domain/security/security_analysis_service.dart';
import 'package:safebox/domain/security/security_patterns_loader.dart';
import 'package:safebox/domain/security/security_report.dart';
import 'package:safebox/features/security_analysis/application/security_analysis_controller.dart';

final securityPatternsLoaderProvider = Provider<SecurityPatternsLoader>((ref) {
  return AssetSecurityPatternsLoader();
});

final securityAnalysisServiceProvider = Provider<SecurityAnalysisService>((
  ref,
) {
  return SecurityAnalysisService(
    patternsLoader: ref.watch(securityPatternsLoaderProvider),
  );
});

final securityAnalysisControllerProvider =
    AsyncNotifierProvider<SecurityAnalysisController, SecurityReport>(
      SecurityAnalysisController.new,
    );
