import 'dart:typed_data';

final class VaultKey {
  VaultKey(Uint8List bytes)
    : assert(bytes.length == 32, 'VaultKey must be 32 bytes'),
      _bytes = Uint8List.fromList(bytes);

  final Uint8List _bytes;

  Uint8List get bytes => _bytes;

  void zeroize() {
    _bytes.fillRange(0, _bytes.length, 0);
  }

  @override
  String toString() => 'VaultKey(***)';
}
