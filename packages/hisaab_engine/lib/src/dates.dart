/// Date-only helpers (calendar arithmetic, no DST drift).
DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

int daysBetween(DateTime a, DateTime b) =>
    DateTime.utc(b.year, b.month, b.day).difference(DateTime.utc(a.year, a.month, a.day)).inDays;

DateTime addDays(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);

int lastDayOf(int year, int month) => DateTime(year, month + 1, 0).day;

/// Date in [year]/[month] with [day] clamped to the month's last day.
DateTime clampedDate(int year, int month, int day) {
  final first = DateTime(year, month); // normalises month overflow
  return DateTime(first.year, first.month, day.clamp(1, lastDayOf(first.year, first.month)));
}
