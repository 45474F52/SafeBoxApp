// scripts/generate_third_party_licenses_md.dart
//
// Usage (from safebox/ project root):
//   dart run scripts/generate_third_party_licenses_md.dart
//   dart run scripts/generate_third_party_licenses_md.dart <input.json> <output.md>
//
// Reads the JSON produced by generate_licenses.dart and emits
// THIRD_PARTY_LICENSES.md, deduplicated by license text.

import 'dart:convert';
import 'dart:io';

const _defaultInput = 'assets/files/third_party_licenses.json';
const _defaultOutput = 'THIRD_PARTY_LICENSES.md';

String _normalize(String s) =>
    s.replaceAll('\r\n', '\n').replaceAll(RegExp(r'\s+'), ' ').trim();

String _detectLicenseName(String text) {
  final t = text.toLowerCase();
  if (t.isEmpty) return 'Unknown';
  if (t.contains('apache license') && t.contains('version 2.0')) {
    return 'Apache-2.0';
  }
  if (t.contains('mozilla public license') && t.contains('version 2.0')) {
    return 'MPL-2.0';
  }
  if (t.contains('permission is hereby granted, free of charge')) {
    return 'MIT';
  }
  if (t.contains('redistribution and use in source and binary forms')) {
    return t.contains('neither the name') ? 'BSD-3-Clause' : 'BSD-2-Clause';
  }
  if (t.contains('this software is provided') && t.contains('as-is')) {
    return 'Zlib';
  }
  if (t.contains('the unlicense')) return 'Unlicense';
  return 'Other';
}

void main(List<String> args) {
  final inputPath = args.isNotEmpty ? args[0] : _defaultInput;
  final outputPath = args.length > 1 ? args[1] : _defaultOutput;

  final inputFile = File(inputPath);
  if (!inputFile.existsSync()) {
    stderr.writeln('Input not found: $inputPath');
    exit(1);
  }

  final entries = (jsonDecode(inputFile.readAsStringSync()) as List)
      .cast<Map<String, dynamic>>();

  final byText = <String, List<String>>{};
  final rawText = <String, String>{};

  for (final e in entries) {
    final pkg = (e['package'] as String?) ?? '<unknown>';
    final text = (e['license'] as String?) ?? '';
    final norm = _normalize(text);
    byText.putIfAbsent(norm, () => []).add(pkg);
    rawText[norm] = text.trim();
  }

  // Disambiguate license names if two different texts have the same detected type.
  final nameCounts = <String, int>{};
  final namesByText = <String, String>{};
  for (final norm in byText.keys) {
    final detected = _detectLicenseName(rawText[norm]!);
    final c = nameCounts[detected] ?? 0;
    nameCounts[detected] = c + 1;
    namesByText[norm] = c == 0 ? detected : '$detected (${c + 1})';
  }

  final groups = byText.entries.toList()
    ..sort((a, b) {
      final cmp = namesByText[a.key]!.compareTo(namesByText[b.key]!);
      return cmp != 0 ? cmp : a.value.first.compareTo(b.value.first);
    });

  final buf = StringBuffer();
  buf.writeln('# Third-Party Licenses');
  buf.writeln();
  buf.writeln(
    'SafeBox includes the third-party packages listed below. '
    'Each license text is reproduced verbatim in the corresponding section. '
    'This file is generated from `third_party_licenses.json` and must not be edited by hand.',
  );
  buf.writeln();
  buf.writeln(
    'Regenerate with: `dart run scripts/generate_third_party_licenses_md.dart`.',
  );
  buf.writeln();

  buf.writeln('## Summary');
  buf.writeln();
  buf.writeln('| License | Packages |');
  buf.writeln('|---------|----------|');
  for (final g in groups) {
    buf.writeln('| ${namesByText[g.key]} | ${g.value.length} |');
  }
  buf.writeln();

  buf.writeln('## License Texts');
  buf.writeln();
  for (final g in groups) {
    final pkgs = List<String>.from(g.value)..sort();
    buf.writeln('### ${namesByText[g.key]}');
    buf.writeln();
    buf.writeln('**Packages:** ${pkgs.map((p) => '`$p`').join(', ')}');
    buf.writeln();
    buf.writeln('````text');
    buf.writeln(rawText[g.key]!);
    buf.writeln('````');
    buf.writeln();
  }

  File(outputPath).writeAsStringSync(buf.toString());
  stdout.writeln(
    'Wrote $outputPath '
    '(${entries.length} packages, ${groups.length} unique license texts)',
  );
}
