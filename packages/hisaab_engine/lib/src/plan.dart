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
  final due = duesIn(cycle, commitments.where((c) => !c.isYearly).toList())
      .fold<Paise>(0, (s, d) => s + d.commitment.amount);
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
