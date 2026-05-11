import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/theme.dart';
import '../../../data/database/database.dart';
import '../application/pocket_repository_provider.dart';
import 'pocket_form_screen.dart';

class PocketListScreen extends ConsumerWidget {
  const PocketListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final pocketsAsync = ref.watch(activePocketsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Kantong')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const PocketFormScreen()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
      body: pocketsAsync.when(
        data: (pockets) {
          if (pockets.isEmpty) {
            return Center(
              child: Padding(
                padding: EdgeInsets.all(tokens.spacing.xl),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.savings_outlined, size: 56, color: theme.colorScheme.outline),
                    SizedBox(height: tokens.spacing.md),
                    Text('Belum ada kantong.', style: theme.textTheme.titleMedium),
                    SizedBox(height: tokens.spacing.xs),
                    Text(
                      'Kantong = alokasi virtual untuk goal '
                      '(dana darurat, liburan, dll). Tidak memotong saldo wallet.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }
          return ListView.separated(
            padding: EdgeInsets.all(tokens.spacing.lg),
            itemCount: pockets.length,
            separatorBuilder: (_, _) => SizedBox(height: tokens.spacing.sm),
            itemBuilder: (context, i) => _PocketRow(pocket: pockets[i]),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}

class _PocketRow extends StatelessWidget {
  const _PocketRow({required this.pocket});
  final Pocket pocket;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final color = pocket.color != null ? Color(pocket.color!) : theme.colorScheme.primary;
    final hasTarget = pocket.targetAmount != null && pocket.targetAmount! > 0;
    final progress = hasTarget ? pocket.currentAmount / pocket.targetAmount! : 0.0;
    return Material(
      color: theme.colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(tokens.shape.cardRadius),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(tokens.shape.cardRadius),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => PocketFormScreen(existing: pocket)),
        ),
        child: Padding(
          padding: EdgeInsets.all(tokens.spacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(tokens.shape.buttonRadius),
                    ),
                    child: Icon(Icons.savings_outlined, color: color),
                  ),
                  SizedBox(width: tokens.spacing.md),
                  Expanded(
                    child: Text(pocket.name, style: theme.textTheme.titleMedium),
                  ),
                  Text(
                    _formatRupiah(pocket.currentAmount),
                    style: theme.textTheme.titleMedium,
                  ),
                ],
              ),
              if (hasTarget) ...[
                SizedBox(height: tokens.spacing.sm),
                LinearProgressIndicator(
                  value: progress.clamp(0, 1).toDouble(),
                  color: color,
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(3),
                ),
                SizedBox(height: tokens.spacing.xs),
                Text(
                  'Target ${_formatRupiah(pocket.targetAmount!)} · ${(progress * 100).toStringAsFixed(0)}%',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              if ((pocket.notes ?? '').isNotEmpty) ...[
                SizedBox(height: tokens.spacing.xs),
                Text(
                  pocket.notes!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ],
          ),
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
