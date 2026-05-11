import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../lock/application/app_lock_state.dart';

const String kBiometricEnabledKey = 'vinely.security.biometric_enabled';

class BiometricSettings {
  BiometricSettings(this._prefs);

  final SharedPreferences _prefs;

  bool get isEnabled => _prefs.getBool(kBiometricEnabledKey) ?? false;

  Future<void> setEnabled(bool value) =>
      _prefs.setBool(kBiometricEnabledKey, value);
}

final biometricSettingsProvider = FutureProvider<BiometricSettings>((ref) async {
  final prefs = await ref.watch(sharedPreferencesProvider.future);
  return BiometricSettings(prefs);
});
