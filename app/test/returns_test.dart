import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hisaab_portfolio/hisaab_portfolio.dart';

import 'package:hisaab/db/database.dart';
import 'package:hisaab/db/repo.dart';
import 'package:hisaab/portfolio/cas_store.dart';
import 'package:hisaab/portfolio/returns.dart';

CasHolding fund(String isin, String name, int value, int put, {int opening = 0}) => CasHolding(
  folio: '1', isin: isin, name: name, openingUnitsMilli: opening, closingUnitsMilli: value, statementNavE4: 100000,
  statementValue: value, transactions: [CasTxn(date: DateTime(2024, 1, 1), type: TxnType.purchase, amount: put, unitsMilli: value, navE4: 100000)],
);

void main() {
  final s = CasStatement(DateTime(2024), DateTime(2026), [
    fund('A', 'Alpha Regular Plan', 600000, 500000),
    fund('B', 'Beta Direct Plan', 300000, 200000),
    fund('C', 'Gamma Direct Plan', 50000, 50000, opening: 10),
    fund('D', 'Delta Direct Plan', 50000, 40000),
  ]);
  final ps = valuePositions(s, {});
  final on = DateTime(2025, 1, 1);

  test('return of one fund, and none when its cost is unknown', () {
    final a = fundReturn(s, ps, on, isin: 'A');
    expect(a.gain, 100000);
    expect(a.gainPct, closeTo(20, .001));
    expect(a.xirr, closeTo(.2, .002));
    expect(fundReturn(s, ps, on, isin: 'C').put, isNull);
    expect(fundReturn(s, ps, on).put, isNull);
    expect(const FundReturn(100, -50, null).gainPct, isNull);
  });

  test('facts count shares and regular plans', () {
    expect([for (final f in portfolioFacts(ps)) f.$1], ['60%', '95%', '60%']);
    expect(portfolioFacts(const []), isEmpty);
  });

  test('imported funds stand in for typed mutual funds, never on top of them', () async {
    final db = HisaabDb(NativeDatabase.memory());
    final repo = HisaabRepo(db);
    await repo.addAsset(kind: AddKind.mf, name: 'Typed', value: 900000);
    await repo.addAsset(kind: AddKind.cash, name: 'Bank', value: 100000);
    expect((await repo.currentWorth(on)).assets, 1000000);
    await CasStore(db).replace(s);
    expect((await repo.currentWorth(on)).assets, 1100000);
    await db.close();
  });
}
