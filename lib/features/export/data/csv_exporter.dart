import 'package:csv/csv.dart' as csv_pkg;
import 'package:drift/drift.dart' hide isNull;

import '../../../data/database/database.dart';

class CsvExporter {
  CsvExporter(this._db);
  final AppDatabase _db;

  /// Returns CSV text in the standard format used by spreadsheet apps in
  /// Indonesia: comma delimiter, ISO dates, Rupiah as integer (no decimals).
  Future<String> exportAll() async {
    final txs = await (_db.select(_db.transactions)
          ..orderBy([(t) => OrderingTerm.asc(t.occurredAt)]))
        .get();
    final walletsList = await (_db.select(_db.wallets)).get();
    final categoriesList = await (_db.select(_db.categories)).get();
    final walletById = {for (final w in walletsList) w.id: w};
    final categoryById = {for (final c in categoriesList) c.id: c};

    final rows = <List<dynamic>>[
      [
        'date_iso',
        'type',
        'amount_idr',
        'wallet',
        'counterpart_wallet',
        'category',
        'merchant',
        'note',
        'source',
      ],
      for (final t in txs)
        [
          _isoDate(t.occurredAt),
          t.type,
          t.amount ~/ 100,
          walletById[t.walletId]?.name ?? '',
          t.counterpartWalletId == null
              ? ''
              : walletById[t.counterpartWalletId]?.name ?? '',
          t.categoryId == null
              ? ''
              : categoryById[t.categoryId]?.name ?? '',
          t.merchant ?? '',
          (t.note ?? '').replaceAll('\n', ' / '),
          t.source,
        ],
    ];
    return csv_pkg.csv.encode(rows);
  }
}

String _isoDate(DateTime d) {
  final m = d.month.toString().padLeft(2, '0');
  final day = d.day.toString().padLeft(2, '0');
  return '${d.year}-$m-$day';
}
