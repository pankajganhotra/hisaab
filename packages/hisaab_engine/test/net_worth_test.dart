import 'package:hisaab_engine/hisaab_engine.dart';
import 'package:test/test.dart';

void main() {
  test('holdingValue: milli-units x paise price, rounded', () {
    expect(holdingValue(unitsMilli: 10500, pricePaise: 4523), 47492); // 10.5 x 45.23 = 474.915
    expect(holdingValue(unitsMilli: 0, pricePaise: 4523), 0);
  });

  test('loan outstanding follows EMIs paid since start; manual override wins', () {
    final l = LoanInput(principal: 100000000, annualRatePct: 9, months: 240, startOn: DateTime(2025, 1, 15));
    expect(l.outstandingOn(DateTime(2025, 1, 14)), 100000000);
    expect(l.outstandingOn(DateTime(2027, 1, 15)),
        outstandingAfter(principal: 100000000, annualRatePct: 9, months: 240, paid: 24));
    expect(l.outstandingOn(DateTime(2050, 1, 1)), 0);
    final m = LoanInput(principal: 5, annualRatePct: 9, months: 12, startOn: DateTime(2025, 1, 1), manualOutstanding: 777);
    expect(m.outstandingOn(DateTime(2025, 6, 1)), 777);
  });

  test('net worth = sum of assets - outstanding loans, split by class', () {
    final nw = netWorth(
      assets: [
        const AssetInput(AssetClass.mf, 1000000),
        const AssetInput(AssetClass.mf, 500000),
        const AssetInput(AssetClass.gold, 250000),
        const AssetInput(AssetClass.cash, 100000),
      ],
      loans: [LoanInput(principal: 300000, annualRatePct: 0, months: 10, startOn: DateTime(2026, 1, 1), manualOutstanding: 200000)],
      asOn: DateTime(2026, 6, 1),
    );
    expect(nw.assets, 1850000);
    expect(nw.liabilities, 200000);
    expect(nw.net, 1650000);
    expect(nw.byClass, {AssetClass.mf: 1500000, AssetClass.gold: 250000, AssetClass.cash: 100000});
  });

  test('net worth can be negative; empty is zero', () {
    expect(netWorth(assets: [], loans: [], asOn: DateTime(2026, 1, 1)).net, 0);
    final nw = netWorth(
        assets: const [AssetInput(AssetClass.cash, 100)],
        loans: [LoanInput(principal: 1000, annualRatePct: 0, months: 1, startOn: DateTime(2026, 1, 1))],
        asOn: DateTime(2025, 12, 1));
    expect(nw.net, -900);
  });

  test('monthKey and shouldSnapshot: once per month', () {
    expect(monthKey(DateTime(2026, 3, 9)), '2026-03');
    expect(shouldSnapshot(existingMonths: {'2026-02'}, today: DateTime(2026, 3, 1)), isTrue);
    expect(shouldSnapshot(existingMonths: {'2026-03'}, today: DateTime(2026, 3, 31)), isFalse);
  });

  test('change since last month: uses the latest earlier snapshot', () {
    final s = [
      const SnapshotPoint('2026-01', 1000),
      const SnapshotPoint('2026-02', 1500),
      const SnapshotPoint('2026-03', 1800),
    ];
    expect(changeSincePrevious(s), 300);
    expect(changeSincePrevious(s.take(1).toList()), isNull);
  });
}
