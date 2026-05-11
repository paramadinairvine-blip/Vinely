import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vinely/data/database/database.dart';

void main() {
  test('100 transactions monthly total query <100ms (NFR-PER-7 sample)', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    final base = DateTime.utc(2026, 5, 1);
    final walletId = await db.into(db.wallets).insert(
          WalletsCompanion.insert(
            name: 'Dompet',
            type: 'cash',
            initialBalance: 5000000,
            createdAt: base,
            updatedAt: base,
          ),
        );

    final categoryId = await db.into(db.categories).insert(
          CategoriesCompanion.insert(name: 'Makan', createdAt: base, updatedAt: base),
        );

    await db.batch((batch) {
      for (var i = 0; i < 100; i++) {
        batch.insert(
          db.transactions,
          TransactionsCompanion.insert(
            type: 'expense',
            amount: 10000 + i * 137,
            walletId: walletId,
            occurredAt: base.add(Duration(days: i % 28, hours: i % 24)),
            createdAt: base,
            updatedAt: base,
            categoryId: Value(categoryId),
          ),
        );
      }
    });

    final monthStart = DateTime.utc(2026, 5, 1);
    final monthEnd = DateTime.utc(2026, 6, 1);

    final stopwatch = Stopwatch()..start();
    final result = await db.customSelect(
      'SELECT COALESCE(SUM(amount), 0) AS total FROM transactions '
      'WHERE occurred_at >= ? AND occurred_at < ? AND type = ?',
      variables: [
        Variable.withDateTime(monthStart),
        Variable.withDateTime(monthEnd),
        Variable.withString('expense'),
      ],
    ).getSingle();
    stopwatch.stop();

    final total = result.data['total'] as int;
    expect(total, greaterThan(0));
    expect(
      stopwatch.elapsedMilliseconds,
      lessThan(100),
      reason: 'NFR-PER-7: monthly total query must complete in <100ms with indexes',
    );
  });
}
