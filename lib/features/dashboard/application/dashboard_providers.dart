import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/database/app_database_provider.dart';
import '../../transactions/application/transaction_repository_provider.dart';
import '../data/aggregation_service.dart';

final aggregationServiceProvider = Provider<AggregationService>((ref) {
  return AggregationService(ref.watch(appDatabaseProvider));
});

DateTime _monthStart(DateTime d) => DateTime.utc(d.year, d.month, 1);
DateTime _monthEnd(DateTime d) => DateTime.utc(
      d.month == 12 ? d.year + 1 : d.year,
      d.month == 12 ? 1 : d.month + 1,
      1,
    );

class MonthRange {
  const MonthRange(this.start, this.end);
  final DateTime start;
  final DateTime end;
}

final currentMonthRangeProvider = Provider<MonthRange>((ref) {
  final now = DateTime.now().toUtc();
  return MonthRange(_monthStart(now), _monthEnd(now));
});

final netWorthProvider = FutureProvider<int>((ref) {
  ref.watch(recentTransactionsProvider);
  return ref.watch(aggregationServiceProvider).netWorth();
});

final monthlyExpenseProvider = FutureProvider<int>((ref) {
  ref.watch(recentTransactionsProvider);
  final r = ref.watch(currentMonthRangeProvider);
  return ref.watch(aggregationServiceProvider).monthlyExpense(r.start, r.end);
});

final monthlyIncomeProvider = FutureProvider<int>((ref) {
  ref.watch(recentTransactionsProvider);
  final r = ref.watch(currentMonthRangeProvider);
  return ref.watch(aggregationServiceProvider).monthlyIncome(r.start, r.end);
});

final topCategoriesProvider = FutureProvider<List<CategoryTotal>>((ref) {
  ref.watch(recentTransactionsProvider);
  final r = ref.watch(currentMonthRangeProvider);
  return ref.watch(aggregationServiceProvider).topCategoriesByExpense(r.start, r.end);
});
