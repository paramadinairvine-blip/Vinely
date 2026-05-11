import 'package:shared_preferences/shared_preferences.dart';

import '../../core/security/pin_hasher.dart';

const String _saltKey = 'vinely.security.salt_b64';
const String _pinHashKey = 'vinely.security.pin_hash_b64';

/// Persists the salt (low-sensitivity) and the PIN PBKDF2 hash.
///
/// Both live in shared_preferences. Salt is meant to be public (PBKDF2
/// security comes from the secret PIN). The PIN hash, while ideally
/// stored in the encrypted settings table per Architecture Decision 5,
/// is kept here in MVP to keep the unlock flow self-contained — before
/// the database opens, we can't read from `settings`.
class SaltStorage {
  SaltStorage(this._prefs);

  final SharedPreferences _prefs;

  String? readSaltBase64() => _prefs.getString(_saltKey);

  Future<void> writeSaltBase64(String saltBase64) =>
      _prefs.setString(_saltKey, saltBase64);

  String? readPinHashBase64() => _prefs.getString(_pinHashKey);

  Future<void> writePinHashBase64(String hashBase64) =>
      _prefs.setString(_pinHashKey, hashBase64);

  /// Generates a fresh salt, persists it, and returns the base64 value.
  Future<String> ensureSalt() async {
    final existing = readSaltBase64();
    if (existing != null && existing.isNotEmpty) return existing;
    final salt = PinHasher.generateSaltBase64();
    await writeSaltBase64(salt);
    return salt;
  }

  bool get isPinSet => (readPinHashBase64() ?? '').isNotEmpty;

  Future<void> clearAll() async {
    await _prefs.remove(_saltKey);
    await _prefs.remove(_pinHashKey);
  }
}
