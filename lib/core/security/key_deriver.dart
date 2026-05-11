import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

const int _iterations = 100000;
const int _keyLengthBytes = 32;
const String _domainSeparator = 'vinely.db.key.v1';

/// Derives the 256-bit database encryption key from the user PIN + salt.
///
/// Uses PBKDF2-HMAC-SHA256 with a different domain separator than PinHasher
/// so the PIN-hash and the database key can never collide.
class KeyDeriver {
  const KeyDeriver();

  Uint8List derive({required String pin, required String saltBase64}) {
    final salt = base64Decode(saltBase64);
    final pinBytes = utf8.encode('$_domainSeparator|$pin');
    return _pbkdf2(pinBytes, salt, _iterations, _keyLengthBytes);
  }

  /// SQLCipher accepts the key as a hex blob via `PRAGMA key = "x'<hex>'"`.
  /// Hex form is preferred over raw because PRAGMA strings can't safely
  /// transport arbitrary bytes.
  String deriveHex({required String pin, required String saltBase64}) {
    final key = derive(pin: pin, saltBase64: saltBase64);
    final sb = StringBuffer();
    for (final b in key) {
      sb.write(b.toRadixString(16).padLeft(2, '0'));
    }
    return sb.toString();
  }
}

Uint8List _pbkdf2(List<int> password, List<int> salt, int iterations, int keyLength) {
  final hmac = Hmac(sha256, password);
  final blockCount = (keyLength + 31) ~/ 32;
  final result = BytesBuilder();
  for (var blockIndex = 1; blockIndex <= blockCount; blockIndex++) {
    final block = _pbkdf2Block(hmac, salt, iterations, blockIndex);
    result.add(block);
  }
  return Uint8List.fromList(result.toBytes().sublist(0, keyLength));
}

Uint8List _pbkdf2Block(Hmac hmac, List<int> salt, int iterations, int blockIndex) {
  final initial = <int>[
    ...salt,
    (blockIndex >> 24) & 0xff,
    (blockIndex >> 16) & 0xff,
    (blockIndex >> 8) & 0xff,
    blockIndex & 0xff,
  ];
  var u = Uint8List.fromList(hmac.convert(initial).bytes);
  final result = Uint8List.fromList(u);
  for (var i = 1; i < iterations; i++) {
    u = Uint8List.fromList(hmac.convert(u).bytes);
    for (var j = 0; j < result.length; j++) {
      result[j] ^= u[j];
    }
  }
  return result;
}
