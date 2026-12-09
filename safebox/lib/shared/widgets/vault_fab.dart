import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/shared/undo/undo_controller.dart';

/// Геометрия FAB. TODO: Вынести в theme-токены при рефакторинге app/theme.
abstract final class VaultFabTokens {
  /// Отступ снизу списка: 56 (FAB) + 16 (margin) + 16 (воздух).
  static const double listBottomPadding = 88;

  /// Подъём FAB, когда видна плашка undo (иначе перекрывает её кнопки).
  static const double undoBannerOffset = 112;

  static const Duration animation = Duration(milliseconds: 220);
}

/// FAB добавления записи.
class VaultFab extends ConsumerWidget {
  const VaultFab({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon = Icons.add,
    this.heroTag,
  });

  final String label;
  final VoidCallback onPressed;
  final IconData icon;
  final Object? heroTag;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bannerVisible = ref.watch(
      undoControllerProvider.select((s) => s.current != null),
    );

    return AnimatedPadding(
      duration: VaultFabTokens.animation,
      curve: Curves.easeOutCubic,
      padding: EdgeInsets.only(
        bottom: bannerVisible ? VaultFabTokens.undoBannerOffset : 0,
      ),
      child: FloatingActionButton.extended(
        heroTag: heroTag,
        onPressed: onPressed,
        icon: Icon(icon),
        label: Text(label),
      ),
    );
  }
}
