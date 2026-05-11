import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/theme.dart';
import '../../../data/database/database.dart';
import '../application/pocket_repository_provider.dart';
import 'pocket_adjust_sheet.dart';
import 'pocket_form_screen.dart';

class PocketsCard extends ConsumerWidget {
  const PocketsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final pocketsAsync = ref.watch(activePocketsProvider);

    return Card(
      child: Padding(
        padding: EdgeInsets.all(tokens.spacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.savings_outlined, color: theme.colorScheme.primary),
                SizedBox(width: tokens.spacing.sm),
                Expanded(child: Text('Kantong', style: theme.textTheme.titleMedium)),
                IconButton(
                  icon: const Icon(Icons.add),
                  tooltip: 'Tambah kantong',
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const PocketFormScreen()),
                  ),
                ),
              ],
            ),
            pocketsAsync.when(
              data: (pockets) {
                if (pockets.isEmpty) {
                  return Padding(
                    padding: EdgeInsets.symmetric(vertical: tokens.spacing.sm),
                    child: Text(
                      'Belum ada kantong. Tap "+" untuk bikin '
                      'alokasi (dana darurat, liburan, dll).',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  );
                }
                return SizedBox(
                  height: 130,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.only(top: tokens.spacing.sm),
                    itemCount: pockets.length,
                    separatorBuilder: (_, _) => SizedBox(width: tokens.spacing.sm),
                    itemBuilder: (context, i) => _PocketPill(pocket: pockets[i]),
                  ),
                );
              },
              loading: () => const Padding(
                padding: EdgeInsets.all(8),
                child: LinearProgressIndicator(),
              ),
              error: (e, _) => Text('Error: $e'),
            ),
          ],
        ),
      ),
    );
  }
}

class _PocketPill extends StatelessWidget {
  const _PocketPill({required this.pocket});
  final Pocket pocket;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final color = pocket.color != null ? Color(pocket.color!) : theme.colorScheme.primary;
    final hasTarget = pocket.targetAmount != null && pocket.targetAmount! > 0;
    final progress = hasTarget ? pocket.currentAmount / pocket.targetAmount! : 0.0;
    return InkWell(
      onTap: () => PocketAdjustSheet.show(context: context, pocket: pocket),
      borderRadius: BorderRadius.circular(tokens.shape.cardRadius),
      child: Container(
        width: 180,
        padding: EdgeInsets.all(tokens.spacing.md),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(tokens.shape.cardRadius),
          border: Border.all(color: color.withValues(alpha: 0.4)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(Icons.savings_outlined, color: color, size: 18),
                SizedBox(width: tokens.spacing.xs),
                Expanded(
                  child: Text(
                    pocket.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelLarge,
                  ),
                ),
              ],
            ),
            Text(
              _formatRupiah(pocket.currentAmount),
              style: theme.textTheme.titleMedium?.copyWith(color: color),
            ),
            if (hasTarget) ...[
              LinearProgressIndicator(
                value: progress.clamp(0, 1).toDouble(),
                color: color,
                backgroundColor: color.withValues(alpha: 0.18),
                minHeight: 4,
                borderRadius: BorderRadius.circular(2),
              ),
              Text(
                'Target ${_formatRupiah(pocket.targetAmount!)}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ] else
              Text(
                'Tap untuk +/−',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

String _formatRupiah(int cents) {
  final rupiah = cents ~/ 100;
  final s = rupiah.toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
    buf.write(s[i]);
  }
  return 'Rp $buf';
}
