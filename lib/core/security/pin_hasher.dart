import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

const int _iterations = 100000;
const int _hashLengthBytes = 32;
const String _domainSeparator = 'vinely.pin.hash.v1';

class PinHasher {
  const PinHasher();

  String hash({required String pin, required String saltBase64}) {
    final salt = base64Decode(saltBase64);
    final pinBytes = utf8.encode('$_domainSeparator|$pin');
    final derived = _pbkdf2(pinBytes, salt, _iterations, _hashLengthBytes);
    return base64Encode(derived);
  }

  bool verify({
    required String pin,
    required String saltBase64,
    required String expectedHashBase64,
  }) {
    final actual = hash(pin: pin, saltBase64: saltBase64);
    return _constantTimeEquals(actual, expectedHashBase64);
  }

  static String generateSaltBase64({Random? random}) {
    final rng = random ?? Random.secure();
    final salt = Uint8List(16);
    for (var i = 0; i < salt.length; i++) {
      salt[i] = rng.nextInt(256);
    }
    return base64Encode(salt);
  }
}

bool _constantTimeEquals(String a, String b) {
  if (a.length != b.length) return false;
  var diff = 0;
  for (var i = 0; i < a.length; i++) {
    diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
  }
  return diff == 0;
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
