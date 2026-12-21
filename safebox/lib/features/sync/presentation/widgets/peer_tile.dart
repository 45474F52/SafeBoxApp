import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/app/theme/device_icon.dart';
import 'package:safebox/domain/entities/peer.dart';
import 'package:safebox/shared/layout/breakpoints.dart';

const double _kNarrowIconSize = 20;
const double _kWideIconSize = 24;
const double _kBadgeScale = 0.55;
const double _kBadgeOffset = -2;

class PeerTile extends StatelessWidget {
  const PeerTile({
    super.key,
    required this.peer,
    required this.busy,
    required this.onPair,
    required this.onSync,
    required this.onSendOnly,
    required this.onForget,
  });

  final Peer peer;
  final bool busy;
  final VoidCallback onPair;
  final VoidCallback onSync;
  final VoidCallback onSendOnly;
  final VoidCallback onForget;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (Breakpoints.isMobile(constraints.maxWidth)) {
          return _NarrowPeerCard(
            peer: peer,
            busy: busy,
            onPair: onPair,
            onSync: onSync,
            onSendOnly: onSendOnly,
            onForget: onForget,
          );
        }
        return _WidePeerTile(
          peer: peer,
          busy: busy,
          onPair: onPair,
          onSync: onSync,
          onSendOnly: onSendOnly,
          onForget: onForget,
        );
      },
    );
  }
}

String _shortFingerprint(Peer peer) => peer.fingerprint.length <= 12
    ? peer.fingerprint
    : peer.fingerprint.substring(0, 12);

/// Иконка устройства пира; для сопряжённых — badge доверия поверх.
class _PeerIcon extends StatelessWidget {
  const _PeerIcon({required this.peer, required this.size});

  final Peer peer;
  final double size;

  @override
  Widget build(BuildContext context) {
    final icon = Icon(peer.deviceIcon.peerIcon, size: size);
    if (!peer.isPaired) return icon;

    final scheme = Theme.of(context).colorScheme;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        icon,
        Positioned(
          right: _kBadgeOffset,
          bottom: _kBadgeOffset,
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: scheme.surface,
            ),
            child: Icon(
              Icons.verified_user,
              size: size * _kBadgeScale,
              color: scheme.primary,
            ),
          ),
        ),
      ],
    );
  }
}

/// Узкий экран: карточка-колонка, кнопка на отдельной строке,
/// меню — только для сопряжённых.
class _NarrowPeerCard extends StatelessWidget {
  const _NarrowPeerCard({
    required this.peer,
    required this.busy,
    required this.onPair,
    required this.onSync,
    required this.onSendOnly,
    required this.onForget,
  });

  final Peer peer;
  final bool busy;
  final VoidCallback onPair;
  final VoidCallback onSync;
  final VoidCallback onSendOnly;
  final VoidCallback onForget;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final status = peer.isPaired ? l10n.syncPaired : l10n.syncNotPaired;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _PeerIcon(peer: peer, size: _kNarrowIconSize),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    peer.alias,
                    style: theme.textTheme.titleMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (peer.isPaired)
                  PopupMenuButton<VoidCallback>(
                    enabled: !busy,
                    onSelected: (action) => action(),
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: onSendOnly,
                        child: Text(l10n.syncSendOnly),
                      ),
                      PopupMenuItem(
                        value: onForget,
                        child: Text(l10n.syncForget),
                      ),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${peer.ip}:${peer.port}',
              style: theme.textTheme.bodySmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              '${_shortFingerprint(peer)} · $status',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: peer.isPaired
                  ? FilledButton(
                      onPressed: busy ? null : onSync,
                      child: Text(l10n.syncSync),
                    )
                  : FilledButton.tonal(
                      onPressed: busy ? null : onPair,
                      child: Text(l10n.syncPair),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Широкий экран: классический ListTile. Меню — только для сопряжённых.
class _WidePeerTile extends StatelessWidget {
  const _WidePeerTile({
    required this.peer,
    required this.busy,
    required this.onPair,
    required this.onSync,
    required this.onSendOnly,
    required this.onForget,
  });

  final Peer peer;
  final bool busy;
  final VoidCallback onPair;
  final VoidCallback onSync;
  final VoidCallback onSendOnly;
  final VoidCallback onForget;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final status = peer.isPaired ? l10n.syncPaired : l10n.syncNotPaired;

    return ListTile(
      leading: _PeerIcon(peer: peer, size: _kWideIconSize),
      title: Text(peer.alias, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        '${peer.ip}:${peer.port}\n'
        '${_shortFingerprint(peer)} · $status',
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      isThreeLine: true,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (peer.isPaired)
            FilledButton(
              onPressed: busy ? null : onSync,
              child: Text(l10n.syncSync),
            )
          else
            FilledButton.tonal(
              onPressed: busy ? null : onPair,
              child: Text(l10n.syncPair),
            ),
          if (peer.isPaired)
            PopupMenuButton<VoidCallback>(
              enabled: !busy,
              onSelected: (action) => action(),
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: onSendOnly,
                  child: Text(l10n.syncSendOnly),
                ),
                PopupMenuItem(value: onForget, child: Text(l10n.syncForget)),
              ],
            ),
        ],
      ),
    );
  }
}
