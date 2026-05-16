import 'dart:async';
import 'dart:io';

import 'package:safebox/models/sync/device.dart';
import 'package:safebox/services/log/app_logger.dart';
import 'package:safebox/services/sync/synchronizer.dart';

final class DeviceStatusManager {
  final _controller = StreamController<List<Device>>.broadcast();
  var _devices = <Device>[];
  Timer? _timer;

  Stream<List<Device>> get sortedDevicesStream => _controller.stream;

  void startMonitoring(List<Device> devices, {int duration = 60}) {
    stopMonitoring();
    _devices = devices;
    _timer = Timer.periodic(Duration(seconds: duration), (_) => _refreshStatuses());
    _refreshStatuses();
  }

  void updateDevices(List<Device> newDevices) {
    _devices = newDevices;
    _refreshStatuses();
  }

  void stopMonitoring() => _timer?.cancel();

  Future<void> _refreshStatuses() async {
    for (final device in _devices) {
      device.isOnline = null;
    }
    _controller.add(List.from(_devices));

    await Future.wait(_devices.map((device) async {
      device.isOnline = await _pingIp(device.lastIp);
    }));

    _devices.sort((first, second) {
      if (first.isOnline == second.isOnline) return 0;
      return first.isOnline == null ? -1 : (first.isOnline! ? -1 : 1);
    });

    _controller.add(List.from(_devices));
  }

  Future<bool> _pingIp(String ip) async {
    try {
      final socket = await Socket.connect(
        ip,
        Synchronizer.port,
        timeout: const Duration(seconds: 2),
      );
      socket.destroy();
      return true;
    } catch (e) {
      AppLogger.error('Ping IP [$ip] error: $e');
      return false;
    }
  }
}