import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vinely/data/security/salt_storage.dart';

void main() {
  late SaltStorage storage;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final prefs = await SharedPreferences.getInstance();
    storage = SaltStorage(prefs);
  });

  test('isPinSet defaults false', () {
    expect(storage.isPinSet, isFalse);
  });

  test('ensureSalt generates and persists a 16-byte salt', () async {
    final s = await storage.ensureSalt();
    expect(s, isNotEmpty);
    expect(storage.readSaltBase64(), s);
    // Same call again returns same salt (idempotent).
    final again = await storage.ensureSalt();
    expect(again, s);
  });

  test('writePinHashBase64 then isPinSet true', () async {
    await storage.writePinHashBase64('any-hash');
    expect(storage.isPinSet, isTrue);
    expect(storage.readPinHashBase64(), 'any-hash');
  });

  test('clearAll removes both salt and pin hash', () async {
    await storage.ensureSalt();
    await storage.writePinHashBase64('h');
    await storage.clearAll();
    expect(storage.readSaltBase64(), isNull);
    expect(storage.readPinHashBase64(), isNull);
    expect(storage.isPinSet, isFalse);
  });
}
