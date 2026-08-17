import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:safebox/data/sync/transport/discoverer.dart';
import 'package:safebox/data/sync/pairing/device_info_service.dart';

abstract final class BackgroundWorker {
  static Timer? _announceTimer;
  static RawDatagramSocket? _responderSocket;
  static bool _announcing = false;

  /// Starts a periodic sending message with local IP in LAN
  static void startAnnouncing() {
    if (_announceTimer != null) return;

    _announceTimer = Timer.periodic(
      const Duration(seconds: 3),
      (_) => _announceOnce(),
    );

    _announceOnce();
  }

  /// Starts a datagram listener and reply
  static Future<void> startResponder() async {
    if (_responderSocket != null) return;

    try {
      final socket = await RawDatagramSocket.bind(
        InternetAddress.anyIPv4,
        Discoverer.port
      );

      socket.broadcastEnabled = true;
      _responderSocket = socket;

      socket.listen((event) {
        if (event != RawSocketEvent.read) return;

        final datagram = socket.receive();
        if (datagram == null || datagram.data.isEmpty) return;

        final msg = String.fromCharCodes(datagram.data).trim();
        if (msg == Discoverer.discoverMsg) {
          _replyWithGreeting(socket, datagram);
        }
      });
    } catch(_) {
      _responderSocket = null;
    }
  }

  static Future<void> stop() async {
    _announceTimer?.cancel();
    _announceTimer = null;

    _responderSocket?.close();
    _responderSocket = null;
  }

  static Future<void> _announceOnce() async {
    if (_announcing) return;
    _announcing = true;

    RawDatagramSocket? socket;

    try {
      socket = await RawDatagramSocket.bind(
        InternetAddress.anyIPv4,
        0,
      );

      socket.broadcastEnabled = true;

      final myDevice = await DeviceInfoService.getCurrentDeviceRecord();
      if (myDevice.lastIp.isEmpty) return;

      final msg = Discoverer.generateMessage(
        Discoverer.greetingMsg,
        myDevice
      );

      final data = Uint8List.fromList(msg.codeUnits);

      socket.send(
        data,
        InternetAddress('255.255.255.255'),
        Discoverer.port,
      );
    } catch (_) {

    } finally {
      socket?.close();
      _announcing = false;
    }
  }

  static void _replyWithGreeting(
    RawDatagramSocket socket,
    Datagram datagram,
  ) async {
    try {
      final myDevice = await DeviceInfoService.getCurrentDeviceRecord();
      if (myDevice.lastIp.isEmpty) return;
  
      final response = Discoverer.generateMessage(
        Discoverer.greetingMsg,
        myDevice
      );
  
      final data = Uint8List.fromList(response.codeUnits);
  
      socket.send(
        data,
        datagram.address,
        datagram.port
      );
    } catch (_) {
      
    }
  }
}
