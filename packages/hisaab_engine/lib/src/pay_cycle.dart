import 'dates.dart';

/// A budget month: payday to the day before the next payday (end inclusive).
class PayCycle {
  final DateTime start;
  final DateTime end;
  const PayCycle(this.start, this.end);

  int get days => daysBetween(start, end) + 1;

  /// Days left including [today], clamped to 1..days.
  int daysLeft(DateTime today) {
    if (daysBetween(start, today) < 0) return days;
    return (daysBetween(today, end) + 1).clamp(1, days);
  }

  bool contains(DateTime d) => daysBetween(start, d) >= 0 && daysBetween(d, end) >= 0;

  @override
  String toString() => 'PayCycle($start..$end)';
}

/// Payday in a month: day clamped to month end, then back over Sat/Sun/holidays.
DateTime paydayIn(int year, int month, int payday, {Set<DateTime> holidays = const {}}) {
  final hol = holidays.map(dateOnly).toSet();
  var d = clampedDate(year, month, payday);
  while (d.weekday == DateTime.saturday || d.weekday == DateTime.sunday || hol.contains(d)) {
    d = addDays(d, -1);
  }
  return d;
}

PayCycle cycleFor(DateTime date, {required int payday, Set<DateTime> holidays = const {}}) {
  final day = dateOnly(date);
  DateTime pay(int monthOffset) =>
      paydayIn(day.year, day.month + monthOffset, payday, holidays: holidays);
  // Latest payday on or before [day]; a moved payday can fall in the previous month.
  var offset = 1;
  while (daysBetween(pay(offset), day) < 0) {
    offset--;
  }
  return PayCycle(pay(offset), addDays(pay(offset + 1), -1));
}
