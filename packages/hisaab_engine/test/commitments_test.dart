import 'package:hisaab_engine/hisaab_engine.dart';
import 'package:test/test.dart';

void main() {
  final jan = cycleFor(DateTime(2027, 1, 10), payday: 7); // 7 Jan - 4 Feb 2027
  Commitment emi({int day = 10, DateTime? start, DateTime? end}) => Commitment(
      id: 'e', kind: CommitmentKind.emi, amount: 1800000, monthlyDay: day,
      start: start ?? DateTime(2026, 1, 1), end: end);

  test('monthly commitment due once per cycle, respecting start and end', () {
    final d = duesIn(jan, [emi()]);
    expect(d.map((x) => x.date), [DateTime(2027, 1, 10)]);
    expect(duesIn(jan, [emi(end: DateTime(2026, 12, 31))]), isEmpty);
    expect(duesIn(jan, [emi(start: DateTime(2027, 1, 20))]), isEmpty);
    expect(duesIn(jan, [emi(day: 5)]), isEmpty); // 5 Jan before start, 5 Feb after end
    final apr = PayCycle(DateTime(2027, 4, 1), DateTime(2027, 4, 30));
    expect(duesIn(apr, [emi(day: 31)]).single.date, DateTime(2027, 4, 30));
  });
  test('ending mid-cycle after its due date still counts that payment', () {
    expect(duesIn(jan, [emi(end: DateTime(2027, 1, 15))]).length, 1);
  });
  test('yearly premium appears only in the cycle containing its date', () {
    final p = Commitment(id: 'p', kind: CommitmentKind.premium, amount: 2400000,
        yearlyDate: DateTime(2025, 1, 20), start: DateTime(2025, 1, 1));
    expect(duesIn(jan, [p]).single.date, DateTime(2027, 1, 20));
    expect(duesIn(cycleFor(DateTime(2027, 3, 10), payday: 7), [p]), isEmpty);
    expect(p.isYearly, isTrue);
  });
  test('set-aside rounds up: 24,000 -> 2,000; 1,000.01 -> 83.34', () {
    expect(monthlySetAside(Commitment(id: 'p', kind: CommitmentKind.premium, amount: 2400000, yearlyDate: DateTime(2027, 3, 15), start: DateTime(2026, 1, 1))), 200000);
    expect(monthlySetAside(Commitment(id: 'q', kind: CommitmentKind.yearly, amount: 100001, yearlyDate: DateTime(2027, 3, 15), start: DateTime(2026, 1, 1))), 8334);
  });
}
