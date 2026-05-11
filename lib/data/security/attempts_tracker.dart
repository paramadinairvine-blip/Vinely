import 'package:shared_preferences/shared_preferences.dart';

const String _attemptsKey = 'vinely.security.attempts';
const String _cooldownUntilKey = 'vinely.security.cooldown_until_ms';

const int kMaxAttempts = 3;
const Duration kCooldownDuration = Duration(seconds: 30);

/// Result of evaluating the current attempt state.
class AttemptsState {
  const AttemptsState({
    required this.attempts,
    required this.cooldownRemaining,
  });

  final int attempts;
  final Duration cooldownRemaining;

  bool get isCoolingDown => cooldownRemaining > Duration.zero;
  int get remainingAttempts => (kMaxAttempts - attempts).clamp(0, kMaxAttempts);
}

class AttemptsTracker {
  AttemptsTracker(this._prefs, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  final SharedPreferences _prefs;
  final DateTime Function() _clock;

  AttemptsState read() {
    final attempts = _prefs.getInt(_attemptsKey) ?? 0;
    final cooldownUntilMs = _prefs.getInt(_cooldownUntilKey) ?? 0;
    final now = _clock().millisecondsSinceEpoch;
    final remainingMs = cooldownUntilMs - now;
    return AttemptsState(
      attempts: attempts,
      cooldownRemaining: remainingMs > 0
          ? Duration(milliseconds: remainingMs)
          : Duration.zero,
    );
  }

  /// Records a failed attempt. Returns the new state — if attempts
  /// reaches [kMaxAttempts], a cooldown is started and the counter resets
  /// so the next round starts fresh.
  Future<AttemptsState> recordFailure() async {
    final current = read();
    final next = current.attempts + 1;
    if (next >= kMaxAttempts) {
      final until = _clock().add(kCooldownDuration).millisecondsSinceEpoch;
      await _prefs.setInt(_attemptsKey, 0);
      await _prefs.setInt(_cooldownUntilKey, until);
    } else {
      await _prefs.setInt(_attemptsKey, next);
    }
    return read();
  }

  Future<void> recordSuccess() async {
    await _prefs.remove(_attemptsKey);
    await _prefs.remove(_cooldownUntilKey);
  }
}
