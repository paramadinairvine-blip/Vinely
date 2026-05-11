import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:vinely/core/security/key_deriver.dart';
import 'package:vinely/core/security/pin_hasher.dart';

void main() {
  const deriver = KeyDeriver();
  const hasher = PinHasher();
  final salt = base64Encode(List<int>.generate(16, (i) => i));

  group('KeyDeriver', () {
    test('derives 32-byte (256-bit) key', () {
      final key = deriver.derive(pin: '123456', saltBase64: salt);
      expect(key.length, 32);
    });

    test('deterministic for same pin + salt', () {
      final a = deriver.derive(pin: '123456', saltBase64: salt);
      final b = deriver.derive(pin: '123456', saltBase64: salt);
      expect(a, equals(b));
    });

    test('different salt yields different key', () {
      final saltB = base64Encode(List<int>.generate(16, (i) => 15 - i));
      final a = deriver.derive(pin: '123456', saltBase64: salt);
      final b = deriver.derive(pin: '123456', saltBase64: saltB);
      expect(a, isNot(equals(b)));
    });

    test('different pin yields different key', () {
      final a = deriver.derive(pin: '123456', saltBase64: salt);
      final b = deriver.derive(pin: '654321', saltBase64: salt);
      expect(a, isNot(equals(b)));
    });

    test('domain separator: key NOT equal to PIN hash for same pin+salt', () {
      // Critical security property — PIN hash bytes must never accidentally
      // equal the database encryption key bytes, otherwise an attacker who
      // reads the hash could decrypt the database.
      final keyBytes = deriver.derive(pin: '123456', saltBase64: salt);
      final hashB64 = hasher.hash(pin: '123456', saltBase64: salt);
      final hashBytes = base64Decode(hashB64);
      expect(keyBytes, isNot(equals(hashBytes)));
    });

    test('deriveHex returns 64-char lowercase hex string', () {
      final hex = deriver.deriveHex(pin: '123456', saltBase64: salt);
      expect(hex.length, 64);
      expect(RegExp(r'^[0-9a-f]+$').hasMatch(hex), isTrue);
    });
  });
}
