import 'package:flutter/material.dart';
import 'package:safebox/app/theme/app_colors.dart';
import 'package:safebox/presentation/theme/design_tokens.dart';
import 'package:safebox/shared/custom_controls/sync/device_card.dart';
import 'package:safebox/shared/custom_controls/empty_list_info.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/app/l10n/strings.dart';
import 'package:safebox/domain/entities/device.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/data/sync/pairing/device_persistence.dart';
import 'package:safebox/data/sync/engine/device_status_manager.dart';
import 'package:safebox/data/sync/transport/discoverer.dart';

final class FavoriteDevicesScreen extends StatefulWidget {
  final Discoverer discoverer;
  final void Function(Device device) onSelect;

  const FavoriteDevicesScreen({
    super.key,
    required this.discoverer,
    required this.onSelect,
  });

  @override
  State<StatefulWidget> createState() => _FavoriteDevicesScreenState();
}

final class _FavoriteDevicesScreenState extends State<FavoriteDevicesScreen> {
  final _statusManager = DeviceStatusManager();

  @override
  void initState() {
    super.initState();
    _initMonitoring();
  }

  @override
  void dispose() {
    _statusManager.stopMonitoring();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(strings.favoriteDevices),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: strings.updateStatuses,
            onPressed: _initMonitoring,
          ),
        ],
      ),
      body: StreamBuilder(
        stream: _statusManager.sortedDevicesStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Text(strings.errorMsg(snapshot.error.toString())),
            );
          }

          final devices = snapshot.data ?? [];
          if (devices.isEmpty) {
            return EmptyListInfo(
              title: strings.emptyList,
              description: strings.favDevTip,
              icon: Icons.heart_broken,
              color: Colors.pink[400],
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(AppSpacing.lg),
            itemCount: devices.length,
            itemBuilder: (context, index) {
              final device = devices[index];
              return DeviceCard(
                key: ValueKey(device.id),
                device: device,
                onTap: () => _handleConnect(device, strings),
                onDelete: () => _removeFavorite(device),
                onEdit: () => _editDeviceName(device, strings),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _initMonitoring() async {
    final devices = await DevicePersistence.getFavorites();
    _statusManager.startMonitoring(devices);
  }

  void _removeFavorite(Device device) async {
    await DevicePersistence.removeFavorite(device);
    final updateList = await DevicePersistence.getFavorites();
    _statusManager.updateDevices(updateList);
  }

  Future<void> _handleConnect(Device device, AppLocalizations strings) async {
    bool isCanceled = false;

    _showLoadingDialog(
      strings.handleConnectingTitle(device.toSmartString()),
      onCancel: () {
        isCanceled = true;
        Navigator.pop(context);
      },
    );

    if (device.isOnline == true && mounted) {
      Navigator.pop(context);
      widget.onSelect(device);
      return;
    }

    _updateLoadingMessage(strings.discoverTargetDeviceTitle);

    String? newIp;

    final discoveryStream = widget.discoverer.streamDevices(
      timeout: const Duration(seconds: 10),
    );

    try {
      await for (final found in discoveryStream) {
        if (isCanceled) break;

        if (found.id == device.id) {
          newIp = found.lastIp;
          break;
        }
      }
    } catch (e) {
      AppLogger.error('Discovery error: $e');
    }

    if (isCanceled) {
      return;
    }

    if (mounted) {
      Navigator.pop(context);
    }

    if (newIp != null && newIp.isNotEmpty) {
      final newDevice = Device(
        id: device.id,
        name: device.name,
        lastIp: newIp,
        isOnline: true,
      );
      await DevicePersistence.saveFavorite(newDevice);
      final updateList = await DevicePersistence.getFavorites();
      _statusManager.updateDevices(updateList);
      widget.onSelect(newDevice);
    } else {
      if (mounted) {
        _showError(strings.deviceNotFoundMsg);
      }
    }
  }

  final _loadingMessage = ValueNotifier("");

  void _showLoadingDialog(String initialMessage, {VoidCallback? onCancel}) {
    _loadingMessage.value = initialMessage;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 20),
              ValueListenableBuilder<String>(
                valueListenable: _loadingMessage,
                builder: (context, message, _) {
                  return Text(message, textAlign: TextAlign.center);
                },
              ),
            ],
          ),
          actions: [
            if (onCancel != null) ...[
              TextButton(
                onPressed: onCancel,
                child: Text(Strings.of(context).cancel),
              ),
            ],
          ],
        );
      },
    );
  }

  void _updateLoadingMessage(String newMessage) {
    _loadingMessage.value = newMessage;
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: context.colors.error,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _editDeviceName(Device device, AppLocalizations strings) async {
    final controller = TextEditingController(text: device.name);

    final newName = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          strings.deviceEditorTitle(device.toSmartString()),
          overflow: TextOverflow.ellipsis,
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 16,
          decoration: InputDecoration(hintText: strings.deviceEditorNameHint),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(strings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: Text(strings.save),
          ),
        ],
      ),
    );

    if (newName != null && newName.isNotEmpty && newName != device.name) {
      final updatedDevice = Device(
        id: device.id,
        type: device.type,
        name: newName,
        lastIp: device.lastIp,
        isOnline: device.isOnline,
      );

      await DevicePersistence.saveFavorite(updatedDevice);

      final updateList = await DevicePersistence.getFavorites();
      _statusManager.updateDevices(updateList);
    }
  }
}
