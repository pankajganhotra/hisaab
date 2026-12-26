import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hisaab_engine/hisaab_engine.dart';

/// The four Plan inputs, in paise (payday is a day of month).
class PlanInputs {
  const PlanInputs({this.income = 0, this.fixed = 0, this.savings = 0, this.payday = 1});
  final Paise income, fixed, savings;
  final int payday;

  bool get isSet => income > 0;

  PlanInputs copyWith({Paise? income, Paise? fixed, Paise? savings, int? payday}) => PlanInputs(
    income: income ?? this.income,
    fixed: fixed ?? this.fixed,
    savings: savings ?? this.savings,
    payday: payday ?? this.payday,
  );

  String encode() => '$income,$fixed,$savings,$payday';

  static PlanInputs? decode(String? s) {
    final p = s?.split(',').map(int.tryParse).toList();
    if (p == null || p.length != 4 || p.contains(null)) return null;
    return PlanInputs(income: p[0]!, fixed: p[1]!, savings: p[2]!, payday: p[3]!.clamp(1, 31));
  }
}

abstract class PlanStore {
  Future<PlanInputs?> load();
  Future<void> save(PlanInputs v);
}

/// Stays on the phone, in the same keystore-backed storage as the database key.
class SecurePlanStore implements PlanStore {
  const SecurePlanStore();
  static const _k = 'plan_inputs';

  @override
  Future<PlanInputs?> load() async {
    try {
      return PlanInputs.decode(await const FlutterSecureStorage().read(key: _k));
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> save(PlanInputs v) async {
    // Not swallowed: the screen tells the person it was not saved.
    await const FlutterSecureStorage().write(key: _k, value: v.encode());
  }
}

class MemoryPlanStore implements PlanStore {
  MemoryPlanStore([this.value]);
  PlanInputs? value;
  @override
  Future<PlanInputs?> load() async => value;
  @override
  Future<void> save(PlanInputs v) async => value = v;
}

class PlanResult {
  const PlanResult(this.cycle, this.allowance, this.safeToday, this.shortfall, this.daysLeft);
  final PayCycle cycle;
  final Paise allowance, safeToday;
  final bool shortfall;
  final int daysLeft;
}

PlanResult computePlan(PlanInputs i, DateTime today) {
  final cycle = cycleFor(today, payday: i.payday.clamp(1, 31));
  final since = DateTime(2000);
  final plan = planCycle(
    cycle: cycle,
    income: [
      IncomeSource(
        id: 'salary',
        name: 'Salary',
        kind: IncomeKind.salary,
        variable: false,
        expected: i.income,
        expectedDay: i.payday,
        effectiveFrom: since,
      ),
    ],
    commitments: [
      if (i.fixed > 0)
        Commitment(
          id: 'fixed',
          kind: CommitmentKind.emi,
          amount: i.fixed,
          monthlyDay: cycle.start.day,
          start: since,
        ),
    ],
    savingsTarget: i.savings,
  );
  final state = spendState(
    plan: plan,
    spent: 0,
    today: today,
    liquidSavings: 0,
    emergencyFloor: 0,
  );
  return PlanResult(cycle, plan.allowance, state.safeToday, plan.shortfall, cycle.daysLeft(today));
}
