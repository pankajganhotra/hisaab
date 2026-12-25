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
import 'package:hisaab/portfolio/cas_store.dart';
import 'package:hisaab/ui/cas_import_screen.dart';
import 'package:hisaab/ui/fund_screen.dart';
import 'package:hisaab/ui/holdings_screen.dart';
import 'package:hisaab/ui/home_screen.dart';
import 'package:hisaab/ui/lock_gate.dart';
import 'package:hisaab/ui/returns_screen.dart';
import 'package:http/http.dart' as http;
import 'package:hisaab_portfolio/hisaab_portfolio.dart';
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
    await _font('MaterialIcons', ['$mf/MaterialIcons-Regular.otf']);
  });

  Future<HisaabRepo> seed(WidgetTester t) async {
    final repo = HisaabRepo(HisaabDb(NativeDatabase.memory()), () async => _navs);
    await t.runAsync(() async {
      const r = 100; // rupees to paise
      await CasStore(repo.db).replace(_sample());
      await repo.addAsset(
        kind: AddKind.property,
        name: 'Flat, Pune',
        value: 4400000 * r,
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

  Future<void> shoot(WidgetTester t, String name, bool dark, double scale, Widget Function(HisaabRepo) screen, {double height = 844, Future<void> Function(WidgetTester)? after}) async {
    final repo = await seed(t);
    debugDisableShadows = false;
    await t.binding.setSurfaceSize(Size(390, height));
    t.view.devicePixelRatio = 3;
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
    // Home recounts once the day's prices are in.
    for (var i = 0; i < 6; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
      await t.pump();
    }
    await t.pumpAndSettle();
    if (after != null) await after(t);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('shots/$name.png'));
    debugDisableShadows = true;
  }

  Widget home(HisaabRepo r) => HomeScreen(repo: r, today: today, plans: MemoryPlanStore(plan), feed: _Feed());
  final s = _sample();
  final fund = PortfolioData(s, valuePositions(s, _navs)..sort((a, b) => b.value.compareTo(a.value)), DateTime(2026, 12, 21), false);

  for (final (name, dark, scale) in [
    ('after-light-home', false, 1.0),
    ('after-dark-home', true, 1.0),
    ('after-light-home-200', false, 2.0),
  ]) {
    testWidgets(name, (t) => shoot(t, name, dark, scale, home));
  }
  for (final dark in [false, true]) {
    final m = dark ? 'dark' : 'light';
    testWidgets('after-$m-home-long', (t) => shoot(t, 'after-$m-home-long', dark, 1, home, height: 1700));
    testWidgets('after-$m-funds', (t) => shoot(t, 'after-$m-funds', dark, 1, (_) => HoldingsScreen(data: Future.value(fund), onImport: () {}), height: 1000));
    testWidgets('after-$m-nofunds', (t) => shoot(t, 'after-$m-nofunds', dark, 1, (_) => HoldingsScreen(data: Future.value(), onImport: () {})));
    testWidgets('after-$m-fund', (t) => shoot(t, 'after-$m-fund', dark, 1, (_) => FundScreen(fund, fund.positions.first)));
    testWidgets('after-$m-returns', (t) => shoot(t, 'after-$m-returns', dark, 1, (_) => ReturnsScreen(fund), height: 1400));
    testWidgets('after-$m-import', (t) => shoot(t, 'after-$m-import', dark, 1, (r) => CasImportScreen(store: CasStore(r.db))));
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

/// Made-up funds with monthly SIPs. Names say so.
CasStatement _sample() {
  CasHolding fund(int n, String name, int sip, int startNav, int endNav) {
    final tx = [
      for (var m = 0; m < 30; m++)
        () {
          final nav = (startNav + (endNav - startNav) * m / 30 + startNav * .05 * ((m * 7 % 5) - 2) / 2).round();
          return CasTxn(date: DateTime(2024, 6 + m, 5), type: TxnType.sip, amount: sip * 100, unitsMilli: sip * 10000 * 1000 ~/ nav, navE4: nav);
        }(),
    ];
    final units = tx.fold<int>(0, (a, t) => a + t.unitsMilli);
    return CasHolding(folio: '10$n/00', isin: 'INF00000000$n', name: name, openingUnitsMilli: 0, closingUnitsMilli: units, statementNavE4: endNav, statementValue: unitsValue(units, endNav), transactions: tx);
  }

  return CasStatement(DateTime(2024, 6), DateTime(2026, 11, 30), [
    fund(1, 'Sample Flexi Cap Fund, Direct Plan', 42000, 520000, 768000),
    fund(2, 'Sample Index Fund, Direct Plan', 30000, 1480000, 1905000),
    fund(3, 'Sample Mid Cap Fund, Regular Plan', 18000, 910000, 1294000),
    fund(4, 'Sample Short Term Debt Fund, Direct Plan', 14000, 310000, 362000),
    fund(5, 'Sample Gold Savings Fund, Direct Plan', 6000, 240000, 231000),
  ]);
}

const _buckets = [FundBucket.equity, FundBucket.equity, FundBucket.equity, FundBucket.debt, FundBucket.gold];
final _navs = {
  for (final (i, h) in _sample().holdings.indexed)
    h.isin: AmfiNav(schemeCode: '$i', isin: h.isin, name: h.name, navE4: h.statementNavE4, asOn: DateTime(2026, 12, 21), bucket: _buckets[i]),
};

class _Feed extends NavFeed {
  @override
  Future<({Map<String, AmfiNav> navs, bool offline})> load({http.Client? client}) async => (navs: _navs, offline: false);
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
