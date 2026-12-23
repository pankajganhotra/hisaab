import 'package:hisaab_portfolio/hisaab_portfolio.dart';
import 'package:test/test.dart';
import 'fixtures.dart';

void main() {
  test('parses folios, holdings, transactions', () {
    final r = parseCas(casOk);
    expect(r.ok, isTrue);
    final s = r.statement!;
    expect(s.from, DateTime(2024, 1, 1));
    expect(s.to, DateTime(2024, 12, 31));
    expect(s.holdings.length, 2);
    final h = s.holdings[0];
    expect(h.folio, '11111111/22');
    expect(h.isin, 'INF000X01AB1');
    expect(h.name, 'Example Bluechip Fund - Direct Growth');
    expect(h.closingUnitsMilli, 100000);
    expect(h.statementValue, 1600000);
    expect(h.statementNavE4, 1600000);
    expect(h.transactions.map((t) => t.type), [TxnType.purchase, TxnType.sip, TxnType.redemption]);
    expect(h.transactions[0].amount, 1000000);
    expect(h.transactions[0].unitsMilli, 100000);
    expect(h.transactions[2].amount, -600000);
    expect(h.transactions[2].unitsMilli, -40000);
  });
  test('opening balance carried', () {
    final h = parseCas(casOk).statement!.holdings[1];
    expect(h.openingUnitsMilli, 50500);
    expect(h.closingUnitsMilli, 70500);
    expect(h.statementValue, 722625);
  });
  test('never stores PAN, email or folio holder identity', () {
    final s = parseCas(casOk).statement!;
    expect(s.toString().contains('AAAAA0000A'), isFalse);
  });
  test('unit balance mismatch imports nothing', () {
    final r = parseCas(casBadBalance);
    expect(r.ok, isFalse);
    expect(r.statement, isNull);
    expect(r.error, contains('units'));
  });
  test('not a statement imports nothing', () {
    final r = parseCas(casNoFolio);
    expect(r.ok, isFalse);
    expect(r.statement, isNull);
    expect(r.error, isNotEmpty);
  });
  test('an unreadable line inside a folio fails the whole statement', () {
    final r = parseCas(casOk.replaceFirst('01-Jun-2024  Systematic Investment  5,000.00  40.000  125.0000  140.000', '01-Jun-2024  Systematic Investment  ???'));
    expect(r.ok, isFalse);
    expect(r.statement, isNull);
  });
  test('value ≠ units × NAV fails', () {
    final r = parseCas(casOk.replaceFirst('INR 16,000.00', 'INR 17,000.00'));
    expect(r.ok, isFalse);
  });
  test('empty input', () => expect(parseCas('').ok, isFalse));
}
