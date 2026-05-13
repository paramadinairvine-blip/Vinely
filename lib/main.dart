import 'package:flutter/material.dart';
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

/// Applies notification scheduling once providers are ready. Uses ref.listen
/// so apply() runs exactly once per resolution (and re-runs on settings
/// changes), instead of every widget rebuild.
class _SchedulerBootstrapper extends ConsumerStatefulWidget {
  const _SchedulerBootstrapper({required this.child});
  final Widget child;

  @override
  ConsumerState<_SchedulerBootstrapper> createState() => _SchedulerBootstrapperState();
}

class _SchedulerBootstrapperState extends ConsumerState<_SchedulerBootstrapper> {
  bool _appliedInitial = false;

  void _safeApply(NotificationScheduler s) {
    s.apply().catchError((Object e, StackTrace st) {
      // Scheduler failures should never crash the app — log and move on.
      // The user can re-trigger by toggling settings.
      debugPrint('Scheduler apply() failed: $e\n$st');
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<NotificationScheduler>>(
      notificationSchedulerProvider,
      (_, next) => next.whenData(_safeApply),
    );
    // One-shot fallback: if the provider was already resolved before our
    // listener was attached, apply once. Subsequent changes go through
    // ref.listen above — no per-rebuild work.
    if (!_appliedInitial) {
      final initial = ref.read(notificationSchedulerProvider);
      initial.whenData((s) {
        _appliedInitial = true;
        _safeApply(s);
      });
    }
    return widget.child;
  }
}
