import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/theme.dart';
import '../application/pin_unlock_controller.dart';
import 'widgets/pin_keypad.dart';

class PinUnlockScreen extends ConsumerStatefulWidget {
  const PinUnlockScreen({super.key, this.onUnlocked});

  final VoidCallback? onUnlocked;

  @override
  ConsumerState<PinUnlockScreen> createState() => _PinUnlockScreenState();
}

class _PinUnlockScreenState extends ConsumerState<PinUnlockScreen> {
  Timer? _cooldownTicker;

  @override
  void dispose() {
    _cooldownTicker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final state = ref.watch(pinUnlockControllerProvider);
    final controller = ref.read(pinUnlockControllerProvider.notifier);

    _maintainCooldownTicker(state.isCoolingDown);

    ref.listen<PinUnlockState>(pinUnlockControllerProvider, (prev, next) {
      if (next.isUnlocked && (prev?.isUnlocked ?? false) == false) {
        widget.onUnlocked?.call();
        if (Navigator.of(context).canPop()) {
          Navigator.of(context).pop();
        }
      }
    });

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: tokens.spacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: tokens.spacing.xxxl),
              Text('Masuk Vinely', style: theme.textTheme.displaySmall),
              SizedBox(height: tokens.spacing.sm),
              Text(
                'Masukkan PIN 6 digit untuk buka aplikasi.',
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              SizedBox(height: tokens.spacing.xxl),
              PinDotsRow(filled: state.entered.length, hasError: state.errorMessage != null),
              SizedBox(height: tokens.spacing.md),
              SizedBox(
                height: 24,
                child: Center(
                  child: state.isCoolingDown
                      ? Text(
                          'Coba lagi dalam ${state.cooldownRemaining.inSeconds}s',
                          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error),
                        )
                      : state.errorMessage != null
                          ? Text(
                              state.errorMessage!,
                              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error),
                            )
                          : state.isVerifying
                              ? Text('Memeriksa…', style: theme.textTheme.bodySmall)
                              : const SizedBox.shrink(),
                ),
              ),
              SizedBox(height: tokens.spacing.xl),
              PinKeypad(
                enabled: !state.isVerifying && !state.isUnlocked && !state.isCoolingDown,
                onDigit: controller.appendDigit,
                onBackspace: controller.backspace,
              ),
              SizedBox(height: tokens.spacing.lg),
            ],
          ),
        ),
      ),
    );
  }

  void _maintainCooldownTicker(bool isCoolingDown) {
    if (isCoolingDown && _cooldownTicker == null) {
      _cooldownTicker = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) return;
        ref.read(pinUnlockControllerProvider.notifier).refreshAttempts();
      });
    } else if (!isCoolingDown && _cooldownTicker != null) {
      _cooldownTicker!.cancel();
      _cooldownTicker = null;
    }
  }
}
