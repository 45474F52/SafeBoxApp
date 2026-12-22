import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/providers/contracts.dart';
import 'package:safebox/features/settings/application/settings_controller.dart';

final cloudBackupControllerProvider =
    AsyncNotifierProvider<CloudBackupController, void>(
      CloudBackupController.new,
    );

final class CloudBackupController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> pickFolder() async {
    final result = await FilePickerPlatform.instance.getDirectoryPath(
      dialogTitle: 'Select backup folder',
    );
    if (result == null) return;

    final settingsRepo = ref.read(settingsRepositoryProvider);
    final settings = await settingsRepo.get();
    await settingsRepo.save(settings.copyWith(cloudBackupFolderPath: result));

    ref.invalidate(settingsControllerProvider);
  }

  Future<void> runBackup(String password) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final service = ref.read(cloudBackupServiceProvider);
      await service.runBackup(password: password);
      ref.invalidate(settingsControllerProvider);
    });
  }

  Future<void> restore(String filePath, String password) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final service = ref.read(cloudBackupServiceProvider);
      await service.restoreFromBackup(filePath: filePath, password: password);
    });
  }
}
