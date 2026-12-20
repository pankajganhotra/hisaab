import 'commitments.dart';
import 'income.dart';
import 'money.dart';
import 'pay_cycle.dart';

/// Allowance = Income − Commitments(month) − Σ YearlyCost/12 − SavingsTarget.
class MonthPlan {
  final PayCycle cycle;
  final Paise income;
  final Paise commitments;
  final Paise setAsides;
  final Paise savingsTarget;
  final Paise allowance;
  const MonthPlan({
    required this.cycle,
    required this.income,
    required this.commitments,
    required this.setAsides,
    required this.savingsTarget,
    required this.allowance,
  });

  bool get shortfall => allowance < 0;

  /// Share of income taken by commitments and set-asides; no income with any outflow = 1.0+.
  double get commitmentShare {
    final out = commitments + setAsides;
    if (income <= 0) return out > 0 ? double.infinity : 0;
    return out / income;
  }

  bool get commitmentWarning => commitmentShare > 0.5;
}

MonthPlan planCycle({
  required PayCycle cycle,
  required List<IncomeSource> income,
  required List<Commitment> commitments,
  required Paise savingsTarget,
  Map<String, List<Paise>> pastActuals = const {},
}) {
  final inc = expectedIncome(income, cycle, pastActuals: pastActuals);
  // Commitments(month): each monthly commitment once per cycle, even when a moved payday
  // puts zero or two of its calendar dates inside this cycle.
  final withDue = duesIn(cycle, commitments.where((c) => !c.isYearly).toList()).map((d) => d.commitment).toSet();
  final due = commitments
      .where((c) => !c.isYearly && (withDue.contains(c) || (c.activeOn(cycle.start) && c.activeOn(cycle.end))))
      .fold<Paise>(0, (s, c) => s + c.amount);
  final aside = commitments
      .where((c) => c.isYearly && (c.activeOn(cycle.start) || c.activeOn(cycle.end)))
      .fold<Paise>(0, (s, c) => s + monthlySetAside(c));
  return MonthPlan(
    cycle: cycle,
    income: inc,
    commitments: due,
    setAsides: aside,
    savingsTarget: savingsTarget,
    allowance: inc - due - aside - savingsTarget,
  );
}
