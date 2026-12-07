import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/providers/security_analysis_providers.dart';
import 'package:safebox/domain/repositories/passwords_repository.dart';
import 'package:safebox/domain/security/security_report.dart';

final securityAnalysisControllerProvider =
    AsyncNotifierProvider.autoDispose<
      SecurityAnalysisController,
      SecurityReport
    >(SecurityAnalysisController.new);

final class SecurityAnalysisController extends AsyncNotifier<SecurityReport> {
  @override
  Future<SecurityReport> build() async => _run();

  Future<void> refresh() async {
    // Публичный API: guard сам переводит state в loading → data/error
    state = await AsyncValue.guard(_run);
  }

  Future<SecurityReport> _run() async {
    final repo = ref.read(passwordsRepositoryProvider);
    final service = ref.read(securityAnalysisServiceProvider);
    final items = await repo.getAll();
    return service.analyze(items);
  }
}
