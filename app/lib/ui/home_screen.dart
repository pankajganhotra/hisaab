import 'package:hisaab_engine/hisaab_engine.dart';
import 'package:material_ui/material_ui.dart';

import '../db/repo.dart';
import '../main.dart' show planRoute;
import '../plan_store.dart';
import '../portfolio/cas_store.dart';
import 'add_sheet.dart';
import 'cas_import_screen.dart';
import 'holdings_screen.dart';
import 'lock_gate.dart';
import 'theme.dart';
import 'trend_chart.dart';
import 'widgets.dart';

const classLabels = {
  AssetClass.mf: 'Mutual funds',
  AssetClass.stock: 'Stocks',
  AssetClass.fd: 'Fixed deposits',
  AssetClass.rd: 'Recurring deposits',
  AssetClass.epf: 'EPF',
  AssetClass.ppf: 'PPF',
  AssetClass.nps: 'NPS',
  AssetClass.gold: 'Gold',
  AssetClass.property: 'Property',
  AssetClass.cash: 'Cash / bank',
  AssetClass.other: 'Other',
};

const _months = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.repo, this.today, this.plans = const SecurePlanStore()});
  final HisaabRepo repo;
  final DateTime? today;
  final PlanStore plans;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<HomeData> _data = _load();
  late Future<PlanInputs?> _plan = widget.plans.load();
  DateTime get _today => widget.today ?? DateTime.now();
  Future<HomeData> _load() => widget.repo.home(_today);

  Future<void> _add() async {
    final added = await showAddSheet(context, widget.repo, widget.today);
    if (added == true) {
      final next = _load();
      setState(() {
        _data = next;
      });
    }
  }

  Future<void> _import() async {
    await Navigator.push(context, MaterialPageRoute<bool>(
      builder: (_) => CasImportScreen(store: CasStore(widget.repo.db))));
    if (mounted) _funds();
  }

  void _funds() => Navigator.push(context, MaterialPageRoute<void>(
    builder: (_) => HoldingsScreen(
      data: loadPortfolio(CasStore(widget.repo.db), NavFeed()),
      onImport: _import,
    )));

  Future<void> _openPlan() async {
    await Navigator.push(context, planRoute(store: widget.plans, today: widget.today));
    if (mounted) {
      setState(() {
        _plan = widget.plans.load();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final c = hc(context);
    final slate = scheme.onSurfaceVariant;
    final big = MediaQuery.textScalerOf(context).scale(16) >= 24;
    return Scaffold(
      body: SafeArea(
        child: FutureBuilder<HomeData>(
          future: _data,
          builder: (ctx, s) {
            if (!s.hasData) return const SizedBox();
            final d = s.data!;
            final w = d.worth;
            final change = changeSincePrevious(d.trend);
            final sorted = [...d.trend]..sort((a, b) => a.month.compareTo(b.month));
            final prevMonth = sorted.length > 1 ? _months[int.parse(sorted[sorted.length - 2].month.substring(5)) - 1] : '';
            final total = w.assets == 0 ? 1 : w.assets;
            final rows = w.byClass.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
            final ramp = c.ramp;
            Color dot(int i) => ramp[i < 5 ? i : (i == 5 ? 5 : 6)];
            String pct(int v) => '${(v * 100 / total).round()}%';

            Widget sumLine(String label, Widget value) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: big
                  ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label, style: text.bodyLarge?.copyWith(color: slate)), value])
                  : Row(children: [Expanded(child: Text(label, style: text.bodyLarge?.copyWith(color: slate))), value]),
            );
            Widget sum(String label, String v, Key k, {bool minus = false}) => sumLine(
              label,
              Text(minus ? '− $v' : v, key: k, style: text.bodyLarge?.copyWith(fontWeight: FontWeight.w500)),
            );

            Widget bigClass(MapEntry<AssetClass, int> e, int i) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [Dot(dot(i)), const SizedBox(width: 8), Flexible(child: Text(classLabels[e.key]!, style: text.bodyLarge?.copyWith(fontWeight: FontWeight.w500)))]),
                const SizedBox(height: 4),
                Money(formatInr(e.value), size: 30),
                Text('${pct(e.value)} of what you own', style: text.bodyMedium?.copyWith(color: slate)),
              ],
            );

            final head = rows.take(2).toList();
            final rest = rows.skip(2).toList();
            final summary = 'Net worth ${formatInr(w.net)}'
                '${change == null ? '' : ', ${change >= 0 ? 'up' : 'down'} ${formatInr(change.abs())} since $prevMonth'}';
            return ListView(
              padding: EdgeInsets.only(bottom: big ? 24 : 112),
              children: [
                SizedBox(
                  height: HisaabSize.topBar,
                  child: Padding(
                    padding: const EdgeInsets.only(left: HisaabSize.gutter, right: 8),
                    child: Row(children: [
                      Expanded(child: Text('Hisaab', style: text.headlineSmall?.copyWith(fontSize: 22, fontVariations: const [FontVariation('opsz', 48), FontVariation('wght', 600)]))),
                      IconButton(
                        tooltip: 'Lock now',
                        iconSize: 24,
                        constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                        icon: const Icon(Icons.lock_outline),
                        onPressed: () => LockGate.lockNow(context),
                      ),
                    ]),
                  ),
                ),
                Stack(
                  children: [
                    const Positioned(left: 0, right: 0, top: -70, height: 380, child: Guilloche(cx: 290, cy: 215, radius: 150)),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(HisaabSize.gutter, 8, HisaabSize.gutter, 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Net worth on ${_today.day} ${_months[_today.month - 1]}', style: text.bodyLarge?.copyWith(color: slate, fontWeight: FontWeight.w500)),
                          const SizedBox(height: 14),
                          sum('You own', formatInr(w.assets), const Key('own')),
                          sum('You owe', formatInr(w.liabilities), const Key('owe'), minus: true),
                          const SizedBox(height: 8),
                          Container(height: 1, color: scheme.onSurface),
                          const SizedBox(height: 10),
                          Semantics(
                            label: summary,
                            excludeSemantics: true,
                            child: Money(formatInr(w.net), textKey: const Key('netWorth'), size: 70),
                          ),
                          const SizedBox(height: 12),
                          const DoubleRule(),
                          const SizedBox(height: 12),
                          if (change != null)
                            Row(children: [
                              Icon(change >= 0 ? Icons.arrow_upward : Icons.arrow_downward, size: 18, color: change >= 0 ? c.gain : c.loss),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  '${formatInr(change.abs())} since $prevMonth',
                                  key: const Key('change'),
                                  style: text.bodyLarge?.copyWith(color: change >= 0 ? c.gain : c.loss, fontWeight: FontWeight.w600),
                                ),
                              ),
                            ]),
                          const SizedBox(height: 14),
                          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Icon(Icons.shield_outlined, size: 22, color: slate),
                            const SizedBox(width: 10),
                            Expanded(child: Text('From ${d.entries} entries you typed. Nothing leaves this phone.', style: text.bodyLarge)),
                          ]),
                        ],
                      ),
                    ),
                  ],
                ),
                FutureBuilder<PlanInputs?>(
                  future: _plan,
                  builder: (_, ps) {
                    final p = ps.data;
                    if (ps.connectionState != ConnectionState.done) return const SizedBox();
                    if (p == null || !p.isSet) {
                      return InkWell(
                        onTap: _openPlan,
                        child: Container(
                          constraints: const BoxConstraints(minHeight: HisaabSize.rowMin),
                          margin: const EdgeInsets.only(top: 28),
                          padding: const EdgeInsets.symmetric(horizontal: HisaabSize.gutter, vertical: 10),
                          decoration: BoxDecoration(border: Border.symmetric(horizontal: BorderSide(color: c.rule))),
                          child: Row(children: [
                            Expanded(child: Text('Set up your plan to see what you can spend each day', style: text.bodyLarge)),
                            Icon(Icons.chevron_right, color: slate),
                          ]),
                        ),
                      );
                    }
                    final r = computePlan(p, _today);
                    return Padding(
                      padding: const EdgeInsets.fromLTRB(12, 28, 12, 0),
                      child: Material(
                        color: c.neelWash,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(HisaabSize.rSheet)),
                        child: InkWell(
                          key: const Key('safePanel'),
                          customBorder: RoundedRectangleBorder(borderRadius: BorderRadius.circular(HisaabSize.rSheet)),
                          onTap: _openPlan,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(24, 22, 20, 22),
                            child: Row(children: [
                              Expanded(
                                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Text('Safe to spend today', style: text.bodyLarge?.copyWith(color: c.neelDeep, fontWeight: FontWeight.w600)),
                                  const SizedBox(height: 4),
                                  Money(formatInr(r.safeToday), size: 46, color: c.neelDeep),
                                  const SizedBox(height: 4),
                                  Text('${formatInr(r.allowance)} for this pay cycle, ${r.daysLeft} days left', style: text.bodyLarge),
                                ]),
                              ),
                              const SizedBox(width: 12),
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(color: scheme.surfaceContainerLowest, shape: BoxShape.circle),
                                child: Icon(Icons.chevron_right, color: scheme.primary),
                              ),
                            ]),
                          ),
                        ),
                      ),
                    );
                  },
                ),
                _section(text, slate, 'This year', 'Jan to Dec'),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: HisaabSize.gutter),
                  child: SizedBox(
                    height: 150,
                    child: TrendChart(points: d.trend, color: scheme.primary, labelStyle: text.bodyMedium!),
                  ),
                ),
                _section(text, slate, 'What you own', formatInr(w.assets)),
                if (rows.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: HisaabSize.gutter),
                    child: Text('Nothing yet. Tap Add to enter your first asset.', style: text.bodyLarge),
                  )
                else ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: HisaabSize.gutter),
                    child: ClassBar(
                      values: [for (final e in rows) e.value],
                      label: 'What you own: ${[for (final e in rows) '${classLabels[e.key]} ${pct(e.value)}'].join(', ')}',
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(HisaabSize.gutter, 22, HisaabSize.gutter, 6),
                    child: big || head.length < 2
                        ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            for (var i = 0; i < head.length; i++) ...[if (i > 0) const SizedBox(height: 14), bigClass(head[i], i)],
                          ])
                        : IntrinsicHeight(
                            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                              Expanded(child: bigClass(head[0], 0)),
                              Container(width: 1, margin: const EdgeInsets.symmetric(horizontal: 18), color: c.rule),
                              Expanded(child: bigClass(head[1], 1)),
                            ]),
                          ),
                  ),
                  if (rest.isNotEmpty) const SizedBox(height: 12),
                  for (var i = 0; i < rest.length; i++)
                    MoneyRow(name: classLabels[rest[i].key]!, value: formatInr(rest[i].value), pct: pct(rest[i].value), dot: dot(i + 2)),
                  if (rest.isNotEmpty) Container(height: 1, color: c.rule),
                ],
                if (w.liabilities > 0) ...[
                  _section(text, slate, 'What you owe', formatInr(w.liabilities)),
                  for (final l in d.loans)
                    MoneyRow(
                      name: l.name,
                      value: formatInr(l.outstanding),
                      sub: l.emi == null ? null : 'EMI ${formatInr(l.emi!)} a month',
                    ),
                  Container(height: 1, color: c.rule),
                ],
                if (big) Padding(padding: const EdgeInsets.fromLTRB(16, 24, 16, 0), child: _nav()),
              ],
            );
          },
        ),
      ),
      bottomNavigationBar: null,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: big
          ? null
          : Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 4), child: _nav()),
    );
  }

  Widget _nav() => CapsuleNav(onFunds: _funds, onPlan: _openPlan, onAdd: _add);

  Widget _section(TextTheme text, Color slate, String title, String trailing) => Padding(
    padding: const EdgeInsets.fromLTRB(HisaabSize.gutter, 40, HisaabSize.gutter, 14),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Expanded(child: Text(title, style: text.headlineSmall?.copyWith(fontSize: 24, fontVariations: const [FontVariation('opsz', 48), FontVariation('wght', 500)]))),
        Text(trailing, style: text.bodyLarge?.copyWith(color: slate)),
      ],
    ),
  );
}
