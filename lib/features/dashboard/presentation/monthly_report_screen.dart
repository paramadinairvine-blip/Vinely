import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/theme.dart';
import '../../../data/database/database.dart';
import '../application/dashboard_providers.dart';
import '../data/aggregation_service.dart';
import 'widgets/net_worth_hero.dart';
import 'widgets/top_categories_card.dart';

class MonthlyReportScreen extends ConsumerWidget {
  const MonthlyReportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    return Scaffold(
      appBar: AppBar(title: const Text('Laporan bulanan')),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.all(tokens.spacing.lg),
          children: [
            const NetWorthHero(),
            SizedBox(height: tokens.spacing.lg),
            const TopCategoriesCard(),
          ],
        ),
      ),
    );
  }
}

class CategoryDrilldownScreen extends ConsumerWidget {
  const CategoryDrilldownScreen({super.key, required this.category});

  final CategoryTotal category;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final range = ref.watch(currentMonthRangeProvider);
    final service = ref.watch(aggregationServiceProvider);
    return Scaffold(
      appBar: AppBar(title: Text(category.categoryName)),
      body: FutureBuilder<List<Transaction>>(
        future: service.transactionsForCategory(
          categoryId: category.categoryId,
          start: range.start,
          end: range.end,
        ),
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final list = snap.data!;
          if (list.isEmpty) {
            return Center(
              child: Text('Tidak ada transaksi bulan ini.', style: theme.textTheme.bodyMedium),
            );
          }
          return ListView.separated(
            padding: EdgeInsets.all(tokens.spacing.lg),
            itemCount: list.length,
            separatorBuilder: (_, _) => const Divider(height: 8),
            itemBuilder: (context, i) {
              final t = list[i];
              return ListTile(
                leading: const Icon(Icons.north_east),
                title: Text(t.merchant ?? '(tanpa merchant)'),
                subtitle: Text(_formatDate(t.occurredAt)),
                trailing: Text(_formatRupiah(t.amount)),
              );
            },
          );
        },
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

String _formatDate(DateTime d) {
  final m = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
  return '${d.day} ${m[d.month - 1]} ${d.year}';
}
