import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/domain/entities/vault_entity_type.dart';
import 'package:safebox/features/search/application/command_palette_controller.dart';
import 'package:safebox/shared/utils/date_format.dart';
import 'package:safebox/shared/widgets/app_error_retry.dart';
import 'package:safebox/shared/widgets/app_skeleton_list.dart';

abstract final class _Tokens {
  static const maxContentWidth = 720.0;
  static const listPadding = EdgeInsets.symmetric(vertical: 8);
  static const hintPadding = EdgeInsets.all(32);
}

class CommandPaletteScreen extends ConsumerStatefulWidget {
  const CommandPaletteScreen({super.key});

  @override
  ConsumerState<CommandPaletteScreen> createState() =>
      _CommandPaletteScreenState();
}

class _CommandPaletteScreenState extends ConsumerState<CommandPaletteScreen> {
  final _query = TextEditingController();
  final _focus = FocusNode();
  int _highlight = 0;

  @override
  void dispose() {
    _query.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _open(CommandPaletteEntry entry) => context.pushReplacement(entry.route);

  void _move(int delta, int length) {
    if (length == 0) return;
    setState(() => _highlight = (_highlight + delta).clamp(0, length - 1));
  }

  void _openHighlighted() {
    final results =
        ref.read(commandPaletteControllerProvider).value?.results ?? const [];
    if (results.isEmpty) return;
    _open(results[_highlight.clamp(0, results.length - 1)]);
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(commandPaletteControllerProvider);
    final state = async.value;
    final results = state?.results ?? const <CommandPaletteEntry>[];
    if (_highlight >= results.length) _highlight = 0;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): () => context.pop(),
        const SingleActivator(LogicalKeyboardKey.arrowDown): () =>
            _move(1, results.length),
        const SingleActivator(LogicalKeyboardKey.arrowUp): () =>
            _move(-1, results.length),
        const SingleActivator(LogicalKeyboardKey.enter): _openHighlighted,
      },
      child: Scaffold(
        appBar: AppBar(
          title: TextField(
            controller: _query,
            focusNode: _focus,
            autofocus: true,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: context.l10n.commandPaletteHint,
              border: InputBorder.none,
            ),
            onChanged: ref
                .read(commandPaletteControllerProvider.notifier)
                .setQuery,
          ),
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: _Tokens.maxContentWidth,
            ),
            child: async.when(
              loading: () => const AppSkeletonList(
                itemCount: 6,
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              ),
              error: (_, _) => AppErrorRetry(
                message: context.l10n.commandPaletteLoadError,
                retryLabel: context.l10n.commonRetry,
                onRetry: () => ref.invalidate(commandPaletteControllerProvider),
              ),
              data: (data) => switch ((
                data.query.trim().isEmpty,
                results.isEmpty,
              )) {
                (true, _) => _Hint(
                  icon: Icons.search,
                  title: context.l10n.commandPaletteEmptyQueryTitle,
                  description: context.l10n.commandPaletteEmptyQueryDescription,
                ),
                (_, true) =>
                  data.isSearching
                      ? const AppSkeletonList(
                          itemCount: 4,
                          padding: EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                        )
                      : _Hint(
                          icon: Icons.search_off,
                          title: context.l10n.commandPaletteNoResultsTitle,
                          description:
                              context.l10n.commandPaletteNoResultsDescription,
                        ),
                _ => Stack(
                  children: [
                    ListView.builder(
                      padding: _Tokens.listPadding,
                      itemCount: results.length,
                      itemBuilder: (context, index) => _PaletteTile(
                        key: ValueKey(results[index].id),
                        entry: results[index],
                        selected: index == _highlight,
                        onTap: () => _open(results[index]),
                      ),
                    ),
                    if (data.isSearching)
                      const Positioned(
                        left: 0,
                        right: 0,
                        top: 0,
                        child: LinearProgressIndicator(minHeight: 2),
                      ),
                  ],
                ),
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _PaletteTile extends StatelessWidget {
  const _PaletteTile({
    super.key,
    required this.entry,
    required this.selected,
    required this.onTap,
  });
  final CommandPaletteEntry entry;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final subtitle = entry.subtitle.isNotEmpty
        ? entry.subtitle
        : mediumDate(context, entry.updatedAt);
    return ListTile(
      selected: selected,
      selectedTileColor: scheme.surfaceContainerHighest,
      leading: Icon(switch (entry.type) {
        VaultEntityType.password => Icons.key,
        VaultEntityType.card => Icons.credit_card,
        VaultEntityType.note => Icons.description_outlined,
        VaultEntityType.identity => Icons.person_outline,
        VaultEntityType.otp => Icons.security,
      }),
      title: Text(entry.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: Text(switch (entry.type) {
        VaultEntityType.password => context.l10n.vaultTypePassword,
        VaultEntityType.card => context.l10n.vaultTypeCard,
        VaultEntityType.note => context.l10n.vaultTypeNote,
        VaultEntityType.identity => context.l10n.vaultTypeIdentity,
        VaultEntityType.otp => context.l10n.vaultTypeOtp,
      }, style: Theme.of(context).textTheme.labelSmall),
      onTap: onTap,
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint({
    required this.icon,
    required this.title,
    required this.description,
  });
  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: _Tokens.hintPadding,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 48, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(height: 16),
          Text(title, style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(
            description,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
