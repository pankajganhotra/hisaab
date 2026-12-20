import 'dates.dart';
import 'money.dart';
import 'pay_cycle.dart';

enum IncomeKind { salary, side, freelance, rent, interest, bonus }

class SalaryBreakdown {
  final Paise gross, pf, professionalTax, tds, other;
  const SalaryBreakdown(
      {required this.gross, this.pf = 0, this.professionalTax = 0, this.tds = 0, this.other = 0});
  Paise get net => gross - pf - professionalTax - tds - other;
}

/// One version of an income source; a hike is a new version with the same [id].
class IncomeSource {
  final String id;
  final String name;
  final IncomeKind kind;
  final bool variable;
  final Paise expected;
  final int expectedDay;
  final DateTime effectiveFrom;
  final SalaryBreakdown? breakdown;
  const IncomeSource({
    required this.id,
    required this.name,
    required this.kind,
    required this.variable,
    required this.expected,
    required this.expectedDay,
    required this.effectiveFrom,
    this.breakdown,
  });
}

/// Income the cycle can count on. Fixed: the version in effect on the cycle's payday (a hike starts next cycle).
/// Variable: lowest of the last 3 actuals (oldest first in [pastActuals]); none → 0.
Paise expectedIncome(List<IncomeSource> sources, PayCycle cycle,
    {Map<String, List<Paise>> pastActuals = const {}}) {
  final current = <String, IncomeSource>{};
  for (final s in sources) {
    if (daysBetween(s.effectiveFrom, cycle.start) < 0) continue;
    final prev = current[s.id];
    if (prev == null || s.effectiveFrom.isAfter(prev.effectiveFrom)) current[s.id] = s;
  }
  var total = 0;
  for (final s in current.values) {
    if (s.variable) {
      final past = pastActuals[s.id] ?? const <Paise>[];
      if (past.isEmpty) continue;
      total += past.skip(past.length > 3 ? past.length - 3 : 0).reduce((a, b) => a < b ? a : b);
    } else {
      total += s.expected;
    }
  }
  return total;
}
