import 'package:flutter/material.dart';

import '../../../app/theme/theme.dart';

class TransactionFilter {
  const TransactionFilter({
    this.start,
    this.end,
    this.type,
  });
  final DateTime? start;
  final DateTime? end;
  final String? type; // 'expense' / 'income' / 'transfer' / null=any

  TransactionFilter copyWith({
    DateTime? start,
    DateTime? end,
    Object? type = _sentinel,
  }) {
    return TransactionFilter(
      start: start ?? this.start,
      end: end ?? this.end,
      type: identical(type, _sentinel) ? this.type : type as String?,
    );
  }
}

const Object _sentinel = Object();

class FilterTransactionsSheet extends StatefulWidget {
  const FilterTransactionsSheet({super.key, this.initial});
  final TransactionFilter? initial;

  static Future<TransactionFilter?> show({
    required BuildContext context,
    TransactionFilter? initial,
  }) {
    return showModalBottomSheet<TransactionFilter>(
      context: context,
      isScrollControlled: true,
      builder: (_) => FilterTransactionsSheet(initial: initial),
    );
  }

  @override
  State<FilterTransactionsSheet> createState() => _FilterTransactionsSheetState();
}

class _FilterTransactionsSheetState extends State<FilterTransactionsSheet> {
  TransactionFilter _f = const TransactionFilter();

  @override
  void initState() {
    super.initState();
    _f = widget.initial ?? const TransactionFilter();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.all(tokens.spacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Filter transaksi', style: theme.textTheme.titleLarge),
            SizedBox(height: tokens.spacing.lg),
            Text('Tipe', style: theme.textTheme.titleMedium),
            SizedBox(height: tokens.spacing.sm),
            Wrap(
              spacing: tokens.spacing.sm,
              children: [
                _typeChip('Semua', null),
                _typeChip('Expense', 'expense'),
                _typeChip('Income', 'income'),
                _typeChip('Transfer', 'transfer'),
              ],
            ),
            SizedBox(height: tokens.spacing.lg),
            Text('Rentang tanggal', style: theme.textTheme.titleMedium),
            SizedBox(height: tokens.spacing.sm),
            Row(
              children: [
                Expanded(child: _dateField('Dari', _f.start, (d) => setState(() => _f = _f.copyWith(start: d)))),
                SizedBox(width: tokens.spacing.md),
                Expanded(child: _dateField('Sampai', _f.end, (d) => setState(() => _f = _f.copyWith(end: d)))),
              ],
            ),
            SizedBox(height: tokens.spacing.xl),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(const TransactionFilter()),
                    child: const Text('Reset'),
                  ),
                ),
                SizedBox(width: tokens.spacing.md),
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(_f),
                    child: const Text('Terapkan'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _typeChip(String label, String? value) {
    final selected = _f.type == value;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => setState(() => _f = _f.copyWith(type: value)),
    );
  }

  Widget _dateField(String label, DateTime? value, ValueChanged<DateTime> onChange) {
    return InkWell(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: value ?? DateTime.now(),
          firstDate: DateTime(2020),
          lastDate: DateTime.now().add(const Duration(days: 1)),
        );
        if (picked != null) onChange(picked);
      },
      child: InputDecorator(
        decoration: InputDecoration(labelText: label),
        child: Text(value == null ? 'Pilih…' : _formatDate(value)),
      ),
    );
  }
}

String _formatDate(DateTime d) {
  final m = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
  return '${d.day} ${m[d.month - 1]} ${d.year}';
}
