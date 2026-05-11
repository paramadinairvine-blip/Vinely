import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/theme.dart';
import '../../lock/application/app_lock_state.dart';
import '../application/gap_detection.dart';

class BackfillScreen extends ConsumerWidget {
  const BackfillScreen({super.key, required this.gap});
  final GapInfo gap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    return Scaffold(
      appBar: AppBar(title: const Text('Rekonsiliasi')),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(tokens.spacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Periode: ${_formatDate(gap.startDate)} – ${_formatDate(gap.endDate)} (${gap.dayCount} hari)',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              SizedBox(height: tokens.spacing.xl),
              Text(
                'Pilih cara yang paling mudah:',
                style: theme.textTheme.titleMedium,
              ),
              SizedBox(height: tokens.spacing.md),
              _OptionCard(
                icon: Icons.photo_library_outlined,
                title: 'Foto struk bulk',
                subtitle: 'Upload beberapa struk sekaligus (Phase 2 — OCR)',
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text('Bulk OCR akan tersedia di Phase 2.'),
                  ));
                },
              ),
              SizedBox(height: tokens.spacing.sm),
              _OptionCard(
                icon: Icons.add_card_outlined,
                title: 'Catat lump-sum',
                subtitle: 'Satu jumlah untuk rentang ini',
                onTap: () {
                  // Navigates back; user opens CaptureTextbox lump-sum button on Home.
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text('Buka kotak "Catat transaksi" di home; tap ikon kartu untuk lump-sum.'),
                  ));
                },
              ),
              SizedBox(height: tokens.spacing.sm),
              _OptionCard(
                icon: Icons.check_circle_outline,
                title: 'Tandai tidak tercatat',
                subtitle: 'Tutup gap tanpa input; tetap bisa diisi nanti',
                onTap: () => _markUntracked(context, ref),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _markUntracked(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tandai tidak tercatat?'),
        content: Text(
          'Hari ${_formatDate(gap.startDate)} sampai ${_formatDate(gap.endDate)} akan '
          'ditandai tidak tercatat. Tetap bisa diisi nanti.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('OK')),
        ],
      ),
    );
    if (ok != true) return;
    final prefs = await ref.read(sharedPreferencesProvider.future);
    await acknowledgeGap(prefs, gap);
    ref.invalidate(shouldShowBackfillBannerProvider);
    if (!context.mounted) return;
    Navigator.of(context).pop();
  }
}

class _OptionCard extends StatelessWidget {
  const _OptionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    return Material(
      color: theme.colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(tokens.shape.cardRadius),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(tokens.shape.cardRadius),
        child: Padding(
          padding: EdgeInsets.all(tokens.spacing.lg),
          child: Row(
            children: [
              Icon(icon, color: theme.colorScheme.primary),
              SizedBox(width: tokens.spacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: theme.textTheme.titleMedium),
                    SizedBox(height: tokens.spacing.xs),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: theme.colorScheme.outline),
            ],
          ),
        ),
      ),
    );
  }
}

String _formatDate(DateTime d) {
  final m = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
  return '${d.day} ${m[d.month - 1]} ${d.year}';
}
