import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'data/database/connection.dart';
import 'features/notifications/application/notification_bootstrap.dart';
import 'features/notifications/application/notification_scheduler.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  setupSqlCipherOverride();

  final plugin = await initLocalNotifications();

  runApp(
    ProviderScope(
      overrides: [
        if (plugin != null)
          flutterLocalNotificationsPluginProvider
              .overrideWithValue(plugin),
      ],
      child: const _SchedulerBootstrapper(child: VinelyApp()),
    ),
  );
}

/// Applies notification scheduling once providers are ready.
/// Listens to the scheduler future and triggers apply() on completion.
class _SchedulerBootstrapper extends ConsumerStatefulWidget {
  const _SchedulerBootstrapper({required this.child});
  final Widget child;

  @override
  ConsumerState<_SchedulerBootstrapper> createState() => _SchedulerBootstrapperState();
}

class _SchedulerBootstrapperState extends ConsumerState<_SchedulerBootstrapper> {
  @override
  Widget build(BuildContext context) {
    final async = ref.watch(notificationSchedulerProvider);
    ref.listen<AsyncValue<NotificationScheduler>>(
      notificationSchedulerProvider,
      (_, next) {
        next.whenData((s) => s.apply());
      },
    );
    // Apply immediately if already resolved on first build.
    async.whenData((s) => s.apply());
    return widget.child;
  }
}

// Re-export so VinelyApp / scheduler can read the plugin from main.
typedef VinelyNotificationsPlugin = FlutterLocalNotificationsPlugin;
