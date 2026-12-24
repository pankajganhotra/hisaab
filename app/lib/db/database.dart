import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

import 'tables.dart';

part 'database.g.dart';

@DriftDatabase(
  tables: [
    Members,
    Accounts,
    Instruments,
    Holdings,
    Prices,
    Liabilities,
    Recurrings,
    Snapshots,
    CasStatements,
  ],
)
class HisaabDb extends _$HisaabDb {
  HisaabDb(super.e);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from < 2) await m.createTable(casStatements);
    },
  );
}

/// Opens [file] as a SQLCipher database. Throws if the key is wrong or the
/// binary is plain SQLite (which would silently store data unencrypted).
QueryExecutor encryptedExecutor(File file, String hexKey) => NativeDatabase(
  file,
  setup: (raw) {
    if (raw.select('pragma cipher_version').isEmpty) {
      throw StateError(
        'SQLCipher is not loaded; refusing to open an unencrypted database',
      );
    }
    raw.execute("pragma key = \"x'$hexKey'\"");
    raw.select(
      'select count(*) from sqlite_master',
    ); // fails here on a wrong key
  },
);

/// Probe used by tests: true when [file] opens and reads without any key.
bool opensWithoutKey(File file) {
  try {
    final db = sqlite3.open(file.path, mode: OpenMode.readOnly);
    try {
      db.select('select count(*) from sqlite_master');
      return true;
    } finally {
      db.close();
    }
  } on SqliteException {
    return false;
  }
}

String generateKeyHex([Random? rng]) {
  final r = rng ?? Random.secure();
  return List.generate(
    32,
    (_) => r.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ).join();
}

/// Key lives only in Android Keystore (via flutter_secure_storage).
class KeyStore {
  KeyStore([FlutterSecureStorage? s]) : _s = s ?? const FlutterSecureStorage();
  final FlutterSecureStorage _s;
  static const _k = 'db_key_v1';

  Future<String> getOrCreate() async {
    final have = await _s.read(key: _k);
    if (have != null) return have;
    final k = generateKeyHex();
    await _s.write(key: _k, value: k);
    return k;
  }
}

Future<HisaabDb> openAppDb([KeyStore? keys]) async {
  final dir = await getApplicationSupportDirectory();
  final key = await (keys ?? KeyStore()).getOrCreate();
  return HisaabDb(encryptedExecutor(File(p.join(dir.path, 'hisaab.db')), key));
}
