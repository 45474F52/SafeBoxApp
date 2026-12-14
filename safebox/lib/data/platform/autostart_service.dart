import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/core/logging/app_logger.dart';

abstract interface class AutostartService {
  Future<bool> isEnabled();
  Future<void> setEnabled(bool value);
}

final autostartServiceProvider = Provider<AutostartService>(
  (ref) => DesktopAutostartService(),
);

final class DesktopAutostartService implements AutostartService {
  static const _runKey = r'HKCU\Software\Microsoft\Windows\CurrentVersion\Run';
  static const _valueName = 'SafeBox';

  String get _exe => Platform.resolvedExecutable;

  File get _linuxDesktop {
    final home = Platform.environment['HOME'] ?? '';
    final cfg = Platform.environment['XDG_CONFIG_HOME'] ?? '$home/.config';
    return File('$cfg/autostart/safebox.desktop');
  }

  File get _macPlist {
    final home = Platform.environment['HOME'] ?? '';
    return File('$home/Library/LaunchAgents/com.safebox.app.plist');
  }

  @override
  Future<bool> isEnabled() async {
    try {
      if (Platform.isWindows) {
        final r = await Process.run('reg', [
          'query',
          _runKey,
          '/v',
          _valueName,
        ]);
        return r.exitCode == 0;
      }
      if (Platform.isMacOS) return _macPlist.existsSync();
      return _linuxDesktop.existsSync();
    } catch (e) {
      AppLogger.error('Autostart query failed (${e.runtimeType})');
      return false;
    }
  }

  @override
  Future<void> setEnabled(bool value) async {
    if (Platform.isWindows) {
      final r = value
          ? await Process.run('reg', [
              'add',
              _runKey,
              '/v',
              _valueName,
              '/t',
              'REG_SZ',
              '/d',
              '"$_exe" --tray',
              '/f',
            ])
          : await Process.run('reg', [
              'delete',
              _runKey,
              '/v',
              _valueName,
              '/f',
            ]);
      if (value && r.exitCode != 0) {
        throw StateError('reg add failed: ${r.exitCode}');
      }
      return;
    }

    if (Platform.isMacOS) {
      final f = _macPlist;
      if (!value) {
        if (f.existsSync()) f.deleteSync();
        return;
      }
      f.parent.createSync(recursive: true);
      f.writeAsStringSync('''
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>Label</key><string>com.safebox.app</string>
  <key>ProgramArguments</key>
  <array><string>$_exe</string><string>--tray</string></array>
  <key>RunAtLoad</key><true/>
</dict></plist>
''');
      return;
    }

    final f = _linuxDesktop;
    if (!value) {
      if (f.existsSync()) f.deleteSync();
      return;
    }
    f.parent.createSync(recursive: true);
    f.writeAsStringSync('''
[Desktop Entry]
Type=Application
Name=SafeBox
Exec="$_exe" --tray
Terminal=false
X-GNOME-Autostart-enabled=true
''');
  }
}
