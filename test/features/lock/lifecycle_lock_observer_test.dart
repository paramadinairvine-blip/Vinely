import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vinely/features/lock/application/app_lock_state.dart';
import 'package:vinely/features/lock/application/lifecycle_lock_observer.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'vinely.security.salt_b64': 'AAAA',
      'vinely.security.pin_hash_b64': 'BBBB',
    });
  });

  test('paused → resumed under threshold leaves status unchanged', () async {
    var now = DateTime.utc(2026, 5, 11, 12);
    final container = ProviderContainer();
    addTearDown(container.dispose);
    // Pre-warm status to unlocked.
    await container.read(appLockStatusProvider.future);
    container.read(appLockStatusProvider.notifier).markUnlocked();

    final observer = LifecycleLockObserver(container.read, clock: () => now);
    observer.didChangeAppLifecycleState(AppLifecycleState.paused);
    now = now.add(const Duration(minutes: 2));
    observer.didChangeAppLifecycleState(AppLifecycleState.resumed);

    expect(container.read(appLockStatusProvider).value, AppLockStatus.unlocked);
  });

  test('paused → resumed after threshold triggers markLocked', () async {
    var now = DateTime.utc(2026, 5, 11, 12);
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await container.read(appLockStatusProvider.future);
    container.read(appLockStatusProvider.notifier).markUnlocked();

    final observer = LifecycleLockObserver(container.read, clock: () => now);
    observer.didChangeAppLifecycleState(AppLifecycleState.paused);
    now = now.add(const Duration(minutes: 10));
    observer.didChangeAppLifecycleState(AppLifecycleState.resumed);

    expect(container.read(appLockStatusProvider).value, AppLockStatus.locked);
  });

  test('resumed without preceding pause is no-op', () async {
    var now = DateTime.utc(2026, 5, 11, 12);
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await container.read(appLockStatusProvider.future);
    container.read(appLockStatusProvider.notifier).markUnlocked();

    final observer = LifecycleLockObserver(container.read, clock: () => now);
    observer.didChangeAppLifecycleState(AppLifecycleState.resumed);

    expect(container.read(appLockStatusProvider).value, AppLockStatus.unlocked);
  });
}
