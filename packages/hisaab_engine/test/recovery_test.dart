import 'package:hisaab_engine/hisaab_engine.dart';
import 'package:test/test.dart';

void main() {
  test('recovery spreads overspend over 1 to 3 cycles', () {
    expect(recoverySchedule(300000, 3), [100000, 100000, 100000]);
    expect(recoverySchedule(100000, 3), [33334, 33333, 33333]);
    expect(recoverySchedule(100000, 1), [100000]);
    expect(() => recoverySchedule(1, 4), throwsArgumentError);
    expect(() => recoverySchedule(1, 0), throwsArgumentError);
  });
  test('salary is late 2 days after the expected day', () {
    final exp = DateTime(2027, 6, 1);
    expect(salaryLate(expected: exp, today: DateTime(2027, 6, 2), received: false), isFalse);
    expect(salaryLate(expected: exp, today: DateTime(2027, 6, 3), received: false), isTrue);
    expect(salaryLate(expected: exp, today: DateTime(2027, 6, 9), received: true), isFalse);
  });
  test('days covered by the balance', () {
    expect(daysCovered(balance: 4300000, commitmentsPerCycle: 4300000, cycleDays: 30), 30);
    expect(daysCovered(balance: 1000, commitmentsPerCycle: 0, cycleDays: 30), 9999);
    expect(daysCovered(balance: -5, commitmentsPerCycle: 100, cycleDays: 30), 0);
  });
}
