import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/theme.dart';
import '../application/capture_controller.dart';
import '../domain/parsed_transaction.dart';
import 'capture_confirm_sheet.dart';

class CaptureTextbox extends ConsumerStatefulWidget {
  const CaptureTextbox({super.key});

  @override
  ConsumerState<CaptureTextbox> createState() => _CaptureTextboxState();
}

class _CaptureTextboxState extends ConsumerState<CaptureTextbox> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final captureState = ref.watch(captureControllerProvider);
    final controller = ref.read(captureControllerProvider.notifier);
    final parsed = captureState.parsed;

    return Card(
      child: Padding(
        padding: EdgeInsets.all(tokens.spacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _controller,
              focusNode: _focusNode,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(
                hintText: 'Catat transaksi… (mis. "kopi 25rb")',
                prefixIcon: const Icon(Icons.edit_note_outlined),
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  tooltip: 'Lump-sum (input manual)',
                  icon: const Icon(Icons.add_card_outlined),
                  onPressed: _openLumpSum,
                ),
              ),
              onChanged: controller.update,
              onSubmitted: (_) => _maybeOpenConfirm(),
            ),
            if (parsed != null && parsed.hasAmount) ...[
              SizedBox(height: tokens.spacing.md),
              Wrap(
                spacing: tokens.spacing.sm,
                runSpacing: tokens.spacing.sm,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  _CapturePreviewChip(
                    icon: parsed.type == 'income'
                        ? Icons.south_west
                        : parsed.type == 'transfer'
                            ? Icons.swap_horiz
                            : Icons.north_east,
                    label: _formatRupiah(parsed.amountCents ?? 0),
                    accent: parsed.type == 'income'
                        ? tokens.semanticColors.income
                        : parsed.type == 'transfer'
                            ? tokens.semanticColors.transfer
                            : tokens.semanticColors.expense,
                  ),
                  if (parsed.categoryHint != null)
                    _CapturePreviewChip(
                      icon: Icons.category_outlined,
                      label: parsed.categoryHint!,
                      accent: theme.colorScheme.primary,
                    ),
                  if (parsed.merchant != null && parsed.merchant!.isNotEmpty)
                    _CapturePreviewChip(
                      icon: Icons.storefront_outlined,
                      label: parsed.merchant!,
                      accent: theme.colorScheme.tertiary,
                    ),
                  FilledButton.icon(
                    onPressed: _maybeOpenConfirm,
                    icon: const Icon(Icons.check),
                    label: const Text('Simpan'),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _maybeOpenConfirm() async {
    final captureState = ref.read(captureControllerProvider);
    final parsed = captureState.parsed;
    if (parsed == null || !parsed.hasAmount) return;
    final saved = await CaptureConfirmSheet.show(context: context, parsed: parsed);
    if (saved == true) {
      _controller.clear();
      ref.read(captureControllerProvider.notifier).clear();
    }
  }

  Future<void> _openLumpSum() async {
    const placeholder = ParsedTransaction(
      rawInput: 'lump-sum',
      type: 'expense',
      amountCents: 0,
      merchant: 'lump sum',
    );
    await CaptureConfirmSheet.show(context: context, parsed: placeholder);
  }
}

class _CapturePreviewChip extends StatelessWidget {
  const _CapturePreviewChip({
    required this.icon,
    required this.label,
    required this.accent,
  });

  final IconData icon;
  final String label;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: tokens.spacing.md,
        vertical: tokens.spacing.xs,
      ),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(tokens.shape.buttonRadius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: accent),
          SizedBox(width: tokens.spacing.xs),
          Text(label, style: theme.textTheme.labelMedium?.copyWith(color: accent)),
        ],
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
