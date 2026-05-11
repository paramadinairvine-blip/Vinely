import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/security/key_deriver.dart';
import '../../../core/security/pin_hasher.dart';
import '../../../data/security/attempts_tracker.dart';
import '../../../data/security/salt_storage.dart';
import 'app_lock_state.dart';
import 'pin_setup_controller.dart';

@immutable
class PinUnlockState {
  const PinUnlockState({
    this.entered = '',
    this.errorMessage,
    this.cooldownRemaining = Duration.zero,
    this.remainingAttempts = kMaxAttempts,
    this.isVerifying = false,
    this.isUnlocked = false,
  });

  final String entered;
  final String? errorMessage;
  final Duration cooldownRemaining;
  final int remainingAttempts;
  final bool isVerifying;
  final bool isUnlocked;

  bool get isCoolingDown => cooldownRemaining > Duration.zero;

  PinUnlockState copyWith({
    String? entered,
    Object? errorMessage = _sentinel,
    Duration? cooldownRemaining,
    int? remainingAttempts,
    bool? isVerifying,
    bool? isUnlocked,
  }) {
    return PinUnlockState(
      entered: entered ?? this.entered,
      errorMessage: identical(errorMessage, _sentinel)
          ? this.errorMessage
          : errorMessage as String?,
      cooldownRemaining: cooldownRemaining ?? this.cooldownRemaining,
      remainingAttempts: remainingAttempts ?? this.remainingAttempts,
      isVerifying: isVerifying ?? this.isVerifying,
      isUnlocked: isUnlocked ?? this.isUnlocked,
    );
  }
}

const Object _sentinel = Object();

class PinUnlockController extends StateNotifier<PinUnlockState> {
  PinUnlockController({
    required SaltStorage saltStorage,
    required AttemptsTracker tracker,
    PinHasher? hasher,
    KeyDeriver? deriver,
    this.onUnlocked,
  })  : _saltStorage = saltStorage,
        _tracker = tracker,
        _hasher = hasher ?? const PinHasher(),
        _deriver = deriver ?? const KeyDeriver(),
        super(const PinUnlockState()) {
    _refreshAttempts();
  }

  final SaltStorage _saltStorage;
  final AttemptsTracker _tracker;
  final PinHasher _hasher;
  final KeyDeriver _deriver;
  final VoidCallback? onUnlocked;

  String? _lastDerivedKeyHex;
  String? get derivedKeyHexForTest => _lastDerivedKeyHex;

  void refreshAttempts() => _refreshAttempts();

  void _refreshAttempts() {
    final s = _tracker.read();
    state = state.copyWith(
      cooldownRemaining: s.cooldownRemaining,
      remainingAttempts: s.remainingAttempts,
    );
  }

  void appendDigit(int digit) {
    if (state.isVerifying || state.isUnlocked || state.isCoolingDown) return;
    if (state.entered.length >= kPinLength) return;
    state = state.copyWith(
      entered: '${state.entered}$digit',
      errorMessage: null,
    );
    if (state.entered.length == kPinLength) {
      _attemptUnlock();
    }
  }

  void backspace() {
    if (state.entered.isEmpty) return;
    state = state.copyWith(
      entered: state.entered.substring(0, state.entered.length - 1),
      errorMessage: null,
    );
  }

  Future<void> _attemptUnlock() async {
    final pin = state.entered;
    final salt = _saltStorage.readSaltBase64();
    final storedHash = _saltStorage.readPinHashBase64();
    if (salt == null || storedHash == null) {
      state = state.copyWith(
        errorMessage: 'PIN belum diset.',
        entered: '',
      );
      return;
    }

    state = state.copyWith(isVerifying: true);
    final ok = _hasher.verify(
      pin: pin,
      saltBase64: salt,
      expectedHashBase64: storedHash,
    );

    if (ok) {
      _lastDerivedKeyHex = _deriver.deriveHex(pin: pin, saltBase64: salt);
      await _tracker.recordSuccess();
      state = state.copyWith(
        isVerifying: false,
        isUnlocked: true,
        entered: '',
        errorMessage: null,
        cooldownRemaining: Duration.zero,
        remainingAttempts: kMaxAttempts,
      );
      onUnlocked?.call();
      return;
    }

    final after = await _tracker.recordFailure();
    state = state.copyWith(
      isVerifying: false,
      entered: '',
      errorMessage: after.isCoolingDown
          ? 'Terlalu banyak percobaan. Tunggu ${after.cooldownRemaining.inSeconds} detik.'
          : 'PIN salah. Sisa ${after.remainingAttempts} percobaan.',
      cooldownRemaining: after.cooldownRemaining,
      remainingAttempts: after.remainingAttempts,
    );
  }
}

/// Provider alias — concrete tracker is defined in `app_lock_state.dart` as
/// `attemptsTrackerInitProvider` because `AppLockNotifier.build` pre-warms it.
final attemptsTrackerProvider = attemptsTrackerInitProvider;

final pinUnlockControllerProvider =
    StateNotifierProvider.autoDispose<PinUnlockController, PinUnlockState>((ref) {
  final saltAsync = ref.watch(saltStorageProvider);
  final trackerAsync = ref.watch(attemptsTrackerProvider);
  final salt = saltAsync.requireValue;
  final tracker = trackerAsync.requireValue;
  return PinUnlockController(
    saltStorage: salt,
    tracker: tracker,
    onUnlocked: () {
      ref.read(appLockStatusProvider.notifier).markUnlocked();
    },
  );
});
