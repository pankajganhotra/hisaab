import 'package:hisaab_engine/hisaab_engine.dart';
import 'package:test/test.dart';
import 'fixtures.dart';

void main() {
  final plan = workedPlan(); // allowance 22,000 over 1–30 June 2027
  final floor = defaultEmergencyFloor(4300000);
  SpendState at(int day, Paise spent, {MonthPlan? p, Paise liquid = 18000000}) => spendState(
      plan: p ?? plan, spent: spent, today: DateTime(2027, 6, day), liquidSavings: liquid, emergencyFloor: floor);

  test('default floor is 3 months of commitments', () => expect(floor, 12900000));
  test('worked example day 1: 22,000 over 30 days = 733.33/day', () {
    final s = at(1, 0);
    expect(s.safeToday, 73333);
    expect(s.level, SpendLevel.green);
  });
  test('80% spent is amber', () => expect(at(25, 1760000).level, SpendLevel.amber));
  test('pace that overshoots is amber even under 80%', () {
    expect(at(5, 600000).level, SpendLevel.amber); // projects 36,000
    expect(at(5, 300000).level, SpendLevel.green); // projects 18,000
  });
  test('over allowance is red with headroom above the floor', () {
    final s = at(20, 2500000);
    expect(s.level, SpendLevel.red);
    expect(s.overspent, 300000);
    expect(s.headroom, 4800000);
    expect(s.safeToday, 0);
  });
  test('headroom never goes past the floor', () => expect(at(20, 2500000, liquid: 10000000).headroom, 0));
  test('last day of cycle divides by 1, not 0', () => expect(at(30, 2000000).safeToday, 200000));
  test('a shortfall plan is red and never shows money to spend', () {
    final low = IncomeSource(id: 'salary', name: 'Salary', kind: IncomeKind.salary, variable: false, expected: 3000000, expectedDay: 1, effectiveFrom: DateTime(2026, 1, 1));
    final s = at(1, 0, p: workedPlan(income: [low]));
    expect(s.level, SpendLevel.red);
    expect(s.safeToday, 0);
  });
  test('a short plan is not reported as overspending', () {
    final low = IncomeSource(id: 'salary', name: 'Salary', kind: IncomeKind.salary, variable: false, expected: 3000000, expectedDay: 1, effectiveFrom: DateTime(2026, 1, 1));
    expect(at(1, 0, p: workedPlan(income: [low])).overspent, 0);
    expect(at(1, 100000, p: workedPlan(income: [low])).overspent, 100000);
  });
}
