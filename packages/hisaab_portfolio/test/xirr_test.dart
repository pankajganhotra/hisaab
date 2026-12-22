import 'package:hisaab_portfolio/hisaab_portfolio.dart';
import 'package:test/test.dart';

void main() {
  test('one year, 10% gain', () {
    final r = xirr([CashFlow(DateTime(2024, 1, 1), -10000000), CashFlow(DateTime(2025, 1, 1), 11000000)]);
    expect(r, closeTo(0.0999, 0.001)); // 366-day year
  });
  test('multiple flows converge', () {
    final r = xirr([
      CashFlow(DateTime(2024, 1, 1), -1000000),
      CashFlow(DateTime(2024, 7, 1), -1000000),
      CashFlow(DateTime(2025, 1, 1), 2300000),
    ]);
    expect(r, closeTo(0.2, 0.05));
  });
  test('negative return', () {
    final r = xirr([CashFlow(DateTime(2024, 1, 1), -1000000), CashFlow(DateTime(2025, 1, 1), 900000)]);
    expect(r, closeTo(-0.1, 0.005));
  });
  test('null without both signs, or under two flows', () {
    expect(xirr([CashFlow(DateTime(2024, 1, 1), -100)]), isNull);
    expect(xirr([CashFlow(DateTime(2024, 1, 1), -100), CashFlow(DateTime(2025, 1, 1), -100)]), isNull);
  });
  test('same-day flows give null, not a crash', () {
    expect(xirr([CashFlow(DateTime(2024, 1, 1), -100), CashFlow(DateTime(2024, 1, 1), 110)]), isNull);
  });
}
