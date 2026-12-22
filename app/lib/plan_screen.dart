import 'package:material_ui/material_ui.dart';
import 'package:hisaab_engine/hisaab_engine.dart';

/// First screen: monthly income, fixed payments and savings in, allowance and safe-to-spend out.
class PlanScreen extends StatefulWidget {
  const PlanScreen({super.key, this.today});
  final DateTime? today;

  @override
  State<PlanScreen> createState() => _PlanScreenState();
}

class _PlanScreenState extends State<PlanScreen> {
  final _income = TextEditingController();
  final _fixed = TextEditingController();
  final _savings = TextEditingController();
  final _payday = TextEditingController(text: '1');

  Paise _read(TextEditingController c) {
    try {
      return c.text.trim().isEmpty ? 0 : rupeesToPaise(c.text);
    } on FormatException {
      return 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final today = widget.today ?? DateTime.now();
    final payday = (int.tryParse(_payday.text) ?? 1).clamp(1, 31);
    final cycle = cycleFor(today, payday: payday);
    final since = DateTime(2000);
    final plan = planCycle(
      cycle: cycle,
      income: [
        IncomeSource(
          id: 'salary',
          name: 'Salary',
          kind: IncomeKind.salary,
          variable: false,
          expected: _read(_income),
          expectedDay: payday,
          effectiveFrom: since,
        ),
      ],
      commitments: [
        if (_read(_fixed) > 0)
          Commitment(
            id: 'fixed',
            kind: CommitmentKind.emi,
            amount: _read(_fixed),
            monthlyDay: cycle.start.day,
            start: since,
          ),
      ],
      savingsTarget: _read(_savings),
    );
    final state = spendState(
      plan: plan,
      spent: 0,
      today: today,
      liquidSavings: 0,
      emergencyFloor: 0,
    );
    final text = Theme.of(context).textTheme;

    Widget field(String label, TextEditingController c) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: c,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        onChanged: (_) => setState(() {}),
      ),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Hisaab')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          field('Monthly income (₹)', _income),
          field('Fixed payments: EMIs, rent, RDs (₹)', _fixed),
          field('Savings target (₹)', _savings),
          field('Payday (day of month)', _payday),
          const SizedBox(height: 8),
          Text(
            plan.shortfall ? 'Short this month' : 'Allowance this cycle',
            style: text.titleMedium,
          ),
          Text(
            formatInr(plan.allowance),
            key: const Key('allowance'),
            style: text.headlineMedium,
          ),
          const SizedBox(height: 12),
          Text('Safe to spend today', style: text.titleMedium),
          Text(
            formatInr(state.safeToday),
            key: const Key('safeToday'),
            style: text.headlineMedium,
          ),
          Text(
            '${cycle.daysLeft(today)} days left in this pay cycle',
            style: text.bodyLarge,
          ),
        ],
      ),
    );
  }
}
