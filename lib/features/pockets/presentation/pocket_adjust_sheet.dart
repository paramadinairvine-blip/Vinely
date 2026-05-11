import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/theme.dart';
import '../../../data/database/database.dart';
import '../../wallets/application/wallet_wizard_controller.dart' show parseRupiahToCents;
import '../application/pocket_repository_provider.dart';

class PocketAdjustSheet extends ConsumerStatefulWidget {
  const PocketAdjustSheet({super.key, required this.pocket});
  final Pocket pocket;

  static Future<void> show({required BuildContext context, required Pocket pocket}) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => PocketAdjustSheet(pocket: pocket),
    );
  }

  @override
  ConsumerState<PocketAdjustSheet> createState() => _PocketAdjustSheetState();
}

class _PocketAdjustSheetState extends ConsumerState<PocketAdjustSheet> {
  final _amountController = TextEditingController();
  bool _isAdd = true;

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final p = widget.pocket;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Padding(
        padding: EdgeInsets.all(tokens.spacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            SizedBox(height: tokens.spacing.md),
            Text(p.name, style: theme.textTheme.titleLarge),
            SizedBox(height: tokens.spacing.xs),
            Text(
              'Saldo saat ini: ${_formatRupiah(p.currentAmount)}'
              '${p.targetAmount != null ? " / target ${_formatRupiah(p.targetAmount!)}" : ""}',
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            SizedBox(height: tokens.spacing.lg),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: true, label: Text('+ Tambah'), icon: Icon(Icons.add)),
                ButtonSegment(value: false, label: Text('− Kurang'), icon: Icon(Icons.remove)),
              ],
              selected: {_isAdd},
              onSelectionChanged: (s) => setState(() => _isAdd = s.first),
            ),
            SizedBox(height: tokens.spacing.md),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              autofocus: true,
              decoration: const InputDecoration(labelText: 'Jumlah', prefixText: 'Rp '),
            ),
            SizedBox(height: tokens.spacing.lg),
            FilledButton(onPressed: _apply, child: const Text('Terapkan')),
            SizedBox(height: tokens.spacing.md),
          ],
        ),
      ),
    );
  }

  Future<void> _apply() async {
    final cents = parseRupiahToCents(_amountController.text);
    if (cents <= 0) return;
    final delta = _isAdd ? cents : -cents;
    await ref.read(pocketRepositoryProvider).adjust(widget.pocket.id, delta);
    if (!mounted) return;
    Navigator.of(context).pop();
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
