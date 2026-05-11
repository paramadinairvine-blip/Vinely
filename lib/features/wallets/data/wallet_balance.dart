import 'package:drift/drift.dart' hide isNull;

import '../../../data/database/database.dart';

class WalletBalanceCalculator {
  WalletBalanceCalculator(this._db);
  final AppDatabase _db;

  Future<int> compute(int walletId) async {
    final row = await _db.customSelect(
      '''
SELECT
  (SELECT initial_balance FROM wallets WHERE id = ?1) +
  COALESCE((SELECT SUM(amount) FROM transactions WHERE wallet_id = ?1 AND type = 'income'), 0) -
  COALESCE((SELECT SUM(amount) FROM transactions WHERE wallet_id = ?1 AND type = 'expense'), 0) -
  COALESCE((SELECT SUM(amount) FROM transactions WHERE wallet_id = ?1 AND type = 'transfer'), 0) +
  COALESCE((SELECT SUM(amount) FROM transactions WHERE counterpart_wallet_id = ?1 AND type = 'transfer'), 0)
  AS balance
''',
      variables: [Variable.withInt(walletId)],
    ).getSingle();
    return (row.data['balance'] as int?) ?? 0;
  }

  /// Sum of expense for this wallet within [start, end).
  Future<int> sumExpenseSince(int walletId, DateTime start) async {
    final row = await _db.customSelect(
      'SELECT COALESCE(SUM(amount), 0) AS total FROM transactions '
      "WHERE wallet_id = ? AND type = 'expense' AND occurred_at >= ?",
      variables: [Variable.withInt(walletId), Variable.withDateTime(start)],
    ).getSingle();
    return (row.data['total'] as int?) ?? 0;
  }
}
