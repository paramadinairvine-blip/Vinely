import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../lock/application/app_lock_state.dart';

const _kDailyEnabled = 'vinely.notif.daily_enabled';
const _kDailyHour = 'vinely.notif.daily_hour';
const _kDailyMinute = 'vinely.notif.daily_minute';
const _kWeeklyEnabled = 'vinely.notif.weekly_enabled';
const _kQuietStartHour = 'vinely.notif.quiet_start_hour';
const _kQuietEndHour = 'vinely.notif.quiet_end_hour';
const _kFrequencyCapDaily = 'vinely.notif.cap_daily';

@immutable
class NotificationSettingsValue {
  const NotificationSettingsValue({
    this.dailyReminderEnabled = true,
    this.dailyTime = const TimeOfDay(hour: 20, minute: 0),
    this.weeklySummaryEnabled = true,
    this.quietStartHour = 22,
    this.quietEndHour = 7,
    this.dailyFrequencyCap = 2,
  });

  final bool dailyReminderEnabled;
  final TimeOfDay dailyTime;
  final bool weeklySummaryEnabled;
  final int quietStartHour;
  final int quietEndHour;
  final int dailyFrequencyCap;

  bool isQuietHour(int hour) {
    if (quietStartHour == quietEndHour) return false;
    if (quietStartHour < quietEndHour) {
      return hour >= quietStartHour && hour < quietEndHour;
    }
    // wraps around midnight
    return hour >= quietStartHour || hour < quietEndHour;
  }
}

class NotificationSettings {
  NotificationSettings(this._prefs);
  final SharedPreferences _prefs;

  NotificationSettingsValue read() {
    return NotificationSettingsValue(
      dailyReminderEnabled: _prefs.getBool(_kDailyEnabled) ?? true,
      dailyTime: TimeOfDay(
        hour: _prefs.getInt(_kDailyHour) ?? 20,
        minute: _prefs.getInt(_kDailyMinute) ?? 0,
      ),
      weeklySummaryEnabled: _prefs.getBool(_kWeeklyEnabled) ?? true,
      quietStartHour: _prefs.getInt(_kQuietStartHour) ?? 22,
      quietEndHour: _prefs.getInt(_kQuietEndHour) ?? 7,
      dailyFrequencyCap: _prefs.getInt(_kFrequencyCapDaily) ?? 2,
    );
  }

  Future<void> setDailyEnabled(bool v) => _prefs.setBool(_kDailyEnabled, v);
  Future<void> setDailyTime(TimeOfDay t) async {
    await _prefs.setInt(_kDailyHour, t.hour);
    await _prefs.setInt(_kDailyMinute, t.minute);
  }
  Future<void> setWeeklyEnabled(bool v) => _prefs.setBool(_kWeeklyEnabled, v);
  Future<void> setQuietStart(int h) => _prefs.setInt(_kQuietStartHour, h);
  Future<void> setQuietEnd(int h) => _prefs.setInt(_kQuietEndHour, h);
  Future<void> setDailyCap(int n) => _prefs.setInt(_kFrequencyCapDaily, n);
}

final notificationSettingsProvider =
    FutureProvider<NotificationSettings>((ref) async {
  final prefs = await ref.watch(sharedPreferencesProvider.future);
  return NotificationSettings(prefs);
});
