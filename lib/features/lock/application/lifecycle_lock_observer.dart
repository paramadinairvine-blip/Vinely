import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_lock_state.dart';

const Duration kBackgroundLockThreshold = Duration(minutes: 5);

/// Reader signature shared by `Ref` and `ProviderContainer` so the observer
/// can be unit-tested with a bare `ProviderContainer`.
typedef ProviderReader = T Function<T>(ProviderListenable<T>);

class LifecycleLockObserver extends WidgetsBindingObserver {
  LifecycleLockObserver(this._read, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  final ProviderReader _read;
  final DateTime Function() _clock;
  DateTime? _pausedAt;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.hidden) {
      _pausedAt = _clock();
      return;
    }
    if (state == AppLifecycleState.resumed) {
      final paused = _pausedAt;
      _pausedAt = null;
      if (paused == null) return;
      final elapsed = _clock().difference(paused);
      if (elapsed < kBackgroundLockThreshold) return;
      final statusAsync = _read(appLockStatusProvider);
      final status = statusAsync.maybeWhen(
        data: (s) => s,
        orElse: () => null,
      );
      if (status == AppLockStatus.unlocked) {
        _read(appLockStatusProvider.notifier).markLocked();
      }
    }
  }
}

final lifecycleLockObserverProvider = Provider<LifecycleLockObserver>((ref) {
  final observer = LifecycleLockObserver(ref.read);
  WidgetsBinding.instance.addObserver(observer);
  ref.onDispose(() => WidgetsBinding.instance.removeObserver(observer));
  return observer;
});
