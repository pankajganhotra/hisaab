import 'dates.dart';
import 'money.dart';
import 'pay_cycle.dart';

enum CommitmentKind { emi, rd, sip, premium, rent, subscription, yearly }

/// A fixed outflow: monthly on [monthlyDay], or once a year on [yearlyDate]'s day and month.
class Commitment {
  final String id;
  final CommitmentKind kind;
  final Paise amount;
  final int? monthlyDay;
  final DateTime? yearlyDate;
  final DateTime start;
  final DateTime? end;
  Commitment({
    required this.id,
    required this.kind,
    required this.amount,
    this.monthlyDay,
    this.yearlyDate,
    required this.start,
    this.end,
  }) {
    if ((monthlyDay == null) == (yearlyDate == null)) {
      throw ArgumentError('Give exactly one of monthlyDay or yearlyDate');
    }
  }
  bool get isYearly => yearlyDate != null;

  bool activeOn(DateTime d) =>
      daysBetween(start, d) >= 0 && (end == null || daysBetween(d, end!) >= 0);
}

class Due {
  final Commitment commitment;
  final DateTime date;
  const Due(this.commitment, this.date);
}

/// Payments falling inside [cycle]. A long cycle can hold two of the same monthly
/// commitment (e.g. 26 Feb–30 Mar with day 28); both are real outflows, so both are listed.
List<Due> duesIn(PayCycle cycle, List<Commitment> all) {
  final dues = <Due>[];
  for (final c in all) {
    final candidates = <DateTime>{
      for (final m in [DateTime(cycle.start.year, cycle.start.month), DateTime(cycle.end.year, cycle.end.month)])
        c.isYearly
            ? clampedDate(m.year, c.yearlyDate!.month, c.yearlyDate!.day)
            : clampedDate(m.year, m.month, c.monthlyDay!),
    };
    for (final d in candidates.toList()..sort()) {
      if (cycle.contains(d) && c.activeOn(d)) dues.add(Due(c, d));
    }
  }
  return dues;
}

/// Monthly amount to put aside for a yearly commitment, rounded up so the bucket is never short.
Paise monthlySetAside(Commitment yearly) => (yearly.amount + 11) ~/ 12;
