import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vinely/data/security/attempts_tracker.dart';

void main() {
  late DateTime now;
  late AttemptsTracker tracker;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final prefs = await SharedPreferences.getInstance();
    now = DateTime.utc(2026, 5, 11, 12);
    tracker = AttemptsTracker(prefs, clock: () => now);
  });

  test('initial state: 0 attempts, no cooldown', () {
    final s = tracker.read();
    expect(s.attempts, 0);
    expect(s.cooldownRemaining, Duration.zero);
    expect(s.isCoolingDown, isFalse);
    expect(s.remainingAttempts, kMaxAttempts);
  });

  test('first failure increments attempts, no cooldown yet', () async {
    final s = await tracker.recordFailure();
    expect(s.attempts, 1);
    expect(s.isCoolingDown, isFalse);
    expect(s.remainingAttempts, kMaxAttempts - 1);
  });

  test('third failure starts 30s cooldown and resets counter', () async {
    await tracker.recordFailure();
    await tracker.recordFailure();
    final s = await tracker.recordFailure();
    expect(s.isCoolingDown, isTrue);
    expect(s.cooldownRemaining, kCooldownDuration);
    expect(s.attempts, 0, reason: 'counter resets after cooldown trigger');
  });

  test('cooldown elapses when clock advances', () async {
    await tracker.recordFailure();
    await tracker.recordFailure();
    await tracker.recordFailure();
    now = now.add(kCooldownDuration + const Duration(seconds: 1));
    final s = tracker.read();
    expect(s.isCoolingDown, isFalse);
    expect(s.cooldownRemaining, Duration.zero);
  });

  test('recordSuccess clears attempts + cooldown', () async {
    await tracker.recordFailure();
    await tracker.recordSuccess();
    final s = tracker.read();
    expect(s.attempts, 0);
    expect(s.cooldownRemaining, Duration.zero);
  });
}
