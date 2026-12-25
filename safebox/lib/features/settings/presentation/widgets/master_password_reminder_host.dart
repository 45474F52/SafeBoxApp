import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/providers/providers.dart';
import 'package:safebox/domain/session/session_state.dart';
import 'package:safebox/features/settings/application/master_password_reminder_controller.dart';

/// Триггер проверки напоминания о мастер-пароле при разблокировке.
/// Диалог больше не показывается: уведомление шлёт NotificationService.
/// Имя/место в AppShell сохранены намеренно.
class MasterPasswordReminderHost extends ConsumerStatefulWidget {
  const MasterPasswordReminderHost({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<MasterPasswordReminderHost> createState() =>
      _MasterPasswordReminderHostState();
}

class _MasterPasswordReminderHostState
    extends ConsumerState<MasterPasswordReminderHost> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _evaluate();
    });
  }

  void _evaluate() {
    if (ref.read(sessionControllerProvider) is! SessionUnlocked) return;
    ref.read(masterPasswordReminderControllerProvider.notifier).evaluate();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<SessionState>(sessionControllerProvider, (_, next) {
      if (next is SessionUnlocked) _evaluate();
    });
    return widget.child;
  }
}
