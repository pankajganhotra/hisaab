import 'commitments.dart';
import 'money.dart';
import 'plan.dart';

class Goal {
  final String id;
  final String name;
  final Paise target;
  final DateTime targetDate;
  final Paise saved;
  const Goal({required this.id, required this.name, required this.target, required this.targetDate, required this.saved});

  /// Remaining ÷ calendar months left (at least 1), rounded up; never negative.
  Paise monthlyNeeded(DateTime today) {
    final remaining = target - saved;
    if (remaining <= 0) return 0;
    var months = (targetDate.year - today.year) * 12 + targetDate.month - today.month;
    if (months < 1) months = 1;
    return (remaining + months - 1) ~/ months;
  }
}

enum SplitKind { commitment, setAside, savings, goal, allowance }

class SplitLine {
  final SplitKind kind;
  final String label;
  final Paise amount;
  const SplitLine(this.kind, this.label, this.amount);
  @override
  String toString() => '$label=$amount';
}

class SalarySplit {
  final List<SplitLine> lines;

  /// Amount the salary could not fund (commitments, set-asides, savings, goals).
  final Paise shortfall;
  const SalarySplit(this.lines, this.shortfall);
}

/// Salary-day split: commitments (earliest due first), set-asides, savings, goals,
/// then the rest as allowance. Lines always sum to [received].
SalarySplit splitSalary({
  required Paise received,
  required MonthPlan plan,
  required List<Due> dues,
  required List<Goal> goals,
  required DateTime today,
}) {
  final monthly = dues.where((d) => !d.commitment.isYearly).toList()
    ..sort((a, b) => a.date.compareTo(b.date));
  final wanted = <(SplitKind, String, Paise)>[
    for (final d in monthly) (SplitKind.commitment, d.commitment.id, d.commitment.amount),
    if (plan.setAsides > 0) (SplitKind.setAside, 'Yearly set-aside', plan.setAsides),
    if (plan.savingsTarget > 0) (SplitKind.savings, 'Savings', plan.savingsTarget),
    for (final g in goals) (SplitKind.goal, g.name, g.monthlyNeeded(today)),
  ];
  var left = received;
  var short = 0;
  final lines = <SplitLine>[];
  for (final (kind, label, amount) in wanted) {
    final paid = amount <= left ? amount : (left > 0 ? left : 0);
    left -= paid;
    short += amount - paid;
    lines.add(SplitLine(kind, label, paid));
  }
  lines.add(SplitLine(SplitKind.allowance, 'Allowance', left > 0 ? left : 0));
  return SalarySplit(lines, short);
}

/// Splits extra income by whole percents (must sum to 100); remainder to the first part.
List<Paise> splitExtra(Paise amount, List<int> percents) {
  if (percents.isEmpty || percents.fold(0, (a, b) => a + b) != 100 || percents.any((p) => p < 0)) {
    throw ArgumentError.value(percents, 'percents', 'must be non-negative and sum to 100');
  }
  final parts = [for (final p in percents) amount * p ~/ 100];
  parts[0] += amount - parts.fold(0, (a, b) => a + b);
  return parts;
}
