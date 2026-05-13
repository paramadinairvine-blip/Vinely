import 'package:drift/drift.dart' hide isNull;

import '../../../data/database/database.dart';

class NewTransaction {
  const NewTransaction({
    required this.type,
    required this.amountCents,
    required this.walletId,
    required this.occurredAt,
    this.categoryId,
    this.counterpartWalletId,
    this.merchant,
    this.note,
    this.source = 'manual',
    this.receiptPath,
  });

  final String type;
  final int amountCents;
  final int walletId;
  final DateTime occurredAt;
  final int? categoryId;
  final int? counterpartWalletId;
  final String? merchant;
  final String? note;
  final String source;
  final String? receiptPath;
}

class TransactionRepository {
  TransactionRepository(this._db);

  final AppDatabase _db;

  Future<int> add(NewTransaction tx) async {
    final now = DateTime.now().toUtc();
    return _db.into(_db.transactions).insert(
          TransactionsCompanion.insert(
            type: tx.type,
            amount: tx.amountCents,
            walletId: tx.walletId,
            occurredAt: tx.occurredAt,
            createdAt: now,
            updatedAt: now,
            categoryId: Value(tx.categoryId),
            counterpartWalletId: Value(tx.counterpartWalletId),
            merchant: Value(tx.merchant),
            note: Value(tx.note),
            source: Value(tx.source),
            receiptPath: Value(tx.receiptPath),
          ),
        );
  }

  Future<bool> deleteById(int id) async {
    final affected = await (_db.delete(_db.transactions)..where((t) => t.id.equals(id))).go();
    return affected > 0;
  }

  Future<bool> updateById(int id, TransactionsCompanion patch) async {
    final affected = await (_db.update(_db.transactions)..where((t) => t.id.equals(id))).write(
      patch.copyWith(updatedAt: Value(DateTime.now().toUtc())),
    );
    return affected > 0;
  }

  Future<Transaction?> findById(int id) {
    return (_db.select(_db.transactions)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  Stream<List<Transaction>> watchRecent({int limit = 20}) {
    return (_db.select(_db.transactions)
          ..orderBy([(t) => OrderingTerm.desc(t.occurredAt)])
          ..limit(limit))
        .watch();
  }

  /// Latest N transactions for the suggestion engine — wider window than
  /// the dashboard feed because the engine needs a meaningful sample size.
  Stream<List<Transaction>> watchHistoryForSuggestions({int limit = 500}) {
    return (_db.select(_db.transactions)
          ..orderBy([(t) => OrderingTerm.desc(t.occurredAt)])
          ..limit(limit))
        .watch();
  }

  Future<int> sumExpenseInRange(DateTime start, DateTime end) async {
    final row = await _db.customSelect(
      'SELECT COALESCE(SUM(amount), 0) AS total FROM transactions '
      'WHERE occurred_at >= ? AND occurred_at < ? AND type = ?',
      variables: [
        Variable.withDateTime(start),
        Variable.withDateTime(end),
        Variable.withString('expense'),
      ],
    ).getSingle();
    return (row.data['total'] as int?) ?? 0;
  }

  Future<int> sumIncomeInRange(DateTime start, DateTime end) async {
    final row = await _db.customSelect(
      'SELECT COALESCE(SUM(amount), 0) AS total FROM transactions '
      'WHERE occurred_at >= ? AND occurred_at < ? AND type = ?',
      variables: [
        Variable.withDateTime(start),
        Variable.withDateTime(end),
        Variable.withString('income'),
      ],
    ).getSingle();
    return (row.data['total'] as int?) ?? 0;
  }
}
