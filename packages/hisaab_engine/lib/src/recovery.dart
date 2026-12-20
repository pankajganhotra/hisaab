import 'dates.dart';
import 'money.dart';

/// Takes back [overspent] from the next [cycles] allowances (1–3, user's choice).
List<Paise> recoverySchedule(Paise overspent, int cycles) {
  if (cycles < 1 || cycles > 3) throw ArgumentError.value(cycles, 'cycles', 'must be 1 to 3');
  return splitEvenly(overspent, cycles);
}

/// Late = not received by 2 days after the expected day.
bool salaryLate({required DateTime expected, required DateTime today, required bool received}) =>
    !received && daysBetween(expected, today) >= 2;

/// Days the balance covers commitments for (used by the late-salary alert).
int daysCovered({required Paise balance, required Paise commitmentsPerCycle, required int cycleDays}) {
  if (commitmentsPerCycle <= 0) return 9999;
  if (balance <= 0) return 0;
  return balance * cycleDays ~/ commitmentsPerCycle;
}
