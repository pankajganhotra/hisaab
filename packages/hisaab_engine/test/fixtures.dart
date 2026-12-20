import 'package:hisaab_engine/hisaab_engine.dart';

/// 1–30 June 2027, exactly 30 days (1 Jul 2027 is a Thursday).
final c = cycleFor(DateTime(2027, 6, 1), payday: 1);
final _since = DateTime(2026, 1, 1);
final salary80k = IncomeSource(id: 'salary', name: 'Salary', kind: IncomeKind.salary, variable: false, expected: 8000000, expectedDay: 1, effectiveFrom: _since);
final emi = Commitment(id: 'emi', kind: CommitmentKind.emi, amount: 1800000, monthlyDay: 5, start: _since);
final rd = Commitment(id: 'rd', kind: CommitmentKind.rd, amount: 500000, monthlyDay: 10, start: _since);
final sip = Commitment(id: 'sip', kind: CommitmentKind.sip, amount: 500000, monthlyDay: 10, start: _since);
final rent = Commitment(id: 'rent', kind: CommitmentKind.rent, amount: 1500000, monthlyDay: 1, start: _since);
final yearly60k = Commitment(id: 'yearly', kind: CommitmentKind.yearly, amount: 6000000, yearlyDate: DateTime(2027, 11, 15), start: _since);
final workedCommitments = [emi, rd, sip, rent, yearly60k];
MonthPlan workedPlan({List<IncomeSource>? income}) =>
    planCycle(cycle: c, income: income ?? [salary80k], commitments: workedCommitments, savingsTarget: 1000000);
