import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// One-shot bootstrap for flutter_local_notifications + timezone DB.
/// Returns a fully-initialized plugin instance, or null when init fails.
/// Should be called once at app startup before runApp().
Future<FlutterLocalNotificationsPlugin?> initLocalNotifications() async {
  try {
    tzdata.initializeTimeZones();
    try {
      final localName = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(localName));
    } catch (_) {
      // Fallback: leave tz.local at UTC; zonedSchedule will still fire.
    }

    const initSettings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    );
    final plugin = FlutterLocalNotificationsPlugin();
    await plugin.initialize(settings: initSettings);

    // Android 13+ silently drops notifications without a runtime grant.
    // Request once at startup; user denial just means the schedule fires
    // into the void — surfacing that is the settings screen's job, not ours.
    final android = plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    await android?.requestNotificationsPermission();

    return plugin;
  } catch (_) {
    return null;
  }
}
