import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../data/security/attempts_tracker.dart';
import '../../../data/security/salt_storage.dart';

enum AppLockStatus { notSetUp, locked, unlocked }

final sharedPreferencesProvider = FutureProvider<SharedPreferences>((ref) {
  return SharedPreferences.getInstance();
});

final saltStorageProvider = FutureProvider<SaltStorage>((ref) async {
  final prefs = await ref.watch(sharedPreferencesProvider.future);
  return SaltStorage(prefs);
});

final attemptsTrackerInitProvider = FutureProvider<AttemptsTracker>((ref) async {
  final prefs = await ref.watch(sharedPreferencesProvider.future);
  return AttemptsTracker(prefs);
});

class AppLockNotifier extends AsyncNotifier<AppLockStatus> {
  @override
  Future<AppLockStatus> build() async {
    final salt = await ref.watch(saltStorageProvider.future);
    // Pre-warm the attempts tracker so PinUnlockScreen's provider chain
    // doesn't see AsyncLoading when status transitions to locked.
    await ref.watch(attemptsTrackerInitProvider.future);
    return salt.isPinSet ? AppLockStatus.locked : AppLockStatus.notSetUp;
  }

  void markUnlocked() {
    state = const AsyncData(AppLockStatus.unlocked);
  }

  void markLocked() {
    state = const AsyncData(AppLockStatus.locked);
  }

  void markNotSetUp() {
    state = const AsyncData(AppLockStatus.notSetUp);
  }
}

final appLockStatusProvider =
    AsyncNotifierProvider<AppLockNotifier, AppLockStatus>(AppLockNotifier.new);
