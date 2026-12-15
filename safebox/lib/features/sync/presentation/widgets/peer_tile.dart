import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/domain/entities/peer.dart';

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
    return ListTile(
      leading: Icon(peer.isPaired ? Icons.verified_user : Icons.devices_other),
      title: Text(peer.alias),
      subtitle: Text(
        '${peer.ip}:${peer.port}\n'
        '${peer.fingerprint.substring(0, 12)} · '
        '${peer.isPaired ? context.l10n.syncPaired : context.l10n.syncNotPaired}',
      ),
      isThreeLine: true,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (peer.isPaired)
            FilledButton(
              onPressed: busy ? null : onSync,
              child: Text(context.l10n.syncSync),
            )
          else
            FilledButton.tonal(
              onPressed: busy ? null : onPair,
              child: Text(context.l10n.syncPair),
            ),
          PopupMenuButton<VoidCallback>(
            enabled: !busy,
            onSelected: (action) => action(),
            itemBuilder: (context) => [
              if (peer.isPaired)
                PopupMenuItem(
                  value: onSendOnly,
                  child: Text(context.l10n.syncSendOnly),
                ),
              if (peer.isPaired)
                PopupMenuItem(
                  value: onForget,
                  child: Text(context.l10n.syncForget),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
