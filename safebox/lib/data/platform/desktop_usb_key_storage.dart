import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';
import 'package:safebox/core/error/storage_exception.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/data/platform/usb_key_storage.dart';
import 'package:safebox/domain/entities/usb_key_info.dart';

final class DesktopUsbKeyStorage implements UsbKeyStorage {
  static const String _keyFileName = 'safebox_usb_key.json';

  @override
  Future<List<UsbDrive>> findDrives() async {
    try {
      if (Platform.isWindows) return _WindowsDrives.list();
      return await _linuxDrives();
    } catch (e) {
      AppLogger.error('UsbKey: drive scan failed (${e.runtimeType})');
      return const [];
    }
  }

  @override
  Future<String?> read(String drivePath) async {
    final file = _keyFile(drivePath);
    try {
      if (!await file.exists()) return null;
      return await file.readAsString();
    } on FileSystemException {
      return null;
    }
  }

  @override
  Future<void> write(String drivePath, String content) async {
    final file = _keyFile(drivePath);
    final tmp = File('${file.path}.tmp');
    try {
      await tmp.writeAsString(content, flush: true);
      await tmp.rename(file.path);
    } on FileSystemException {
      try {
        if (await tmp.exists()) await tmp.delete();
      } catch (_) {}
      throw const StorageException('usb key write failed');
    }
  }

  @override
  Future<bool> delete(String drivePath) async {
    final file = _keyFile(drivePath);
    try {
      final existed = await file.exists();
      if (existed) await file.delete();
      return existed;
    } on FileSystemException {
      throw const StorageException('usb key delete failed');
    }
  }

  @override
  Future<UsbDrive?> grantDrive() async => null;

  File _keyFile(String drivePath) {
    final sep = Platform.pathSeparator;
    final base = drivePath.endsWith(sep) ? drivePath : '$drivePath$sep';
    return File('$base$_keyFileName');
  }

  Future<List<UsbDrive>> _linuxDrives() async {
    final user = Platform.environment['USER'] ?? '';
    final seen = <String>{};
    final drives = <UsbDrive>[];

    Future<void> scan(String root, {required bool userLevel}) async {
      try {
        final dir = Directory(root);
        if (!await dir.exists()) return;
        await for (final entity in dir.list(followLinks: false)) {
          if (entity is! Directory) continue;
          final path = entity.path;
          final name = path.split('/').last;
          if (name.isEmpty) continue;
          if (userLevel && user.isNotEmpty && name == user) {
            await scan(path, userLevel: false);
            continue;
          }
          if (seen.add(path)) {
            drives.add(UsbDrive(path: path, displayName: name));
          }
        }
      } catch (_) {}
    }

    await scan('/media', userLevel: true);
    await scan('/run/media', userLevel: true);
    await scan('/mnt', userLevel: false);
    return drives;
  }
}

final class _WindowsDrives {
  static final DynamicLibrary _lib = DynamicLibrary.open('kernel32.dll');

  static final _getLogicalDrives = _lib
      .lookupFunction<Uint32 Function(), int Function()>('GetLogicalDrives');

  static final _getDriveTypeW = _lib
      .lookupFunction<
        Uint32 Function(Pointer<Utf16>),
        int Function(Pointer<Utf16>)
      >('GetDriveTypeW');

  static final _getVolumeInformationW = _lib
      .lookupFunction<
        Int32 Function(
          Pointer<Utf16>,
          Pointer<Utf16>,
          Uint32,
          Pointer<Uint32>,
          Pointer<Uint32>,
          Pointer<Uint32>,
          Pointer<Utf16>,
          Uint32,
        ),
        int Function(
          Pointer<Utf16>,
          Pointer<Utf16>,
          int,
          Pointer<Uint32>,
          Pointer<Uint32>,
          Pointer<Uint32>,
          Pointer<Utf16>,
          int,
        )
      >('GetVolumeInformationW');

  static const int _driveRemovable = 2;

  static List<UsbDrive> list() {
    final result = <UsbDrive>[];
    final mask = _getLogicalDrives();
    for (var i = 0; i < 26; i++) {
      if ((mask & (1 << i)) == 0) continue;
      final letter = String.fromCharCode(65 + i);
      final root = '$letter:\\';
      final rootPtr = root.toNativeUtf16(allocator: calloc);
      try {
        if (_getDriveTypeW(rootPtr) != _driveRemovable) continue;
        result.add(UsbDrive(path: root, displayName: _label(rootPtr, root)));
      } finally {
        calloc.free(rootPtr);
      }
    }
    return result;
  }

  static String _label(Pointer<Utf16> rootPtr, String root) {
    final nameBuf = calloc<Uint16>(256);
    final serial = calloc<Uint32>();
    final maxLen = calloc<Uint32>();
    final flags = calloc<Uint32>();
    try {
      final ok = _getVolumeInformationW(
        rootPtr,
        nameBuf.cast<Utf16>(),
        256,
        serial,
        maxLen,
        flags,
        nullptr,
        0,
      );
      if (ok == 0) return root;
      final name = nameBuf.cast<Utf16>().toDartString();
      return name.isEmpty ? root : '$name ($root)';
    } catch (_) {
      return root;
    } finally {
      calloc.free(nameBuf);
      calloc.free(serial);
      calloc.free(maxLen);
      calloc.free(flags);
    }
  }
}
