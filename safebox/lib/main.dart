import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:safebox/app/app.dart';
import 'package:safebox/app/providers/app_dirs_provider.dart';
import 'package:safebox/app/providers/app_overrides.dart';

Future<void> main(List<String> args) async {
  final binding = WidgetsFlutterBinding.ensureInitialized();

  if (Platform.isAndroid) {
    FlutterNativeSplash.preserve(widgetsBinding: binding);
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
  }

  final instance = Platform.environment['SAFEBOX_INSTANCE'] ?? '';
  final base = await getApplicationSupportDirectory();
  final supportDir = instance.isEmpty
      ? base
      : Directory('${base.path}${Platform.pathSeparator}$instance');
  if (!await supportDir.exists()) await supportDir.create(recursive: true);

  runApp(_buildProviderScope(supportDir));
}

Widget _buildProviderScope(Directory dir) {
  return ProviderScope(
    overrides: [appSupportDirProvider.overrideWithValue(dir), ...appOverrides],
    child: const SafeBoxApp(),
  );
}
