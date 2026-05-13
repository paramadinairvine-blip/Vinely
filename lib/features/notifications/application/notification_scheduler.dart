import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' as tz;

import 'notification_settings.dart';

const int kDailyReminderId = 1001;
const int kWeeklySummaryId = 1002;

const _dailyChannelId = 'vinely_daily';
const _weeklyChannelId = 'vinely_weekly';

@visibleForTesting
class ScheduleDecision {
  const ScheduleDecision({
    required this.daily,
    required this.weekly,
  });
  final DateTime? daily;
  final DateTime? weekly;
}

class NotificationScheduler {
  NotificationScheduler({
    required this.settings,
    FlutterLocalNotificationsPlugin? plugin,
  }) : _plugin = plugin;

  final NotificationSettings settings;
  final FlutterLocalNotificationsPlugin? _plugin;

  /// Compute the next fire-time for the daily reminder honoring quiet hours.
  /// Returns null if daily reminders are disabled or the configured time falls
  /// inside the quiet window with no valid same-day alternative.
  @visibleForTesting
  DateTime? computeNextDaily(NotificationSettingsValue v, DateTime now) {
    if (!v.dailyReminderEnabled) return null;
    final candidate = DateTime(
      now.year,
      now.month,
      now.day,
      v.dailyTime.hour,
      v.dailyTime.minute,
    );
    var fire = candidate.isAfter(now)
        ? candidate
        : candidate.add(const Duration(days: 1));
    // If the chosen hour sits inside quiet hours, push to the configured
    // quiet-end hour on the same fire-date.
    if (v.isQuietHour(fire.hour)) {
      fire = DateTime(fire.year, fire.month, fire.day, v.quietEndHour, 0);
      if (!fire.isAfter(now)) {
        fire = fire.add(const Duration(days: 1));
      }
    }
    return fire;
  }

  /// Next Saturday 10:00 (or quiet-end-pushed) for weekly summary.
  @visibleForTesting
  DateTime? computeNextWeekly(NotificationSettingsValue v, DateTime now) {
    if (!v.weeklySummaryEnabled) return null;
    // Find next Saturday 10:00.
    var fire = DateTime(now.year, now.month, now.day, 10, 0);
    while (fire.weekday != DateTime.saturday || !fire.isAfter(now)) {
      fire = fire.add(const Duration(days: 1));
      fire = DateTime(fire.year, fire.month, fire.day, 10, 0);
    }
    if (v.isQuietHour(fire.hour)) {
      fire = DateTime(fire.year, fire.month, fire.day, v.quietEndHour, 0);
      if (fire.weekday != DateTime.saturday) {
        // Saturday + quietEnd should still be Saturday since quietEnd typically
        // < 10. If somehow not, push to next Saturday.
        while (fire.weekday != DateTime.saturday) {
          fire = fire.add(const Duration(days: 1));
        }
      }
    }
    return fire;
  }

  /// Returns the decisions without scheduling. Useful for tests + diagnostics.
  @visibleForTesting
  ScheduleDecision decide({DateTime? now}) {
    final v = settings.read();
    final clock = now ?? DateTime.now();
    return ScheduleDecision(
      daily: computeNextDaily(v, clock),
      weekly: computeNextWeekly(v, clock),
    );
  }

  /// Apply current settings — cancels stale schedules, registers fresh ones.
  /// No-op when plugin is null (e.g. unit tests without device init).
  ///
  /// Note on quiet-hour push: when a fire-time is pushed off the user's
  /// configured time (e.g. daily=03:00 with quiet=22..07 fires at 07:00),
  /// `matchDateTimeComponents` makes every subsequent automatic recurrence
  /// fire at the pushed time. This is intentional — `apply()` re-runs on
  /// every settings toggle and on app start, so when the user changes
  /// either daily-time or quiet-hours, the schedule recomputes from
  /// scratch. If the user neither restarts nor toggles for weeks, daily
  /// will keep firing at the last pushed time; that's acceptable for MVP.
  Future<void> apply() async {
    final plugin = _plugin;
    if (plugin == null) return;

    final decision = decide();
    await plugin.cancel(id: kDailyReminderId);
    await plugin.cancel(id: kWeeklySummaryId);

    final dailyAt = decision.daily;
    if (dailyAt != null) {
      await plugin.zonedSchedule(
        id: kDailyReminderId,
        title: 'Catat hari ini?',
        body: 'Sentuh untuk catat pengeluaran cepat.',
        scheduledDate: tz.TZDateTime.from(dailyAt, tz.local),
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            _dailyChannelId,
            'Pengingat harian',
            channelDescription: 'Pengingat catat transaksi setiap hari',
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    }

    final weeklyAt = decision.weekly;
    if (weeklyAt != null) {
      await plugin.zonedSchedule(
        id: kWeeklySummaryId,
        title: 'Ringkasan minggu ini',
        body: 'Lihat total pengeluaran + kategori teratas.',
        scheduledDate: tz.TZDateTime.from(weeklyAt, tz.local),
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            _weeklyChannelId,
            'Ringkasan mingguan',
            channelDescription: 'Ringkasan setiap akhir pekan',
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      );
    }
  }
}

final flutterLocalNotificationsPluginProvider =
    Provider<FlutterLocalNotificationsPlugin?>((ref) => null);

final notificationSchedulerProvider =
    FutureProvider<NotificationScheduler>((ref) async {
  final settings = await ref.watch(notificationSettingsProvider.future);
  final plugin = ref.watch(flutterLocalNotificationsPluginProvider);
  return NotificationScheduler(settings: settings, plugin: plugin);
});
