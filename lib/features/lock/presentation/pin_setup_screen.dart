import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/theme.dart';
import '../application/pin_setup_controller.dart';
import 'widgets/pin_keypad.dart';

class PinSetupScreen extends ConsumerWidget {
  const PinSetupScreen({super.key, this.onComplete});

  final VoidCallback? onComplete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final state = ref.watch(pinSetupControllerProvider);
    final controller = ref.read(pinSetupControllerProvider.notifier);

    ref.listen<PinSetupState>(pinSetupControllerProvider, (prev, next) {
      if (next.isComplete && (prev?.isComplete ?? false) == false) {
        onComplete?.call();
        if (Navigator.of(context).canPop()) {
          Navigator.of(context).pop();
        }
      }
    });

    final title = state.stage == PinSetupStage.entry ? 'Buat PIN 6 digit' : 'Ulangi PIN';
    final subtitle = state.stage == PinSetupStage.entry
        ? 'PIN penting — tidak bisa direset tanpa kehilangan data.'
        : 'Masukkan ulang PIN untuk memastikan kamu ingat.';

    return Scaffold(
      appBar: AppBar(title: const Text('Setup PIN')),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: tokens.spacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: tokens.spacing.xl),
              Text(title, style: theme.textTheme.displaySmall),
              SizedBox(height: tokens.spacing.sm),
              Text(
                subtitle,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              SizedBox(height: tokens.spacing.xxl),
              PinDotsRow(
                filled: state.entered.length,
                hasError: state.errorMessage != null,
              ),
              SizedBox(height: tokens.spacing.md),
              SizedBox(
                height: 24,
                child: Center(
                  child: state.errorMessage != null
                      ? Text(
                          state.errorMessage!,
                          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error),
                        )
                      : state.isSaving
                          ? Text('Menyimpan…', style: theme.textTheme.bodySmall)
                          : const SizedBox.shrink(),
                ),
              ),
              SizedBox(height: tokens.spacing.xl),
              PinKeypad(
                enabled: !state.isSaving && !state.isComplete,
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
}
