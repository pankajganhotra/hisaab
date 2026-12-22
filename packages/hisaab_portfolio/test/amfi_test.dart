import 'package:hisaab_portfolio/hisaab_portfolio.dart';
import 'package:test/test.dart';

const navAll = '''
Scheme Code;ISIN Div Payout/ ISIN Growth;ISIN Div Reinvestment;Scheme Name;Net Asset Value;Date

Open Ended Schemes(Equity Scheme - Large Cap Fund)

Example Mutual Fund

100001;INF000X01AB1;-;Example Bluechip Fund - Direct Growth;160.1234;31-Dec-2024
100002;INF000X01AB2;INF000X01AB3;Example Bluechip Fund - IDCW;N.A.;31-Dec-2024

Open Ended Schemes(Debt Scheme - Liquid Fund)

Example Mutual Fund

100003;INF000X01CD2;-;Example Debt Fund - Direct Growth;102.5;31-Dec-2024
garbage line without semicolons
''';

void main() {
  final m = parseAmfiNav(navAll);
  test('parses by ISIN, NAV to 1/10000 rupee', () {
    expect(m['INF000X01AB1']!.navE4, 1601234);
    expect(m['INF000X01AB1']!.asOf, DateTime(2024, 12, 31));
    expect(m['INF000X01CD2']!.navE4, 1025000);
    expect(m['INF000X01CD2']!.name, 'Example Debt Fund - Direct Growth');
  });
  test('skips N.A. and indexes reinvestment ISIN', () {
    expect(m.containsKey('INF000X01AB2'), isFalse);
    expect(m.length, 2);
  });
  test('category bucket from heading', () {
    expect(m['INF000X01AB1']!.bucket, FundBucket.equity);
    expect(m['INF000X01CD2']!.bucket, FundBucket.debt);
  });
  test('bucketOf', () {
    expect(bucketOf('Open Ended Schemes(Hybrid Scheme - Arbitrage Fund)'), FundBucket.hybrid);
    expect(bucketOf('Other Scheme - Gold ETF'), FundBucket.gold);
    expect(bucketOf('Other Scheme - Index Funds'), FundBucket.equity);
    expect(bucketOf('Something else'), FundBucket.other);
  });
}
