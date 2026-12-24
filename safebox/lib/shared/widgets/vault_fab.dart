import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/theme/app_durations.dart';
import 'package:safebox/shared/undo/undo_controller.dart';

abstract final class VaultFabTokens {
  static const double listBottomPadding = 88;
  static const double undoBannerOffset = 112;
}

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
      duration: AppDurations.normal,
      curve: AppDurations.curve,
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
