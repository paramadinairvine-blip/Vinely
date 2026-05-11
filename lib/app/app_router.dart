import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/lock/application/app_lock_state.dart';
import '../features/lock/application/lifecycle_lock_observer.dart';
import '../features/lock/presentation/pin_unlock_screen.dart';
import '../features/onboarding/presentation/welcome_screen.dart';
import '../features/shell/presentation/main_shell.dart';
import 'theme/theme.dart';

class AppRouter extends ConsumerWidget {
  const AppRouter({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Eagerly initialize the lifecycle observer.
    ref.watch(lifecycleLockObserverProvider);
    final statusAsync = ref.watch(appLockStatusProvider);
    return AnimatedSwitcher(
      duration: context.tokens.motion.standard,
      switchInCurve: context.tokens.motion.enterCurve,
      switchOutCurve: context.tokens.motion.exitCurve,
      child: statusAsync.when(
        loading: () => const _SplashScreen(key: ValueKey('splash')),
        error: (e, _) => _ErrorScreen(error: e, key: const ValueKey('error')),
        data: (status) {
          switch (status) {
            case AppLockStatus.notSetUp:
              return const WelcomeScreen(key: ValueKey('welcome'));
            case AppLockStatus.locked:
              return const PinUnlockScreen(key: ValueKey('unlock'));
            case AppLockStatus.unlocked:
              return const MainShell(key: ValueKey('shell'));
          }
        },
      ),
    );
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Vinely',
              style: theme.textTheme.displayMedium?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
            SizedBox(height: context.tokens.spacing.xl),
            SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: theme.colorScheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorScreen extends StatelessWidget {
  const _ErrorScreen({required this.error, super.key});

  final Object error;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(context.tokens.spacing.lg),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.error_outline, color: theme.colorScheme.error, size: 48),
                SizedBox(height: context.tokens.spacing.md),
                Text(
                  'Gagal mulai aplikasi',
                  style: theme.textTheme.titleLarge,
                ),
                SizedBox(height: context.tokens.spacing.sm),
                Text(
                  '$error',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
