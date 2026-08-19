import 'dart:async';
import 'dart:collection';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:safebox/data/sync/pairing/device_info_service.dart';
import 'package:safebox/domain/sync/entities/device.dart';
import 'package:safebox/domain/sync/entities/device_type.dart';
import 'package:safebox/core/utils/network_helper.dart';

class Discoverer {
  static const port = 5150;
  static const discoverMsg = 'DISCOVER_SAFEBOX';
  static const greetingMsg = 'HELLO_SAFEBOX';
  static const splitter = ' ';

  final Set<Device> _foundDevices = HashSet<Device>();

  Timer? _timer;
  RawDatagramSocket? _socket;
  StreamController<Device>? _controller;


  void addDeviceManually(Device device) {
    if (_controller != null && !_controller!.isClosed) {
      if (device.id == DeviceInfoService.localId) return;
      if (_foundDevices.add(device)) {
        _controller?.add(device);
      }
    }
  }

  Stream<Device> streamDevices({
    Duration timeout = const Duration(seconds: 10),
  }) async* {
    _foundDevices.clear();

    await _controller?.close();
    _controller = StreamController<Device>();

    final myIP = await NetworkHelper.getLocalIP();
    if (myIP == null) {
      throw 'Не удалось обнаружить локальный IP (${NetworkHelper.lastError})';
    }

    final broadcastAddress = _getBroadcastAddress(myIP);

    _socket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, port);
    _socket!.broadcastEnabled = true;

    _socket!.listen((RawSocketEvent event) {
      if (event != RawSocketEvent.read) return;

      final datagram = _socket!.receive();
      if (datagram == null || datagram.data.isEmpty) return;

      final msg = String.fromCharCodes(datagram.data).trim();

      final device = parseMsg(msg, sourceAddress: datagram.address.address);
      if (device == null) return;

      if (device.id == DeviceInfoService.localId || device.lastIp == myIP) return;
      
      if (_foundDevices.add(device)) {
        _controller?.add(device);
      }
    });

    final data = Uint8List.fromList(discoverMsg.codeUnits);

    for (final broadcast in broadcastAddress) {
      _socket!.send(data, InternetAddress(broadcast), port);
    }

    try {
      yield* _controller!.stream.timeout(
        timeout,
        onTimeout: (sink) => cancelDiscover(),
      );
    } finally {
      cancelDiscover();
    }
  }

  void cancelDiscover() {
    _socket?.close();
    _socket = null;

    _timer?.cancel();
    _timer = null;

    if (!(_controller?.isClosed ?? true)) {
      _controller?.close();
    }
    _controller = null;
  }

  List<String> _getBroadcastAddress(String ip) {
    final parts = ip.split('.');
    if (parts.length != 4) {
      return ['255.255.255.255'];
    }

    final a = int.tryParse(parts[0]) ?? 0;
    final b = int.tryParse(parts[1]) ?? 0;
    final c = int.tryParse(parts[2]) ?? 0;

    final List<String> broadcasts = [];

    if ((a == 192 && b == 168) ||
        (a == 10 && b == 0) ||
        (a == 172 && b >= 16 && b <= 31)) {
      broadcasts.add('$a.$b.$c.255');
    }

    broadcasts.add('255.255.255.255');

    return broadcasts;
  }
  
  static Device? parseMsg(String msg, {String? sourceAddress}) {
    final parts = msg.split(' ');
    if (parts.length < 5 || parts.first != greetingMsg) {
      return null;
    }

    final id = parts[1];
    final name = parts[2];
    final ip = sourceAddress ?? parts[3];
    final type = DeviceType.values.firstWhere(
      (e) => e.name == parts[4],
      orElse: () => DeviceType.other,
    );

    if (id.isEmpty || ip.isEmpty) return null;

    return Device(
      id: id,
      name: name,
      lastIp: ip,
      type: type,
    );
  }

  static String generateMessage(String prefix, Device device) {
    return [prefix, device.id, device.name, device.lastIp, device.type.name].join(splitter);
  }
}
