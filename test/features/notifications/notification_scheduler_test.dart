import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vinely/features/notifications/application/notification_scheduler.dart';
import 'package:vinely/features/notifications/application/notification_settings.dart';

void main() {
  late NotificationSettings settings;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final prefs = await SharedPreferences.getInstance();
    settings = NotificationSettings(prefs);
  });

  NotificationScheduler scheduler() =>
      NotificationScheduler(settings: settings);

  group('NotificationSettingsValue.isQuietHour', () {
    test('wrap-around 22..07: hours 22, 23, 0, 6 are quiet', () {
      const v = NotificationSettingsValue(quietStartHour: 22, quietEndHour: 7);
      expect(v.isQuietHour(22), isTrue);
      expect(v.isQuietHour(23), isTrue);
      expect(v.isQuietHour(0), isTrue);
      expect(v.isQuietHour(6), isTrue);
      expect(v.isQuietHour(7), isFalse);
      expect(v.isQuietHour(12), isFalse);
      expect(v.isQuietHour(21), isFalse);
    });

    test('non-wrap 10..14: only 10..13 quiet', () {
      const v = NotificationSettingsValue(quietStartHour: 10, quietEndHour: 14);
      expect(v.isQuietHour(9), isFalse);
      expect(v.isQuietHour(10), isTrue);
      expect(v.isQuietHour(13), isTrue);
      expect(v.isQuietHour(14), isFalse);
    });

    test('start == end disables quiet', () {
      const v = NotificationSettingsValue(quietStartHour: 5, quietEndHour: 5);
      for (var h = 0; h < 24; h++) {
        expect(v.isQuietHour(h), isFalse);
      }
    });
  });

  group('computeNextDaily', () {
    test('returns null when daily disabled', () async {
      await settings.setDailyEnabled(false);
      final v = settings.read();
      final out = scheduler().computeNextDaily(v, DateTime(2026, 5, 13, 8, 0));
      expect(out, isNull);
    });

    test('today at configured time if still in future', () async {
      await settings.setDailyTime(const TimeOfDay(hour: 20, minute: 0));
      final v = settings.read();
      final out =
          scheduler().computeNextDaily(v, DateTime(2026, 5, 13, 12, 0));
      expect(out, DateTime(2026, 5, 13, 20, 0));
    });

    test('tomorrow if configured time already passed today', () async {
      await settings.setDailyTime(const TimeOfDay(hour: 8, minute: 0));
      final v = settings.read();
      final out =
          scheduler().computeNextDaily(v, DateTime(2026, 5, 13, 12, 0));
      expect(out, DateTime(2026, 5, 14, 8, 0));
    });

    test('pushes to quietEnd when configured time inside quiet window', () async {
      // Daily set to 03:00 with quiet 22..07 — should push to 07:00 same day.
      await settings.setDailyTime(const TimeOfDay(hour: 3, minute: 0));
      await settings.setQuietStart(22);
      await settings.setQuietEnd(7);
      final v = settings.read();
      // Now is 2026-05-13 01:00 (also quiet).
      final out =
          scheduler().computeNextDaily(v, DateTime(2026, 5, 13, 1, 0));
      expect(out, DateTime(2026, 5, 13, 7, 0));
    });

    test('quiet-push that ends up before now rolls to next day', () async {
      // Daily 03:00, quiet 22..07. Now is 08:00 — push lands at 07:00 today
      // which is <= now, so should roll forward to next day's 07:00.
      await settings.setDailyTime(const TimeOfDay(hour: 3, minute: 0));
      await settings.setQuietStart(22);
      await settings.setQuietEnd(7);
      final v = settings.read();
      final out =
          scheduler().computeNextDaily(v, DateTime(2026, 5, 13, 8, 0));
      expect(out, DateTime(2026, 5, 14, 7, 0));
    });
  });

  group('computeNextWeekly', () {
    test('returns null when weekly disabled', () async {
      await settings.setWeeklyEnabled(false);
      final v = settings.read();
      final out = scheduler().computeNextWeekly(v, DateTime(2026, 5, 13, 8, 0));
      expect(out, isNull);
    });

    test('next Saturday 10:00 from a mid-week clock', () async {
      // 2026-05-13 is a Wednesday — expect Saturday 2026-05-16 10:00.
      final v = settings.read();
      final out =
          scheduler().computeNextWeekly(v, DateTime(2026, 5, 13, 8, 0));
      expect(out, DateTime(2026, 5, 16, 10, 0));
      expect(out!.weekday, DateTime.saturday);
    });

    test('if today is Saturday past 10:00, rolls to next Saturday', () async {
      // Saturday 2026-05-16 11:00 → next Sat 2026-05-23 10:00.
      final v = settings.read();
      final out =
          scheduler().computeNextWeekly(v, DateTime(2026, 5, 16, 11, 0));
      expect(out, DateTime(2026, 5, 23, 10, 0));
    });
  });

  test('apply() is a no-op when plugin is null (smoke)', () async {
    await scheduler().apply();
  });
}
