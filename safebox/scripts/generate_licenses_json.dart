// Собирает LICENSE-файлы всех пакетов из package_config.json в
// assets/files/third_party_licenses.json для LicenseRegistry/showLicensePage.
// Пакеты Flutter SDK пропускаются — их лицензии Flutter добавляет сам.
import 'dart:convert';
import 'dart:io';

Future<void> main() async {
  final configFile = File('.dart_tool/package_config.json');
  if (!configFile.existsSync()) {
    stderr.writeln('package_config.json not found. Run `flutter pub get`.');
    exitCode = 1;
    return;
  }

  final config =
      jsonDecode(configFile.readAsStringSync()) as Map<String, dynamic>;
  final packages = (config['packages'] as List).cast<Map<String, dynamic>>();
  final entries = <Map<String, String>>[];

  for (final package in packages) {
    final name = package['name'] as String;
    final rootUri = Uri.parse(package['rootUri'] as String);
    final rootDir = rootUri.isScheme('file')
        ? Directory.fromUri(rootUri)
        : Directory.fromUri(configFile.parent.uri.resolveUri(rootUri));

    final path = rootDir.path.replaceAll('\\', '/');
    if (path.contains('/flutter/packages/') ||
        path.contains('/bin/cache/pkg/') ||
        name == 'sky_engine') {
      continue;
    }
    if (!rootDir.existsSync()) continue;

    final licenseFiles = rootDir.listSync().whereType<File>().where((f) {
      final n = f.uri.pathSegments.last.toUpperCase();
      return n.startsWith('LICENSE') ||
          n.startsWith('COPYING') ||
          n == 'UNLICENSE';
    }).toList()..sort((a, b) => a.path.compareTo(b.path));
    if (licenseFiles.isEmpty) continue;

    final text = licenseFiles.map((f) => f.readAsStringSync()).join('\n\n');
    entries.add({'package': name, 'license': text});
  }

  entries.sort((a, b) => a['package']!.compareTo(b['package']!));
  final out = File('assets/files/third_party_licenses.json');
  out.parent.createSync(recursive: true);
  out.writeAsStringSync(const JsonEncoder.withIndent('  ').convert(entries));
  stdout.writeln('Written ${entries.length} licenses -> ${out.path}');
}
