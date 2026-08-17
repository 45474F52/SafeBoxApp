import 'dart:async';
import 'dart:io';

import 'package:safebox/domain/sync/entities/device.dart';

final class DeviceStatusManager {
  DeviceStatusManager({
    this.port = 1409,
    this.pingTimeout = const Duration(seconds: 2)
  });

  final int port;
  final Duration pingTimeout;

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

  void stopMonitoring() {
    _timer?.cancel();
    _timer = null;
  }

  Future<void> dispose() async {
    stopMonitoring();
    await _controller.close();
  }

  Future<void> _refreshStatuses() async {
    if (_controller.isClosed) return;

    for (final device in _devices) {
      device.isOnline = null;
    }

    _controller.add(List.from(_devices));

    await Future.wait(
      _devices.map((device) async {
        device.isOnline = await _pingIp(device.lastIp);
      }),
    );

    _devices.sort((first, second) {
      final firstRank = _onlineRank(first.isOnline);
      final secondRank = _onlineRank(second.isOnline);

      return firstRank.compareTo(secondRank);
    });

    if (!_controller.isClosed) {
      _controller.add(List.from(_devices));
    }
  }

  int _onlineRank(bool? isOnline) {
    if (isOnline == true) return 0;
    if (isOnline == null) return 1;
    return 2;
  }

  Future<bool> _pingIp(String ip) async {
    try {
      final socket = await Socket.connect(
        ip,
        port,
        timeout: pingTimeout,
      );

      socket.destroy();
      return true;
    } catch (_) {
      return false;
    }
  }
}