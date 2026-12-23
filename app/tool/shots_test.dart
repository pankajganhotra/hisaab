// Screenshots of the real Home at 390 dp: light, dark, 200% text.
// Run: flutter test tool/shots_test.dart --update-goldens
// Output: tool/shots/<name>.png. Seed = the TVC-150 design mock figures.
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hisaab/db/database.dart';
import 'package:hisaab/db/repo.dart';
import 'package:hisaab/ui/home_screen.dart';
import 'package:hisaab/ui/theme.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _font(String family, List<String> files) async {
  final l = FontLoader(family);
  for (final f in files) {
    l.addFont(Future.value(ByteData.sublistView(File(f).readAsBytesSync())));
  }
  await l.load();
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final today = DateTime(2026, 12, 22);
  final sdk = Platform.environment['FLUTTER_ROOT'] ?? '/home/user/sdk/flutter';
  final mf = '$sdk/bin/cache/artifacts/material_fonts';

  setUpAll(() async {
    await _font('Roboto', [
      '$mf/Roboto-Regular.ttf',
      '$mf/Roboto-Medium.ttf',
      '$mf/Roboto-Bold.ttf',
    ]);
    await _font('MaterialIcons', ['$mf/MaterialIcons-Regular.otf']);
  });

  Future<HisaabRepo> seed(WidgetTester t) async {
    final repo = HisaabRepo(HisaabDb(NativeDatabase.memory()));
    await t.runAsync(() async {
      const r = 100; // rupees to paise
      await repo.addAsset(kind: AddKind.mf, name: 'Funds', value: 4182640 * r);
      await repo.addAsset(
        kind: AddKind.property,
        name: 'Flat, Pune',
        value: 4000000 * r,
      );
      await repo.addAsset(kind: AddKind.epf, name: 'EPF', value: 1890200 * r);
      await repo.addAsset(
        kind: AddKind.stock,
        name: 'CDSL',
        value: 1246300 * r,
      );
      await repo.addAsset(kind: AddKind.fd, name: 'FDs', value: 640000 * r);
      await repo.addAsset(kind: AddKind.gold, name: 'Gold', value: 327290 * r);
      await repo.addAsset(kind: AddKind.cash, name: 'Bank', value: 200000 * r);
      await repo.addLoan(name: 'Home loan', outstanding: 3410000 * r);
      await repo.addLoan(name: 'Car loan', outstanding: 410000 * r);
      final db = repo.db;
      final member = (await db.select(db.members).get()).first.id;
      const worth = [
        7612,
        7680,
        7655,
        7790,
        7861,
        7940,
        8012,
        8105,
        8170,
        8236,
        8524,
      ];
      for (var m = 1; m <= 11; m++) {
        await db
            .into(db.snapshots)
            .insert(
              SnapshotsCompanion.insert(
                month: '2026-${'$m'.padLeft(2, '0')}',
                memberId: member,
                assetsPaise: (worth[m - 1] * 1000 + 3820000) * r,
                liabilitiesPaise: 3820000 * r,
                byClassJson: '{}',
              ),
            );
      }
    });
    return repo;
  }

  for (final (name, dark, scale) in [
    ('before-light-home', false, 1.0),
    ('before-dark-home', true, 1.0),
    ('before-light-home-200', false, 2.0),
  ]) {
    testWidgets(name, (t) async {
      final repo = await seed(t);
      debugDisableShadows = false;
      await t.binding.setSurfaceSize(const Size(390, 844));
      t.view.devicePixelRatio = 2;
      await t.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: hisaabTheme(Brightness.light),
          darkTheme: hisaabTheme(Brightness.dark),
          themeMode: dark ? ThemeMode.dark : ThemeMode.light,
          builder: (c, w) => MediaQuery(
            data: MediaQuery.of(c)
                .copyWith(textScaler: TextScaler.linear(scale)),
            child: w!,
          ),
          home: HomeScreen(repo: repo, today: today),
        ),
      );
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
      await t.pumpAndSettle();
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('shots/$name.png'),
      );
      debugDisableShadows = true;
    });
  }
}
