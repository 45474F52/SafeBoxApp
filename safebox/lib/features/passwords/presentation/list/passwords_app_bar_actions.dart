import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/features/passwords/application/passwords_list_controller.dart';
import 'package:safebox/features/passwords/application/passwords_list_state.dart';

/// Локальные кнопки вкладки «Пароли» для заголовочного ряда оболочки:
/// анализ безопасности и вход в режим выделения. Скрыты при пустом списке.
class PasswordsAppBarActions extends ConsumerWidget {
  const PasswordsAppBarActions({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasItems = ref.watch(
      passwordsListControllerProvider.select(
        (s) =>
            s.value is PasswordsListLoaded &&
            (s.value as PasswordsListLoaded).items.isNotEmpty,
      ),
    );
    if (!hasItems) return const SizedBox.shrink();

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: const Icon(Icons.shield_outlined),
          tooltip: context.l10n.securityAnalysisTitle,
          onPressed: () => context.push('/vault/security'),
        ),
        IconButton(
          icon: const Icon(Icons.checklist_outlined),
          tooltip: context.l10n.selection,
          onPressed: () => ref
              .read(passwordsListControllerProvider.notifier)
              .toggleSelectionMode(),
        ),
      ],
    );
  }
}
