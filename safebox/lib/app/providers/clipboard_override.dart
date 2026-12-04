import 'package:safebox/core/services/clipboard_service.dart';
import 'package:safebox/data/services/clipboard_service_impl.dart';
import 'package:safebox/domain/repositories/settings_repository.dart';

final clipboardOverride = clipboardServiceProvider.overrideWith(
  (ref) => ClipboardServiceImpl(settings: ref.read(settingsRepositoryProvider)),
);
