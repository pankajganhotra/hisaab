import 'package:hisaab_engine/hisaab_engine.dart';
import 'package:test/test.dart';

void main() {
  final c = cycleFor(DateTime(2027, 1, 10), payday: 7);
  IncomeSource src(String id, {bool variable = false, Paise expected = 0, DateTime? from}) => IncomeSource(
      id: id,
      name: id,
      kind: variable ? IncomeKind.freelance : IncomeKind.salary,
      variable: variable,
      expected: expected,
      expectedDay: 7,
      effectiveFrom: from ?? DateTime(2026, 1, 1));

  test('fixed salary counts in full; variable counts the lowest of last 3', () {
    expect(
        expectedIncome([src('s', expected: 8000000), src('f', variable: true)], c,
            pastActuals: {'f': [2000000, 900000, 1500000, 3000000]}),
        8000000 + 900000);
  });
  test('variable with no history counts zero; fewer than 3 uses what exists', () {
    final f = src('f', variable: true);
    expect(expectedIncome([f], c), 0);
    expect(expectedIncome([f], c, pastActuals: {'f': []}), 0);
    expect(expectedIncome([f], c, pastActuals: {'f': [500000]}), 500000);
    expect(expectedIncome([f], c, pastActuals: {'f': [700000, 400000]}), 400000);
  });
  test('a hike effective next month does not change this cycle', () {
    final old = src('s', expected: 8000000);
    final hike = src('s', expected: 9000000, from: DateTime(2027, 2, 5));
    expect(expectedIncome([hike, old], c), 8000000);
    final c2 = cycleFor(DateTime(2027, 2, 10), payday: 7);
    expect(expectedIncome([old, hike], c2), 9000000);
  });
  test('salary breakdown net = gross - deductions', () {
    expect(SalaryBreakdown(gross: 10000000, pf: 180000, professionalTax: 20000, tds: 800000, other: 0).net, 9000000);
  });
  test('a hike effective mid-cycle starts with the next cycle', () {
    final old = src('s', expected: 8000000);
    final hike = src('s', expected: 9000000, from: DateTime(2027, 2, 1));
    expect(expectedIncome([old, hike], c), 8000000);
  });
}
