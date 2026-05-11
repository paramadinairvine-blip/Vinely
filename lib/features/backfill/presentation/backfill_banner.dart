import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/theme.dart';
import '../../lock/application/app_lock_state.dart';
import '../application/gap_detection.dart';
import 'backfill_screen.dart';

class BackfillBanner extends ConsumerWidget {
  const BackfillBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final asyncBanner = ref.watch(shouldShowBackfillBannerProvider);
    return asyncBanner.maybeWhen(
      data: (gap) {
        if (gap == null) return const SizedBox.shrink();
        return Container(
          margin: EdgeInsets.only(bottom: tokens.spacing.md),
          padding: EdgeInsets.all(tokens.spacing.lg),
          decoration: BoxDecoration(
            color: tokens.semanticColors.warning.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(tokens.shape.cardRadius),
            border: Border.all(color: tokens.semanticColors.warning.withValues(alpha: 0.5)),
          ),
          child: Row(
            children: [
              Icon(Icons.history_toggle_off_outlined, color: tokens.semanticColors.warning),
              SizedBox(width: tokens.spacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ada ${gap.dayCount} hari belum tercatat.',
                      style: theme.textTheme.titleSmall,
                    ),
                    Text(
                      'Mau bantu rekonsiliasi sekarang?',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () async {
                  final prefs = await ref.read(sharedPreferencesProvider.future);
                  await dismissBackfillBanner(prefs);
                  ref.invalidate(shouldShowBackfillBannerProvider);
                },
                child: const Text('Nanti'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => BackfillScreen(gap: gap)),
                ),
                child: const Text('Bantu'),
              ),
            ],
          ),
        );
      },
      orElse: () => const SizedBox.shrink(),
    );
  }
}
