import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../data/security/salt_storage.dart';

enum AppLockStatus { notSetUp, locked, unlocked }

final sharedPreferencesProvider = FutureProvider<SharedPreferences>((ref) {
  return SharedPreferences.getInstance();
});

final saltStorageProvider = FutureProvider<SaltStorage>((ref) async {
  final prefs = await ref.watch(sharedPreferencesProvider.future);
  return SaltStorage(prefs);
});

final appLockStatusProvider = StateProvider<AppLockStatus>((ref) {
  return AppLockStatus.locked;
});
