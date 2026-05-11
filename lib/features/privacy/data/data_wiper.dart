import 'dart:io';

import 'package:drift/drift.dart' show Constant;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../data/database/database.dart';

class DataWiper {
  DataWiper(this._db, this._prefs);
  final AppDatabase _db;
  final SharedPreferences _prefs;

  /// "Delete my data" path (UU PDP compliance):
  /// 1. Drop every row from every Vinely table.
  /// 2. Close + delete the DB file from app documents.
  /// 3. Clear all `vinely.*` keys from shared_preferences.
  Future<void> wipeAll() async {
    // 1. Truncate tables (preserves schema for fresh start).
    await _db.batch((b) {
      b.deleteWhere(_db.transactionTags, (t) => const Constant(true));
      b.deleteWhere(_db.transactions, (t) => const Constant(true));
      b.deleteWhere(_db.tags, (t) => const Constant(true));
      b.deleteWhere(_db.categories, (t) => const Constant(true));
      b.deleteWhere(_db.wallets, (t) => const Constant(true));
      b.deleteWhere(_db.settings, (t) => const Constant(true));
    });

    // 2. Delete on-disk file (best effort — silently swallows IO errors so
    //    the wipe doesn't half-fail on permission quirks).
    try {
      await _db.close();
      final dir = await getApplicationDocumentsDirectory();
      final file = File(p.join(dir.path, 'vinely.db'));
      if (await file.exists()) await file.delete();
    } catch (_) {
      // ignore — table truncation above already prevents read-back.
    }

    // 3. Clear vinely.* prefs.
    final keys = _prefs.getKeys().where((k) => k.startsWith('vinely.')).toList();
    for (final k in keys) {
      await _prefs.remove(k);
    }
  }
}
