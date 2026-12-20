import 'package:hisaab_engine/hisaab_engine.dart';
import 'package:test/test.dart';
import 'fixtures.dart';

void main() {
  test('fixture cycle is 30 days', () => expect(c.days, 30));
  test('worked example: allowance 22,000', () {
    final p = workedPlan();
    expect(p.income, 8000000);
    expect(p.commitments, 4300000);
    expect(p.setAsides, 500000);
    expect(p.allowance, 2200000);
    expect(p.shortfall, isFalse);
    expect(p.commitmentWarning, isTrue); // 43,000 + 5,000 of 80,000 = 60%
  });
  test('income below commitments reports a shortfall', () {
    final low = IncomeSource(id: 'salary', name: 'Salary', kind: IncomeKind.salary, variable: false, expected: 3000000, expectedDay: 1, effectiveFrom: DateTime(2026, 1, 1));
    final p = workedPlan(income: [low]);
    expect(p.allowance, -2800000);
    expect(p.shortfall, isTrue);
  });
  test('a yearly commitment due inside the cycle is counted once, via its set-aside', () {
    final june = Commitment(id: 'ins', kind: CommitmentKind.premium, amount: 2400000, yearlyDate: DateTime(2027, 6, 20), start: DateTime(2026, 1, 1));
    final p = planCycle(cycle: c, income: [salary80k], commitments: [june], savingsTarget: 0);
    expect(p.commitments, 0);
    expect(p.setAsides, 200000);
    expect(p.allowance, 7800000);
  });
  test('zero income does not divide by zero', () {
    final p = planCycle(cycle: c, income: const [], commitments: [rent], savingsTarget: 0);
    expect(p.commitmentWarning, isTrue);
    expect(planCycle(cycle: c, income: const [], commitments: const [], savingsTarget: 0).commitmentWarning, isFalse);
  });
}
