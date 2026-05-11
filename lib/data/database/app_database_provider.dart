import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'connection.dart';
import 'database.dart';

/// Until SQLCipher native libs land (deferred from Story 1.3), the PRAGMA key
/// is effectively a no-op. The fixture key keeps the code path exercised so
/// the upgrade is a 1-line swap to a PIN-derived key.
const _devFixtureKey = 'vinely-dev-fixture-key';

final databaseKeyProvider = StateProvider<String>((ref) => _devFixtureKey);

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final key = ref.watch(databaseKeyProvider);
  final db = AppDatabase(openVinelyConnection(encryptionKey: key));
  ref.onDispose(db.close);
  return db;
});
