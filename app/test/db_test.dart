import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hisaab/db/database.dart';
import 'package:hisaab/db/repo.dart';

HisaabDb memDb() => HisaabDb(NativeDatabase.memory());

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late Directory tmp;
  setUp(() => tmp = Directory.systemTemp.createTempSync('hisaab'));
  tearDown(() => tmp.deleteSync(recursive: true));

  test(
    'every class and a loan can be added; net worth = assets - loans',
    () async {
      final db = memDb();
      final repo = HisaabRepo(db);
      var v = 100000;
      for (final k in AddKind.values) {
        await repo.addAsset(kind: k, name: k.label, value: v);
        v += 100000;
      }
      await repo.addLoan(name: 'Car', outstanding: 250000, emiPaise: 12000);
      final w = await repo.currentWorth(DateTime(2026, 12, 22));
      expect(AddKind.values.length, 10);
      expect(w.byClass.keys.toSet(), AddKind.values.map((k) => k.cls).toSet());
      expect(w.assets, 5500000); // 1..10 lakh-paise steps: 100000*(1+..+10)
      expect(w.liabilities, 250000);
      expect(w.net, 5250000);
      await db.close();
    },
  );

  test('first open of a month writes one snapshot; trend shows it', () async {
    final db = memDb();
    final repo = HisaabRepo(db);
    await repo.addAsset(kind: AddKind.cash, name: 'Bank', value: 500000);
    expect(await repo.ensureMonthlySnapshot(DateTime(2026, 11, 3)), isTrue);
    await repo.addAsset(kind: AddKind.gold, name: 'Gold', value: 300000);
    expect(await repo.ensureMonthlySnapshot(DateTime(2026, 11, 20)), isFalse);
    final h = await repo.home(DateTime(2026, 12, 1));
    expect([for (final p in h.trend) p.month], ['2026-11', '2026-12']);
    expect(h.trend.first.net, 500000);
    expect(h.trend.last.net, 800000);
    expect(await db.select(db.snapshots).get(), hasLength(2));
    await db.close();
  });

  test('raw DB file cannot be opened without the key', () async {
    final f = File('${tmp.path}/enc.db');
    final key = generateKeyHex();
    final db = HisaabDb(encryptedExecutor(f, key));
    await HisaabRepo(db)
        .addAsset(kind: AddKind.cash, name: 'Secret bank', value: 123456);
    await db.close();

    expect(f.existsSync(), isTrue);
    expect(opensWithoutKey(f), isFalse);
    expect(
      String.fromCharCodes(f.readAsBytesSync()).contains('Secret bank'),
      isFalse,
    );

    final wrong = HisaabDb(encryptedExecutor(f, generateKeyHex()));
    await expectLater(wrong.select(wrong.members).get(), throwsA(anything));

    final right = HisaabDb(encryptedExecutor(f, key));
    expect(
      (await right.select(right.instruments).get()).single.name,
      'Secret bank',
    );
    await right.close();
  });
}
