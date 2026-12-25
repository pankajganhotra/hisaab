import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hisaab/db/database.dart';
import 'package:hisaab/db/repo.dart';
import 'package:hisaab/portfolio/cas_store.dart';
import 'package:hisaab/ui/home_screen.dart';
import 'package:hisaab/plan_store.dart';
import 'package:hisaab/ui/lock_gate.dart';
import 'package:hisaab/ui/widgets.dart' show moneyText;
import 'package:hisaab_portfolio/hisaab_portfolio.dart';
import 'package:http/http.dart' as http;
import 'package:local_auth/local_auth.dart';
import 'package:local_auth_platform_interface/local_auth_platform_interface.dart'
    show AuthMessages;
import 'package:material_ui/material_ui.dart';

class _FakeAuth extends LocalAuthentication {
  _FakeAuth(this.result);
  final bool result;
  int calls = 0;
  @override
  Future<bool> isDeviceSupported() async => true;
  @override
  Future<bool> authenticate({
    required String localizedReason,
    Iterable<AuthMessages> authMessages = const [],
    bool biometricOnly = false,
    bool sensitiveTransaction = true,
    bool persistAcrossBackgrounding = false,
  }) async {
    calls++;
    return result;
  }
}

class _NoFeed extends NavFeed {
  @override
  Future<({Map<String, AmfiNav> navs, bool offline})> load({http.Client? client}) async => (navs: const <String, AmfiNav>{}, offline: true);
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final today = DateTime(2026, 12, 22);

  testWidgets('home shows net worth, own/owe and class bars from stored data', (
    t,
  ) async {
    final db = HisaabDb(NativeDatabase.memory());
    final repo = HisaabRepo(db);
    await t.runAsync(() async {
      await repo.addAsset(kind: AddKind.mf, name: 'Fund', value: 1500000);
      await repo.addAsset(kind: AddKind.gold, name: 'Gold', value: 500000);
      await repo.addLoan(name: 'Car', outstanding: 400000);
    });
    await t.binding.setSurfaceSize(const Size(390, 844));
    await t.pumpWidget(
      MaterialApp(
        home: HomeScreen(repo: repo, today: today, plans: MemoryPlanStore()),
      ),
    );
    await t.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await t.pump();
    String txt(String k) {
      final w = t.widget<Text>(find.byKey(Key(k)));
      return w.data ?? moneyText(w);
    }
    expect(txt('netWorth'), '₹16,000');
    expect(txt('own'), '₹20,000');
    expect(txt('owe'), '− ₹4,000');
    expect(find.text('Mutual funds'), findsOneWidget);
    expect(
      find.text('Your trend appears after your second month.'),
      findsOneWidget,
    );
    await t.runAsync(db.close);
  });

  testWidgets('add sheet saves an asset and a loan, and the number updates', (
    t,
  ) async {
    final db = HisaabDb(NativeDatabase.memory());
    final repo = HisaabRepo(db);
    await t.binding.setSurfaceSize(const Size(390, 844));
    await t.pumpWidget(
      MaterialApp(
        home: HomeScreen(repo: repo, today: today, plans: MemoryPlanStore()),
      ),
    );
    await t.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await t.pump();

    await t.tap(find.text('Add'));
    await t.pumpAndSettle();
    await t.tap(find.text('PPF'));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('value')), '2,50,000');
    await t.tap(find.byKey(const Key('save')));
    await t.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await t.pumpAndSettle();
    expect(moneyText(t.widget<Text>(find.byKey(const Key('netWorth')))), '₹2,50,000');

    await t.tap(find.text('Add'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('addLoan')));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('value')), '50000');
    await t.tap(find.byKey(const Key('save')));
    await t.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await t.pumpAndSettle();
    expect(moneyText(t.widget<Text>(find.byKey(const Key('netWorth')))), '₹2,00,000');
    expect(t.widget<Text>(find.byKey(const Key('owe'))).data, '− ₹50,000');
    await t.runAsync(db.close);
  });

  testWidgets('an imported statement shows its gain on Home', (t) async {
    final db = HisaabDb(NativeDatabase.memory());
    final repo = HisaabRepo(db);
    await t.runAsync(() => CasStore(db).replace(CasStatement(DateTime(2025), DateTime(2026), [
      CasHolding(
        folio: '1', isin: 'X', name: 'Fund', openingUnitsMilli: 0, closingUnitsMilli: 100000, statementNavE4: 120000, statementValue: 120000,
        transactions: [CasTxn(date: DateTime(2025), type: TxnType.purchase, amount: 100000, unitsMilli: 100000, navE4: 100000)],
      ),
    ])));
    await t.binding.setSurfaceSize(const Size(390, 844));
    await t.pumpWidget(MaterialApp(home: HomeScreen(repo: repo, today: today, plans: MemoryPlanStore(), feed: _NoFeed())));
    for (var i = 0; i < 10; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await t.pump();
    }
    expect(moneyText(t.widget<Text>(find.byKey(const Key('own')))), '₹1,200');
    expect(find.text('+20.0%'), findsOneWidget);
    await t.runAsync(db.close);
  });

  testWidgets('lock gate hides content until auth succeeds', (t) async {
    final denied = _FakeAuth(false);
    await t.pumpWidget(
      MaterialApp(
        home: LockGate(auth: denied, child: const Text('secret')),
      ),
    );
    await t.pump();
    expect(find.text('secret'), findsNothing);
    expect(find.textContaining('Locked. Use your fingerprint'), findsOneWidget);

    await t.pumpWidget(
      MaterialApp(
        home: LockGate(
          key: const Key('ok'),
          auth: _FakeAuth(true),
          child: const Text('secret'),
        ),
      ),
    );
    await t.pump();
    expect(find.text('secret'), findsOneWidget);
  });
}
