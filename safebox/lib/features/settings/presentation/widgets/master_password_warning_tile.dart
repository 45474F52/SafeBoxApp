import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/domain/security/master_password_strength.dart';
import 'package:safebox/features/settings/application/settings_controller.dart';
import 'package:safebox/features/settings/presentation/widgets/change_master_passwords_dialog.dart';

/// Только когда флаг = weak. null (старые пользователи) — тихо.
class MasterPasswordWarningTile extends ConsumerWidget {
  const MasterPasswordWarningTile({super.key, required this.strength});

  final MasterPasswordStrength? strength;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (strength != MasterPasswordStrength.weak) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);

    return InkWell(
      onTap: () => _change(context, ref),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        // Используем LayoutBuilder, чтобы реагировать на ширину именно этого виджета,
        // а не всего экрана.
        child: LayoutBuilder(
          builder: (context, constraints) {
            // 320px — примерная минимальная ширина, при которой текст
            // с кнопкой еще могут ужиться в одной строке без ломания слов.
            // Можно подобрать значение опытным путем.
            final isCramped = constraints.maxWidth < 320;

            final textColumn = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.settingsMasterPasswordWeak,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.settingsMasterPasswordWeakHint,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            );

            final actionButton = TextButton(
              onPressed: () => _change(context, ref),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(l10n.settingsMasterPasswordWeakAction),
            );

            // Общая левая часть с иконкой и текстом
            Widget content = Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Icon(Icons.warning_amber_rounded, color: scheme.error),
                ),
                const SizedBox(width: 16),
                Expanded(child: textColumn),
              ],
            );

            if (isCramped) {
              // Если тесно: иконка и текст сверху, кнопка снизу справа
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  content,
                  const SizedBox(height: 8),
                  Align(alignment: Alignment.centerRight, child: actionButton),
                ],
              );
            }

            // Если места достаточно: всё в одну строку
            return Row(
              // Выравниваем кнопку по центру относительно блока с текстом
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(child: content),
                const SizedBox(width: 12),
                // Убираем Padding(top: 2), так как центрирование сделает своё дело
                actionButton,
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _change(BuildContext context, WidgetRef ref) async {
    final changed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const ChangeMasterPasswordDialog(),
    );
    if (changed == true && context.mounted) {
      ref.invalidate(settingsControllerProvider);
    }
  }
}
