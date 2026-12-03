import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/core/crypto/master_key_service.dart';
import 'session_state.dart';
import 'session_controller.dart';

final sessionMasterKeyProvider = Provider<MasterKeyService>(
  (ref) => throw UnimplementedError(
    'MasterKeyService: нужен override в app/providers',
  ),
);

final sessionControllerProvider =
    NotifierProvider<SessionController, SessionState>(SessionController.new);
