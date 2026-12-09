import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/domain/entities/pairing_request.dart';
import 'package:safebox/features/sync/application/sync_controller.dart';
import 'package:safebox/features/sync/application/sync_streams.dart';
import 'package:safebox/features/sync/presentation/widgets/pairing_sas_dialog.dart';

/// Глобальный хост SAS-диалога. Оборачивает корень разблокированного
/// приложения, чтобы сопряжение ловилось на любом экране.
class PairingDialogHost extends ConsumerStatefulWidget {
  const PairingDialogHost({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<PairingDialogHost> createState() => _PairingDialogHostState();
}

class _PairingDialogHostState extends ConsumerState<PairingDialogHost> {
  String? _dialogSession;

  @override
  Widget build(BuildContext context) {
    ref.listen(syncPendingPairingsProvider, (_, next) {
      final requests = next.value;
      if (requests != null && requests.isNotEmpty) {
        _showPairing(requests.first);
      }
    });
    return widget.child;
  }

  void _showPairing(PairingRequest request) {
    if (_dialogSession != null) return;
    _dialogSession = request.sessionId;
    showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => PairingSasDialog(request: request),
    ).then((approved) async {
      _dialogSession = null;
      if (!mounted) return;
      final controller = ref.read(syncControllerProvider.notifier);
      if (approved == true) {
        await controller.approve(request.sessionId);
      } else if (approved == false) {
        await controller.reject(request.sessionId);
      }
    });
  }
}
