import 'package:hisaab_engine/hisaab_engine.dart';
import 'package:hisaab_portfolio/hisaab_portfolio.dart';
import 'package:test/test.dart';
import 'amfi_test.dart' show navAll;
import 'fixtures.dart';

void main() {
  final st = parseCas(casOk).statement!;
  final navs = parseAmfiNav(navAll);

  group('valuation', () {
    test('uses AMFI NAV when present, merges folios by ISIN', () {
      final p = valuePositions(st, navs);
      expect(p.length, 2);
      final eq = p.firstWhere((x) => x.isin == 'INF000X01AB1');
      expect(eq.value, 1601234); // 100 units × 160.1234
      expect(eq.bucket, FundBucket.equity);
      expect(eq.priced, NavSource.amfi);
    });
    test('falls back to statement NAV and says so', () {
      final p = valuePositions(st, {});
      final eq = p.firstWhere((x) => x.isin == 'INF000X01AB1');
      expect(eq.value, 1600000);
      expect(eq.priced, NavSource.statement);
      expect(eq.bucket, FundBucket.other);
    });
    test('same ISIN in two folios is summed', () {
      final h = st.holdings[0];
      final two = CasStatement(st.from, st.to, [h, h]);
      expect(valuePositions(two, {}).single.unitsMilli, 200000);
    });
  });

  group('returns', () {
    test('holding xirr from its own flows plus closing value', () {
      final h = st.holdings[0];
      final r = holdingXirr(h, valueNow: 1600000, asOn: DateTime(2024, 12, 31));
      expect(r, isNotNull);
      expect(r!, greaterThan(0.2));
    });
    test('dividend reinvest row does not change xirr', () {
      final h = st.holdings[0];
      final withRe = CasHolding(
        folio: h.folio, isin: h.isin, name: h.name, openingUnitsMilli: 0, closingUnitsMilli: h.closingUnitsMilli + 1000,
        statementNavE4: h.statementNavE4, statementValue: h.statementValue,
        transactions: [...h.transactions, CasTxn(date: DateTime(2024, 10, 1), type: TxnType.dividendReinvest, amount: 15000, unitsMilli: 1000, navE4: 150000)],
      );
      final asOn = DateTime(2024, 12, 31);
      expect(holdingXirr(withRe, valueNow: 1600000, asOn: asOn), holdingXirr(h, valueNow: 1600000, asOn: asOn));
    });
    test('null when opening units mean unknown cost', () {
      expect(holdingXirr(st.holdings[1], valueNow: 722625, asOn: DateTime(2024, 12, 31)), isNull);
    });
    test('portfolio xirr is null if any holding has unknown cost', () {
      expect(portfolioXirr(st, {'INF000X01AB1': 1600000, 'INF000X01CD2': 722625}, asOn: st.to), isNull);
    });
    test('portfolio xirr over holdings with known cost', () {
      final only = CasStatement(st.from, st.to, [st.holdings[0]]);
      expect(portfolioXirr(only, {'INF000X01AB1': 1600000}, asOn: st.to), isNotNull);
    });
    test('portfolio xirr dates the value at asOn, not at the statement end', () {
      final h = st.holdings[0];
      final only = CasStatement(st.from, st.to, [h]);
      final asOn = DateTime(2025, 12, 31);
      expect(portfolioXirr(only, {h.isin: 1800000}, asOn: asOn), holdingXirr(h, valueNow: 1800000, asOn: asOn));
    });
    test('portfolio xirr counts every folio of a fund when it has no live value', () {
      final h = st.holdings[0];
      final two = CasStatement(st.from, st.to, [h, h]);
      expect(portfolioXirr(two, {}, asOn: st.to), closeTo(holdingXirr(h, valueNow: h.statementValue, asOn: st.to)!, 1e-9));
    });
  });

  group('allocation', () {
    test('bp sum to exactly 10000 (largest remainder)', () {
      final a = allocate({'a': 1, 'b': 1, 'c': 1});
      expect(a.fold<int>(0, (s, x) => s + x.bp), 10000);
      expect(a.map((x) => x.bp).toList()..sort(), [3333, 3333, 3334]);
    });
    test('sorted by value, zero and negatives dropped', () {
      final a = allocate({'x': 0, 'debt': 3000, 'eq': 7000, 'neg': -5});
      expect(a.map((x) => x.key), ['eq', 'debt']);
      expect(a.first.bp, 7000);
    });
    test('empty gives empty', () => expect(allocate({}), isEmpty));
    test('by bucket', () {
      final a = allocateByBucket(valuePositions(st, navs));
      expect(a.map((x) => x.key), ['equity', 'debt']);
    });
  });

  group('overlap', () {
    final a = FundMix('A', {'HDFCBANK': 3000, 'TCS': 2000, 'INFY': 1000});
    final b = FundMix('B', {'HDFCBANK': 1000, 'TCS': 2500, 'RIL': 4000});
    test('sum of min weights', () => expect(overlapBp(a, b), 1000 + 2000));
    test('disjoint is 0', () => expect(overlapBp(a, FundMix('C', {'ITC': 5000})), 0));
    test('pairs', () {
      final m = overlapPairs([a, b, FundMix('C', {'ITC': 5000})]);
      expect(m.length, 3);
      expect(m.first.bp, 3000);
    });
    test('look-through exposure is value weighted', () {
      final e = stockExposure({'A': 6000, 'B': 4000}, [a, b]);
      expect(e['HDFCBANK'], (3000 * 6000 + 1000 * 4000) ~/ 10000);
      expect(e['RIL'], 1600);
    });
  });

  group('deposits', () {
    test('FD compounds quarterly, flat after maturity, principal before start', () {
      final fd = FixedDeposit(principal: 10000000, ratePct: 8, start: DateTime(2024, 1, 1), maturity: DateTime(2025, 1, 1));
      expect(fd.valueOn(DateTime(2023, 12, 1)), 10000000);
      final atMat = fd.valueOn(DateTime(2025, 1, 1));
      expect(atMat, closeTo(10824322, 3000)); // 1.02^4 ≈ 8.243%
      expect(fd.valueOn(DateTime(2030, 1, 1)), atMat);
    });
    test('RD counts instalments paid so far', () {
      final rd = RecurringDeposit(monthly: 500000, ratePct: 7, start: DateTime(2024, 1, 10), months: 12);
      expect(rd.valueOn(DateTime(2024, 1, 9)), 0);
      expect(rd.valueOn(DateTime(2024, 1, 10)), 500000);
      expect(rd.valueOn(DateTime(2024, 3, 10)), greaterThan(1500000));
      expect(rd.valueOn(DateTime(2024, 3, 10)), lessThan(1520000));
      expect(rd.valueOn(DateTime(2026, 1, 1)), closeTo(rdMaturity(monthly: 500000, annualRatePct: 7, months: 12), 5000));
    });
    test('become asset inputs for the engine', () {
      final fd = FixedDeposit(principal: 100, ratePct: 0, start: DateTime(2024, 1, 1), maturity: DateTime(2025, 1, 1));
      expect(fd.asset(DateTime(2024, 6, 1)).cls, AssetClass.fd);
    });
  });

  group('net worth over time', () {
    test('month ends', () {
      expect(monthEnds(DateTime(2024, 1, 15), DateTime(2024, 4, 2)), [DateTime(2024, 1, 31), DateTime(2024, 2, 29), DateTime(2024, 3, 31), DateTime(2024, 4, 30)]);
    });
    test('series: units by date × last known NAV, plus deposits, minus loans', () {
      final h = st.holdings[0];
      final loan = LoanInput(principal: 1000000, annualRatePct: 0, months: 10, startOn: DateTime(2024, 1, 1));
      final s = netWorthSeries(
        months: monthEnds(DateTime(2024, 1, 1), DateTime(2024, 9, 30)),
        holdings: [h],
        navHistory: {},
        deposits: [],
        loans: [loan],
      );
      expect(s.length, 9);
      expect(s[0].assets, 0); // before first purchase
      expect(s[1].assets, 1000000); // Feb: 100 units @ 100.0000
      expect(s[5].assets, 140000 * 1250000 ~/ 100000); // Jun: 140 @125
      expect(s[8].assets, 100000 * 1500000 ~/ 100000); // Sep: 100 @150
      expect(s[0].liabilities, 1000000);
      expect(s[5].liabilities, 500000);
      expect(s[8].net, s[8].assets - s[8].liabilities);
    });
    test('NAV history wins over transaction NAV', () {
      final h = st.holdings[0];
      final s = netWorthSeries(
        months: [DateTime(2024, 2, 29)],
        holdings: [h],
        navHistory: {'INF000X01AB1': [NavPoint(DateTime(2024, 2, 28), 1100000)]},
        deposits: [],
        loans: [],
      );
      expect(s.single.assets, 1100000 * 100000 ~/ 100000);
    });
  });
}
