import 'money.dart';
import 'plan.dart';

enum SpendLevel { green, amber, red }

class SpendState {
  final Paise safeToday;
  final SpendLevel level;
  final Paise overspent;

  /// How much more can come out of savings before touching the emergency floor.
  final Paise headroom;
  const SpendState({required this.safeToday, required this.level, required this.overspent, required this.headroom});
}

Paise defaultEmergencyFloor(Paise monthlyCommitments) => 3 * monthlyCommitments;

/// SafeToday = (Allowance − SpentSoFar) / DaysLeft. Amber at ≥ 80% spent or an
/// overshooting pace; red once spent > allowance (or the plan itself is short).
SpendState spendState({
  required MonthPlan plan,
  required Paise spent,
  required DateTime today,
  required Paise liquidSavings,
  required Paise emergencyFloor,
}) {
  final cycle = plan.cycle;
  final allowance = plan.allowance;
  final left = cycle.daysLeft(today);
  final elapsed = cycle.days - left + 1;
  final remaining = allowance - spent;
  // A short plan (negative allowance) is a shortfall, not overspending: count only real spend past zero.
  final over = spent - (allowance > 0 ? allowance : 0);
  final overspent = over > 0 ? over : 0;
  final headroom = liquidSavings - emergencyFloor - overspent;

  final SpendLevel level;
  if (plan.shortfall || spent > allowance) {
    level = SpendLevel.red;
  } else if (spent * 100 >= allowance * 80 || spent * cycle.days > allowance * elapsed) {
    level = SpendLevel.amber;
  } else {
    level = SpendLevel.green;
  }
  return SpendState(
    safeToday: remaining > 0 ? remaining ~/ left : 0,
    level: level,
    overspent: overspent,
    headroom: headroom > 0 ? headroom : 0,
  );
}
