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
    _store.save(v).then((_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saved')));
    }, onError: (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Couldn't save your plan on this phone. It will reset when you close the app.")));
      }
    });
  }

  String _rupees(Paise p) => p == 0 ? '' : (p % 100 == 0 ? '${p ~/ 100}' : (p / 100).toStringAsFixed(2));

  Future<void> _edit(String key, String title, Paise? money, int? day, void Function(String) apply) async {
    final c = TextEditingController(text: day?.toString() ?? _rupees(money ?? 0));
    final focus = FocusNode();
    String? error;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(HisaabSize.rSheet))),
      builder: (ctx) => StatefulBuilder(builder: (ctx, setSheet) => Padding(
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
              focusNode: focus,
              autofocus: true,
              keyboardType: TextInputType.number,
              style: Theme.of(ctx).textTheme.bodyLarge,
              decoration: InputDecoration(labelText: day != null ? 'Day of month' : 'Amount in rupees', errorText: error),
            ),
            const SizedBox(height: 16),
            FilledButton(
              key: const Key('planSave'),
              onPressed: () {
                final e = _mistake(c.text, isDay: day != null);
                if (e != null) {
                  setSheet(() => error = e);
                  focus.requestFocus();
                  return;
                }
                apply(c.text);
                Navigator.pop(ctx);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      )),
    );
    focus.dispose();
  }

  /// The mistake in plain words, or null when fine. Empty money is allowed (clears it).
  String? _mistake(String s, {required bool isDay}) {
    final t = s.trim();
    if (isDay) {
      final d = int.tryParse(t);
      return (d == null || d < 1 || d > 31) ? 'Enter a day from 1 to 31' : null;
    }
    if (t.isEmpty) return null;
    try {
      return rupeesToPaise(t) < 0 ? 'Enter an amount, like 45,000' : null;
    } on FormatException {
      return 'Enter an amount in rupees, like 45,000';
    }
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
        child: Row(children: [
          Expanded(child: Text(label, style: text.bodyLarge)),
          Text(value, style: text.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(width: 10),
          Icon(Icons.edit_outlined, size: 20, color: slate, semanticLabel: 'Edit $label'),
        ]),
      ),
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Plan')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: ArcGauge(
              parts: [r.daysLeft],
              total: r.cycle.days,
              child: Column(children: [
                Text(r.shortfall ? 'Short this month' : 'Safe to spend today', textAlign: TextAlign.center, style: text.bodyLarge?.copyWith(color: slate)),
                const SizedBox(height: 4),
                Money(formatInr(r.safeToday), textKey: const Key('safeToday'), size: 60, color: r.shortfall ? hc(context).loss : null),
                const SizedBox(height: 6),
                Text('${r.daysLeft} ${r.daysLeft == 1 ? 'day' : 'days'} left', style: text.bodyMedium?.copyWith(color: slate)),
              ]),
            ),
          ),
          const SectionHead('This pay cycle'),
          Panel(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(children: [
              row('Monthly income', formatInr(_in.income), 'edit-income', () => _edit('income', 'Monthly income', _in.income, null, (s) => _set(_in.copyWith(income: _money(s))))),
              row('Fixed payments', formatInr(_in.fixed), 'edit-fixed', () => _edit('fixed', 'Fixed payments: EMIs, rent, RDs', _in.fixed, null, (s) => _set(_in.copyWith(fixed: _money(s))))),
              row('Savings target', formatInr(_in.savings), 'edit-savings', () => _edit('savings', 'Savings target', _in.savings, null, (s) => _set(_in.copyWith(savings: _money(s))))),
              row('Payday', 'Day ${_in.payday}', 'edit-payday', () => _edit('payday', 'Payday (day of month)', null, _in.payday, (s) => _set(_in.copyWith(payday: (int.tryParse(s) ?? 1).clamp(1, 31))))),
              Divider(height: 17, indent: 22, endIndent: 22, color: hc(context).rule),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 10, 22, 14),
                child: Row(children: [
                  Expanded(child: Text('Left to spend', style: text.titleMedium)),
                  Text(formatInr(r.allowance), key: const Key('allowance'), style: text.headlineSmall?.copyWith(color: scheme.primary)),
                ]),
              ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
            child: Text('$range. Arithmetic on the figures you typed. Not advice.', style: text.bodyMedium?.copyWith(color: slate)),
          ),
        ],
      ),
    );
  }
}
