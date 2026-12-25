import 'package:hisaab_engine/hisaab_engine.dart';
import 'package:material_ui/material_ui.dart';

import 'plan_store.dart';
import 'ui/theme.dart';
import 'ui/widgets.dart';

const _mon = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

/// Monthly income, fixed payments, savings and payday in; allowance and safe-to-spend out. Inputs are saved on the phone.
class PlanScreen extends StatefulWidget {
  const PlanScreen({super.key, this.today, this.store});
  final DateTime? today;
  final PlanStore? store;

  @override
  State<PlanScreen> createState() => _PlanScreenState();
}

class _PlanScreenState extends State<PlanScreen> {
  late final PlanStore _store = widget.store ?? MemoryPlanStore();
  PlanInputs _in = const PlanInputs();

  @override
  void initState() {
    super.initState();
    _store.load().then((v) {
      if (v != null && mounted) setState(() => _in = v);
    });
  }

  void _set(PlanInputs v) {
    setState(() => _in = v);
    _store.save(v);
  }

  String _rupees(Paise p) => p == 0 ? '' : (p % 100 == 0 ? '${p ~/ 100}' : (p / 100).toStringAsFixed(2));

  Future<void> _edit(String key, String title, Paise? money, int? day, void Function(String) apply) async {
    final c = TextEditingController(text: day?.toString() ?? _rupees(money ?? 0));
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(HisaabSize.rSheet))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(HisaabSize.gutter, 0, HisaabSize.gutter, 16 + MediaQuery.of(ctx).viewInsets.bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(ctx).textTheme.titleLarge),
            const SizedBox(height: 12),
            TextField(
              key: const Key('planField'),
              controller: c,
              autofocus: true,
              keyboardType: TextInputType.number,
              style: Theme.of(ctx).textTheme.bodyLarge,
              decoration: InputDecoration(labelText: day != null ? 'Day of month' : 'Amount in rupees'),
            ),
            const SizedBox(height: 16),
            FilledButton(
              key: const Key('planSave'),
              onPressed: () {
                apply(c.text);
                Navigator.pop(ctx);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  Paise _money(String s) {
    try {
      return s.trim().isEmpty ? 0 : rupeesToPaise(s);
    } on FormatException {
      return 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final today = widget.today ?? DateTime.now();
    final r = computePlan(_in, today);
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final slate = scheme.onSurfaceVariant;
    final cs = r.cycle.start, ce = r.cycle.end;
    final range = cs.month == ce.month
        ? '${cs.day} to ${ce.day} ${_mon[ce.month - 1]}'
        : '${cs.day} ${_mon[cs.month - 1]} to ${ce.day} ${_mon[ce.month - 1]}';

    Widget row(String label, String value, String k, VoidCallback edit) => InkWell(
      key: Key(k),
      onTap: edit,
      child: Container(
        constraints: const BoxConstraints(minHeight: 64),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
        decoration: k == 'edit-income' ? null : BoxDecoration(border: Border(top: BorderSide(color: hc(context).rule))),
        child: Row(children: [
          Expanded(child: Text(label, style: text.bodyLarge)),
          Text(value, style: text.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(width: 8),
          Icon(Icons.edit_outlined, size: 20, color: slate, semanticLabel: 'Edit $label'),
        ]),
      ),
    );
    String f(Paise p) => formatInr(p);
    return Scaffold(
      appBar: AppBar(title: const Text('Plan')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          NotePanel(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 24, 18, 26),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(r.shortfall ? 'Short this month' : 'Safe to spend today', style: panelTheme.textTheme.bodyLarge),
                      const SizedBox(height: 8),
                      Money(f(r.safeToday), textKey: const Key('safeToday'), size: 68, color: Colors.white),
                    ]),
                  ),
                  const SizedBox(width: 12),
                  CycleRing(left: r.daysLeft, days: r.cycle.days),
                ]),
                const SizedBox(height: 14),
                Text('${f(r.allowance)} for this pay cycle, $range. ${r.daysLeft} days left.', style: panelTheme.textTheme.bodyLarge),
              ]),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(HisaabSize.gutter, 36, HisaabSize.gutter, 12),
            child: Text('How we got there', style: text.headlineSmall?.copyWith(fontSize: 24)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Material(
              color: scheme.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(HisaabSize.rSheet),
              clipBehavior: Clip.antiAlias,
              child: Column(children: [
          row('Monthly income', f(_in.income), 'edit-income', () => _edit('income', 'Monthly income', _in.income, null, (s) => _set(_in.copyWith(income: _money(s))))),
          row('Fixed payments', f(_in.fixed), 'edit-fixed', () => _edit('fixed', 'Fixed payments: EMIs, rent, RDs', _in.fixed, null, (s) => _set(_in.copyWith(fixed: _money(s))))),
          row('Savings target', f(_in.savings), 'edit-savings', () => _edit('savings', 'Savings target', _in.savings, null, (s) => _set(_in.copyWith(savings: _money(s))))),
          row('Payday', 'Day ${_in.payday}', 'edit-payday', () => _edit('payday', 'Payday (day of month)', null, _in.payday, (s) => _set(_in.copyWith(payday: (int.tryParse(s) ?? 1).clamp(1, 31))))),
          Container(
            constraints: const BoxConstraints(minHeight: 64),
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
            color: hc(context).neelWash,
            child: Row(children: [
              Expanded(child: Text('For this cycle', style: text.bodyLarge?.copyWith(fontWeight: FontWeight.w700))),
              Text(f(r.allowance), key: const Key('allowance'), style: text.titleLarge),
            ]),
          ),
              ]),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(HisaabSize.gutter, 16, HisaabSize.gutter, 0),
            child: Text('Arithmetic on the figures you typed. Not advice.', style: text.bodyMedium?.copyWith(color: slate)),
          ),
        ],
      ),
    );
  }
}
