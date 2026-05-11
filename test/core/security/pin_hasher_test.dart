import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:vinely/core/security/pin_hasher.dart';

void main() {
  const hasher = PinHasher();
  // Deterministic salt for tests.
  final salt = base64Encode(List<int>.generate(16, (i) => i));

  group('PinHasher', () {
    test('hash is deterministic for same pin + salt', () {
      final a = hasher.hash(pin: '123456', saltBase64: salt);
      final b = hasher.hash(pin: '123456', saltBase64: salt);
      expect(a, equals(b));
    });

    test('different pin produces different hash', () {
      final a = hasher.hash(pin: '123456', saltBase64: salt);
      final b = hasher.hash(pin: '654321', saltBase64: salt);
      expect(a, isNot(equals(b)));
    });

    test('different salt produces different hash for same pin', () {
      final saltB = base64Encode(List<int>.generate(16, (i) => 15 - i));
      final a = hasher.hash(pin: '123456', saltBase64: salt);
      final b = hasher.hash(pin: '123456', saltBase64: saltB);
      expect(a, isNot(equals(b)));
    });

    test('verify returns true for correct pin', () {
      final h = hasher.hash(pin: '123456', saltBase64: salt);
      expect(hasher.verify(pin: '123456', saltBase64: salt, expectedHashBase64: h), isTrue);
    });

    test('verify returns false for wrong pin', () {
      final h = hasher.hash(pin: '123456', saltBase64: salt);
      expect(hasher.verify(pin: '999999', saltBase64: salt, expectedHashBase64: h), isFalse);
    });

    test('generateSaltBase64 produces 16-byte base64 string', () {
      final s = PinHasher.generateSaltBase64();
      final bytes = base64Decode(s);
      expect(bytes.length, 16);
    });

    test('hash output is 32 bytes (256-bit) base64', () {
      final h = hasher.hash(pin: '123456', saltBase64: salt);
      final bytes = base64Decode(h);
      expect(bytes.length, 32);
    });
  });
}
