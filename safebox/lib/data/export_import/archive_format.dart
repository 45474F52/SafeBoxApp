import 'dart:convert';
import 'dart:typed_data';

/// Общие константы формата writer/reader. Значения фиксированы.
abstract final class ArchiveFormat {
  static const int iterations = 100000;
  static const int saltLength = 16;
  static const int nonceLength = 12;
  static const List<int> magic = [0x53, 0x42, 0x58, 0x31]; // SBX1
  static const String entryName = 'vault.json.enc';
  static const String metadataEntry = 'metadata.json';
  static const String innerFormat = 'safebox-vault';
  static const int innerVersion = 1;

  static final Uint8List aad = Uint8List.fromList(
    utf8.encode('safebox-archive-v1'),
  );
}
