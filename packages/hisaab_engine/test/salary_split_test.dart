import 'package:hisaab_engine/hisaab_engine.dart';
import 'package:test/test.dart';
import 'fixtures.dart';

Paise sum(SalarySplit s) => s.lines.fold(0, (a, l) => a + l.amount);

void main() {
  final plan = workedPlan();
  final dues = duesIn(c, workedCommitments);
  final day1 = DateTime(2027, 6, 1);

  test('worked example: 80,000 splits into commitments, set-aside, savings, allowance', () {
    final s = splitSalary(received: 8000000, plan: plan, dues: dues, goals: const [], today: day1);
    expect([for (final l in s.lines) '${l.label}=${l.amount}'], [
      'rent=1500000', 'emi=1800000', 'rd=500000', 'sip=500000',
      'Yearly set-aside=500000', 'Savings=1000000', 'Allowance=2200000',
    ]);
    expect(s.shortfall, 0);
    expect(sum(s), 8000000);
  });
  test('a short salary funds earliest dues first and reports the gap', () {
    final s = splitSalary(received: 4000000, plan: plan, dues: dues, goals: const [], today: day1);
    expect(sum(s), 4000000);
    expect(s.lines.firstWhere((l) => l.label == 'sip').amount, 200000);
    expect(s.lines.last.amount, 0); // allowance
    expect(s.shortfall, 1800000); // needs 58,000
  });
  test('goals take their monthly need before the allowance', () {
    final g = Goal(id: 'g', name: 'Goa trip', target: 3000000, targetDate: DateTime(2027, 12, 1), saved: 0);
    expect(g.monthlyNeeded(day1), 500000); // 30,000 over 6 months
    final s = splitSalary(received: 8000000, plan: plan, dues: dues, goals: [g], today: day1);
    expect(s.lines.firstWhere((l) => l.kind == SplitKind.goal).amount, 500000);
    expect(s.lines.last.amount, 1700000);
  });
  test('a goal past its date or already met needs nothing more than what is left', () {
    expect(Goal(id: 'g', name: 'x', target: 100, targetDate: DateTime(2027, 1, 1), saved: 0).monthlyNeeded(day1), 100);
    expect(Goal(id: 'g', name: 'x', target: 100, targetDate: DateTime(2027, 12, 1), saved: 200).monthlyNeeded(day1), 0);
  });
  test('splitExtra never loses a paisa', () {
    final p = splitExtra(1000001, [50, 30, 20]);
    expect(p, [500001, 300000, 200000]);
    expect(() => splitExtra(100, [50, 40]), throwsArgumentError);
  });
}
