import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/core/utils/platform_extensions.dart';
import 'package:safebox/features/settings/application/settings_controller.dart';

/// Privacy-заглушка поверх контента.
/// Активна только когда защита скриншотов ВЫКЛЮЧЕНА (на mobile): при
/// включённой защите система сама скрывает контент, cover не нужен.
/// desktop: защита скриншотов — no-op, cover работает по потере фокуса.
class PrivacyShield extends ConsumerStatefulWidget {
  const PrivacyShield({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<PrivacyShield> createState() => _PrivacyShieldState();
}

class _PrivacyShieldState extends ConsumerState<PrivacyShield>
    with WidgetsBindingObserver {
  bool _covered = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _setCovered(bool value) {
    if (!mounted || _covered == value) return;
    setState(() => _covered = value);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.inactive:
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
      case AppLifecycleState.detached:
        _setCovered(true);
      case AppLifecycleState.resumed:
        _setCovered(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final privacyOn = ref.watch(
      settingsControllerProvider.select(
        (s) => s.value?.privacyCoverEnabled ?? true,
      ),
    );
    final screenshotOn = ref.watch(
      settingsControllerProvider.select(
        (s) => s.value?.screenshotProtectionEnabled ?? true,
      ),
    );
    final blockedByScreenshot = PlatformExtensions.isMobile && screenshotOn;
    final show = privacyOn && !blockedByScreenshot && _covered;
    return Stack(
      children: [
        Visibility(
          visible: !show,
          maintainState: true,
          maintainAnimation: true,
          child: widget.child,
        ),
        if (show) const Positioned.fill(child: _PrivacyCoverView()),
      ],
    );
  }
}

class _PrivacyCoverView extends StatelessWidget {
  const _PrivacyCoverView();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return ColoredBox(
      color: scheme.surface,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.lock_outline, size: 64, color: scheme.primary),
            const SizedBox(height: 16),
            Text(context.l10n.appName, style: theme.textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(
              context.l10n.privacyCoverHidden,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
