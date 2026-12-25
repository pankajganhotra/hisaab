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
import 'package:hisaab/main.dart' show PlanScreen;
import 'package:hisaab/plan_store.dart';
import 'package:hisaab/ui/home_screen.dart';
import 'package:hisaab/ui/lock_gate.dart';
import 'package:local_auth/local_auth.dart';
import 'package:local_auth_platform_interface/local_auth_platform_interface.dart' show AuthMessages;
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
    await _font('Inter', ['assets/fonts/Inter.ttf']);
    await _font('Fraunces', ['assets/fonts/Fraunces.ttf']);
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

  const plan = PlanInputs(income: 8000000, fixed: 4800000, savings: 1000000, payday: 1);

  Future<void> shoot(WidgetTester t, String name, bool dark, double scale, Widget Function(HisaabRepo) screen, {Future<void> Function(WidgetTester)? after}) async {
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
          data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(scale)),
          child: w!,
        ),
        home: screen(repo),
      ),
    );
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await t.pump(const Duration(milliseconds: 500));
    await t.pumpAndSettle();
    await t.pump(const Duration(milliseconds: 500)); // the engraving appears after the first frame
    await t.pump();
    if (after != null) await after(t);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('shots/$name.png'));
    debugDisableShadows = true;
  }

  Widget home(HisaabRepo r) => HomeScreen(repo: r, today: today, plans: MemoryPlanStore(plan));

  for (final (name, dark, scale) in [
    ('after-light-home', false, 1.0),
    ('after-dark-home', true, 1.0),
    ('after-light-home-200', false, 2.0),
  ]) {
    testWidgets(name, (t) => shoot(t, name, dark, scale, home));
  }
  for (final dark in [false, true]) {
    final m = dark ? 'dark' : 'light';
    testWidgets('after-$m-add', (t) => shoot(t, 'after-$m-add', dark, 1, home, after: (t) async {
      await t.tap(find.byKey(const Key('add')));
      await t.pumpAndSettle();
      await t.tap(find.byType(ChoiceChip).first);
      await t.pumpAndSettle();
      await t.enterText(find.byKey(const Key('value')), '2,50,000');
      await t.pumpAndSettle();
    }));
    testWidgets('after-$m-plan', (t) => shoot(t, 'after-$m-plan', dark, 1, (_) => PlanScreen(today: today, store: MemoryPlanStore(plan))));
    testWidgets('after-$m-lock', (t) => shoot(t, 'after-$m-lock', dark, 1, (_) => LockGate(auth: _Deny(), child: const SizedBox())));
  }
}

class _Deny extends LocalAuthentication {
  @override
  Future<bool> isDeviceSupported() async => true;
  @override
  Future<bool> authenticate({
    required String localizedReason,
    Iterable<AuthMessages> authMessages = const [],
    bool biometricOnly = false,
    bool sensitiveTransaction = true,
    bool persistAcrossBackgrounding = false,
  }) async => false;
}
