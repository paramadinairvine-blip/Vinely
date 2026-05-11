import 'package:drift/drift.dart' hide isNull;

import '../../../data/database/database.dart';

class CategoryTotal {
  const CategoryTotal({
    required this.categoryId,
    required this.categoryName,
    required this.totalCents,
    required this.txCount,
  });
  final int? categoryId;
  final String categoryName;
  final int totalCents;
  final int txCount;
}

class AggregationService {
  AggregationService(this._db);
  final AppDatabase _db;

  /// Net worth = sum over all active wallets of (initial + income − expense −
  /// transfer_out + transfer_in). Single SQL query for performance.
  Future<int> netWorth() async {
    final row = await _db.customSelect('''
SELECT
  COALESCE(SUM(w.initial_balance), 0) +
  COALESCE((SELECT SUM(amount) FROM transactions WHERE type = 'income'), 0) -
  COALESCE((SELECT SUM(amount) FROM transactions WHERE type = 'expense'), 0)
  AS net
FROM wallets w
WHERE w.is_active = 1
''').getSingle();
    return (row.data['net'] as int?) ?? 0;
  }

  Future<int> monthlyExpense(DateTime start, DateTime end) async {
    final row = await _db.customSelect(
      'SELECT COALESCE(SUM(amount), 0) AS total FROM transactions '
      "WHERE occurred_at >= ? AND occurred_at < ? AND type = 'expense'",
      variables: [Variable.withDateTime(start), Variable.withDateTime(end)],
    ).getSingle();
    return (row.data['total'] as int?) ?? 0;
  }

  Future<int> monthlyIncome(DateTime start, DateTime end) async {
    final row = await _db.customSelect(
      'SELECT COALESCE(SUM(amount), 0) AS total FROM transactions '
      "WHERE occurred_at >= ? AND occurred_at < ? AND type = 'income'",
      variables: [Variable.withDateTime(start), Variable.withDateTime(end)],
    ).getSingle();
    return (row.data['total'] as int?) ?? 0;
  }

  Future<List<CategoryTotal>> topCategoriesByExpense(
      DateTime start, DateTime end,
      {int limit = 5}) async {
    final rows = await _db.customSelect(
      '''
SELECT t.category_id AS category_id,
       COALESCE(c.name, '(tanpa kategori)') AS category_name,
       SUM(t.amount) AS total,
       COUNT(*) AS tx_count
FROM transactions t
LEFT JOIN categories c ON c.id = t.category_id
WHERE t.occurred_at >= ? AND t.occurred_at < ? AND t.type = 'expense'
GROUP BY t.category_id, c.name
ORDER BY total DESC
LIMIT ?
''',
      variables: [
        Variable.withDateTime(start),
        Variable.withDateTime(end),
        Variable.withInt(limit),
      ],
    ).get();
    return rows
        .map((r) => CategoryTotal(
              categoryId: r.data['category_id'] as int?,
              categoryName: r.data['category_name'] as String,
              totalCents: (r.data['total'] as int?) ?? 0,
              txCount: (r.data['tx_count'] as int?) ?? 0,
            ))
        .toList();
  }

  Future<List<Transaction>> transactionsForCategory({
    required int? categoryId,
    required DateTime start,
    required DateTime end,
  }) async {
    final query = _db.select(_db.transactions)
      ..where((t) =>
          t.occurredAt.isBetweenValues(start, end) &
          (categoryId == null
              ? t.categoryId.isNull()
              : t.categoryId.equals(categoryId)))
      ..orderBy([(t) => OrderingTerm.desc(t.occurredAt)]);
    return query.get();
  }
}
