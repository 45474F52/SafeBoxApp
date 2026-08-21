import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:safebox/core/utils/env.dart';
import 'package:safebox/core/utils/path_helper.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/services/desktop_api/bridge_secret.dart';

abstract final class BridgeLauncher {
  static Process? _bridgeProcess;

  static Future<void> startProcess() async {
    try {
      if (await _isBridgeRunning()) {
        // Старая инстанция от предыдущего запуска не знает новый
        // секрет — перезапускаем бридж.
        await _requestShutdown();
        await _waitForStop();
      }

      AppLogger.info('Start Bridge Process');

      final bridgePath = await _BridgeLocator.getPath();

      if (Platform.isLinux) {
        await Process.run('chmod', ['+x', bridgePath]);
      }

      // Секрет передаётся через ENV, а не CLI: аргументы видны в ps.
      final secret = BridgeSecret.generate();

      _bridgeProcess = await Process.start(
        bridgePath,
        [
          '--port', Env.bridgePort.toString(),
          '--appPort', Env.apiPort.toString(),
        ],
        runInShell: true,
        environment: {'SAFEBOX_BRIDGE_SECRET': secret},
        includeParentEnvironment: true,
      );

      _bridgeProcess!.stdout.listen((data) {
        AppLogger.info('[Bridge] ${String.fromCharCodes(data)}');
      });

      _bridgeProcess!.stderr.listen((data) {
        AppLogger.error('[Bridge ERR] ${String.fromCharCodes(data)}');
      });
    } catch (e) {
      AppLogger.error('Launch BRIDGE executable error: $e');
    }
  }

  static Future<bool> _isBridgeRunning() async {
    try {
      final client = HttpClient();

      final request = await client.get(
        InternetAddress.loopbackIPv4.host,
        Env.bridgePort,
        '/ping',
      );

      final response = await request.close();

      return response.statusCode == HttpStatus.ok;
    } catch (e) {
      AppLogger.error('Is Bridge Running error: $e');
      return false;
    }
  }

  static Future<void> _requestShutdown() async {
    try {
      final client = HttpClient();

      final request = await client.postUrl(
        Uri.parse('http://127.0.0.1:${Env.bridgePort}/shutdown'),
      );

      await request.close();
      client.close();
    } catch (_) {
      // best effort
    }
  }

  static Future<void> _waitForStop({
    Duration timeout = const Duration(seconds: 3),
  }) async {
    final deadline = DateTime.now().add(timeout);

    while (DateTime.now().isBefore(deadline)) {
      if (!await _isBridgeRunning()) return;
      await Future.delayed(const Duration(milliseconds: 200));
    }
  }

  static Future<void> stopProcess() async {
    await _requestShutdown();

    if (_bridgeProcess != null) {
      _bridgeProcess!.kill();
      await _bridgeProcess!.exitCode;
      _bridgeProcess = null;
    }

    BridgeSecret.clear();
  }
}

abstract final class _BridgeLocator {
  static Future<String> getPath() async {
    final name = Platform.isWindows ? 'safebox_bridge.exe' : 'safebox_bridge';

    if (kDebugMode) {
      final parentDir = Directory.current.parent;
      final devPath = PathHelper.combineAll([parentDir.absolute.path, 'safebox_bridge', 'build', name]);

      if (await File(devPath).exists()) return devPath;

      throw Exception(
        'Bridge not found in dev mode.\n'
        'Expected at: $devPath\n'
      );
    }

    final appDir = Directory(Platform.resolvedExecutable).absolute.path;
    final releasePath = PathHelper.combine(appDir, name);

    if (!await File(releasePath).exists()) {
      throw Exception('Bridge binary missing at: $releasePath');
    }

    return releasePath;
  }
}