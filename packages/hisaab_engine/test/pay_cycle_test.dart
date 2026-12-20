import 'package:hisaab_engine/hisaab_engine.dart';
import 'package:test/test.dart';

void main() {
  test('payday 31 in February clamps to the 28th', () {
    expect(paydayIn(2027, 2, 31), DateTime(2027, 2, 26)); // 28 Feb 2027 is Sunday -> Friday 26
  });
  test('payday 31 in a 30-day month uses the 30th', () {
    expect(paydayIn(2027, 4, 31), DateTime(2027, 4, 30)); // Friday
  });
  test('cycle runs payday to the day before next payday', () {
    final c = cycleFor(DateTime(2027, 1, 10), payday: 7);
    expect(c.start, DateTime(2027, 1, 7));
    expect(c.end, DateTime(2027, 2, 4)); // 7 Feb 2027 is Sunday -> payday Fri 5 Feb
    expect(c.days, 29);
  });
  test('date before this month\'s payday belongs to last month\'s cycle', () {
    final c = cycleFor(DateTime(2027, 1, 3), payday: 7);
    expect(c.start, DateTime(2026, 12, 7));
    expect(c.end, DateTime(2027, 1, 6));
  });
  test('payday moved back into the previous month starts the cycle there', () {
    // 1 Aug 2027 is Sunday -> payday Fri 30 Jul
    final c = cycleFor(DateTime(2027, 7, 31), payday: 1);
    expect(c.start, DateTime(2027, 7, 30));
  });
  test('holiday moves payday back', () {
    expect(paydayIn(2027, 1, 26, holidays: {DateTime(2027, 1, 26)}), DateTime(2027, 1, 25));
  });
  test('daysLeft counts today and never hits zero', () {
    final c = cycleFor(DateTime(2027, 1, 10), payday: 7);
    expect(c.daysLeft(c.start), 29);
    expect(c.daysLeft(c.end), 1);
    expect(c.daysLeft(c.end.add(const Duration(days: 5))), 1);
    expect(c.daysLeft(DateTime(2026, 12, 1)), 29);
    expect(c.contains(DateTime(2027, 2, 4)), isTrue);
    expect(c.contains(DateTime(2027, 2, 5)), isFalse);
  });
}
