import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/theme.dart';
import '../../../features/lock/application/app_lock_state.dart';
import '../../../features/lock/presentation/pin_setup_screen.dart';

class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final tokens = context.tokens;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: tokens.spacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(flex: 2),
              Text(
                'Vinely',
                style: theme.textTheme.displayLarge?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
              SizedBox(height: tokens.spacing.md),
              Text(
                'Vinely bantu kamu lihat kemana uang pergi — '
                'tanpa drama, tanpa daftar.',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const Spacer(flex: 3),
              FilledButton(
                onPressed: () => _onStartPressed(context, ref),
                child: const Text('Mulai dari HP ini saja'),
              ),
              SizedBox(height: tokens.spacing.md),
              Text(
                'Data kamu tersimpan di HP ini saja. Tidak perlu email atau daftar.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              SizedBox(height: tokens.spacing.xl),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _onStartPressed(BuildContext context, WidgetRef ref) async {
    // Ensure shared_preferences is ready before pushing PinSetupScreen so
    // its providers can synchronously requireValue.
    await ref.read(sharedPreferencesProvider.future);
    if (!context.mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const PinSetupScreen()),
    );
  }
}
