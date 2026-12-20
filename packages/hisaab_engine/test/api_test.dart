import 'package:hisaab_engine/hisaab_engine.dart';
import 'package:test/test.dart';

void main() {
  test('worked example end to end through the public API', () {
    final since = DateTime(2026, 1, 1);
    final cycle = cycleFor(DateTime(2027, 6, 14), payday: 1);
    final income = [IncomeSource(id: 'salary', name: 'Salary', kind: IncomeKind.salary, variable: false, expected: 8000000, expectedDay: 1, effectiveFrom: since)];
    final commitments = [
      Commitment(id: 'emi', kind: CommitmentKind.emi, amount: 1800000, monthlyDay: 5, start: since),
      Commitment(id: 'rd', kind: CommitmentKind.rd, amount: 500000, monthlyDay: 10, start: since),
      Commitment(id: 'sip', kind: CommitmentKind.sip, amount: 500000, monthlyDay: 10, start: since),
      Commitment(id: 'rent', kind: CommitmentKind.rent, amount: 1500000, monthlyDay: 1, start: since),
      Commitment(id: 'yearly', kind: CommitmentKind.yearly, amount: 6000000, yearlyDate: DateTime(2027, 11, 15), start: since),
    ];
    final plan = planCycle(cycle: cycle, income: income, commitments: commitments, savingsTarget: 1000000);
    expect(plan.allowance, 2200000);
    final state = spendState(plan: plan, spent: 0, today: cycle.start, liquidSavings: 0, emergencyFloor: defaultEmergencyFloor(plan.commitments));
    expect(state.safeToday, 73333);
    expect(formatInr(state.safeToday), '₹733.33');
    final split = splitSalary(received: 8000000, plan: plan, dues: duesIn(cycle, commitments), goals: const [], today: cycle.start);
    expect(split.lines.fold<int>(0, (a, l) => a + l.amount), 8000000);
  });
}
