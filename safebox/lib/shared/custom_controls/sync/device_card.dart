import 'package:flutter/material.dart';
import 'package:safebox/app/l10n/strings.dart';
import 'package:safebox/domain/sync/entities/device.dart';
import 'package:safebox/domain/sync/entities/device_type.dart';
import 'package:safebox/core/utils/platform_extensions.dart';

final class DeviceCard extends StatelessWidget {
  final Device device;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  const DeviceCard({
    super.key,
    required this.device,
    required this.onTap,
    required this.onDelete,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    Widget cardContent = Container(
      margin: const EdgeInsets.only(bottom: 12.0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.0),
        gradient: LinearGradient(
          colors: [
            Theme.of(context).cardColor,
            Theme.of(context).cardColor.withAlpha(204),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(12),
            blurRadius: 10.0,
            offset: const Offset(0.0, 4.0),
          ),
        ],
      ),
      child: ListTile(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.0),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20.0,
          vertical: 8.0,
        ),
        onTap: onTap,
        onLongPress: PlatformExtensions.isMobile ? onEdit : null,
        leading: Stack(
          children: [
            Container(
              padding: const EdgeInsets.all(8.0),
              decoration: BoxDecoration(
                color: Colors.blue.withAlpha(25),
                shape: BoxShape.circle,
              ),
              child: Icon(
                getIconOfType(device.type),
                color: Colors.blue,
              ),
            ),
            Positioned(
              right: 0.0,
              bottom: 0.0,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 500),
                width: 12.0,
                height: 12.0,
                decoration: BoxDecoration(
                  color: device.isOnline == null
                      ? Colors.orange.withAlpha(127)
                      : (device.isOnline! ? Colors.green : Colors.red),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Theme.of(context).cardColor,
                    width: 2.0,
                  ),
                ),
              ),
            ),
          ],
        ),
        title: Text(
          device.name,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16.0),
        ),
        subtitle: Text(
          strings.lastIp(device.lastIp),
          style: const TextStyle(fontSize: 12.0, color: Colors.grey),
        ),
        trailing: PlatformExtensions.isMobile
            ? const Icon(Icons.chevron_right, color: Colors.grey)
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.edit,
                      color: Color.fromARGB(255, 253, 179, 68),
                    ),
                    onPressed: onEdit,
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: onDelete,
                  ),
                ],
              ),
      ),
    );

    if (PlatformExtensions.isMobile) {
      return Dismissible(
        key: ValueKey(device.id),
        direction: DismissDirection.endToStart,
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20.0),
          margin: const EdgeInsets.only(bottom: 12.0),
          decoration: BoxDecoration(
            color: Colors.red,
            borderRadius: BorderRadius.circular(16.0),
          ),
          child: const Icon(Icons.delete, color: Colors.white),
        ),
        confirmDismiss: (direction) async {
          return await showDialog(
            context: context,
            builder: (context) {
              return AlertDialog(
                title: Text(strings.removeFromFavQuestion),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: Text(strings.no),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: Text(
                      strings.yes,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
                ],
              );
            },
          );
        },
        onDismissed: (_) => onDelete(),
        child: cardContent,
      );
    }

    return cardContent;
  }

  static IconData getIconOfType(DeviceType type) {
    return switch (type) {
      DeviceType.android => Icons.android,
      DeviceType.iphone => Icons.apple,
      DeviceType.windows => Icons.window,
      DeviceType.linux => Icons.terminal,
      DeviceType.macos => Icons.keyboard_command_key,
      DeviceType.other => Icons.devices,
    };
  }
}
