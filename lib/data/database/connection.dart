import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

const _vinelyDbFileName = 'vinely.db';

/// Placeholder for SQLCipher native-lib override.
///
/// Story 1.3 ships the schema and `PRAGMA key` code path. Real SQLCipher
/// native libs are deferred to Story 1.4 (PIN setup) because the current
/// `sqlite3` 2.9.4 + `*_flutter_libs` 0.6/0.7 +eol packages no longer ship
/// native code (they are transitional stubs since sqlite3 3.x is the
/// successor). Story 1.4 will upgrade to sqlite3 3.x and wire a cipher-
/// enabled native lib.
///
/// Until then, `PRAGMA key` is executed but is a no-op when the bundled
/// SQLite does not have the cipher extension compiled in. The schema and
/// queries still work — only at-rest encryption is dormant.
void setupSqlCipherOverride() {
  // Intentionally no-op until Story 1.4 wires a cipher-capable native lib.
}

/// Opens the on-disk Vinely database. [encryptionKey] is applied via
/// `PRAGMA key` and `PRAGMA foreign_keys = ON` is enabled.
QueryExecutor openVinelyConnection({
  required String encryptionKey,
  String fileName = _vinelyDbFileName,
}) {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, fileName));
    return NativeDatabase.createInBackground(
      file,
      setup: (rawDb) {
        final escaped = _escapePragmaKey(encryptionKey);
        rawDb.execute("PRAGMA key = '$escaped';");
        rawDb.execute('PRAGMA foreign_keys = ON;');
      },
    );
  });
}

String _escapePragmaKey(String raw) => raw.replaceAll("'", "''");
