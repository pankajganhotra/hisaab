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
import 'look.dart';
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

const _icons = {
  AssetClass.mf: Icons.pie_chart_rounded,
  AssetClass.stock: Icons.show_chart_rounded,
  AssetClass.fd: Icons.lock_clock_outlined,
  AssetClass.rd: Icons.event_repeat_outlined,
  AssetClass.epf: Icons.work_outline_rounded,
  AssetClass.ppf: Icons.savings_outlined,
  AssetClass.nps: Icons.elderly_outlined,
  AssetClass.gold: Icons.diamond_outlined,
  AssetClass.property: Icons.home_work_outlined,
  AssetClass.cash: Icons.account_balance_outlined,
  AssetClass.other: Icons.category_outlined,
};

const _months = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.repo, this.today, this.plans = const SecurePlanStore(), this.feed});
  final HisaabRepo repo;
  final DateTime? today;
  final PlanStore plans;
  final NavFeed? feed;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<HomeData> _data = _load();
  late Future<PlanInputs?> _plan = widget.plans.load();
  late final CasStore _store = CasStore(widget.repo.db);
  PortfolioData? _portfolio;
  DateTime get _today => widget.today ?? DateTime.now();
  Future<HomeData> _load() => widget.repo.home(_today);

  @override
  void initState() {
    super.initState();
    _refreshFunds();
  }

  /// Fetches the day's prices, then recounts, so Home never waits for the network.
  Future<void> _refreshFunds() async {
    try {
      final p = await loadPortfolio(_store, widget.feed ?? NavFeed());
      if (p == null || !mounted) return;
      final next = _load();
      await next;
      if (!mounted) return;
      setState(() {
        _portfolio = p;
        _data = next;
      });
    } catch (_) {} // Home keeps the last known figures
  }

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
    final saved = await Navigator.push(context, MaterialPageRoute<bool>(builder: (_) => CasImportScreen(store: _store)));
    if (saved != true || !mounted) return;
    _refreshFunds();
    _funds();
  }

  void _funds() => Navigator.push(context, MaterialPageRoute<void>(
    builder: (c) => HoldingsScreen(
      data: loadPortfolio(_store, widget.feed ?? NavFeed()),
      onImport: () {
        Navigator.pop(c);
        _import();
      },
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
    final t = Theme.of(context), text = t.textTheme, scheme = t.colorScheme;
    final c = hc(context);
    final slate = scheme.onSurfaceVariant;
    final big = bigText(context);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: FutureBuilder<HomeData>(
          future: _data,
          builder: (ctx, s) {
            if (s.hasError) return const Padding(padding: EdgeInsets.all(24), child: Text('Your figures could not be opened. Close the app and open it again.'));
            if (!s.hasData) return const SizedBox();
            final d = s.data!;
            final w = d.worth;
            final change = changeSincePrevious(d.trend);
            final sorted = [...d.trend]..sort((a, b) => a.month.compareTo(b.month));
            final prevMonth = sorted.length > 1 ? _months[int.parse(sorted[sorted.length - 2].month.substring(5)) - 1] : '';
            final total = w.assets == 0 ? 1 : w.assets;
            final rows = w.byClass.entries.where((e) => e.value > 0).toList()..sort((a, b) => b.value.compareTo(a.value));
            String pct(int v) => v * 100 < total ? 'Under 1%' : '${(v * 100 / total).round()}%';
            final fr = _portfolio?.returns();
            return ListView(
              padding: EdgeInsets.only(bottom: big ? 24 : 120),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 12, 0),
                  child: Row(children: [
                    Expanded(child: Text(appName, style: text.titleLarge)),
                    IconButton(
                      tooltip: t.brightness == Brightness.dark ? 'Light look' : 'Dark look',
                      constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                      icon: Icon(t.brightness == Brightness.dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined, color: slate),
                      onPressed: toggleLook,
                    ),
                    IconButton(
                      tooltip: 'Lock now',
                      constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                      icon: Icon(Icons.lock_outline_rounded, color: slate),
                      onPressed: () => LockGate.lockNow(context),
                    ),
                  ]),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: ArcGauge(
                    parts: [for (final e in rows) e.value],
                    child: Column(children: [
                      Text('Total assets', style: text.bodyLarge?.copyWith(color: slate)),
                      const SizedBox(height: 4),
                      Money(whole(w.assets), textKey: const Key('own'), size: 44),
                      const SizedBox(height: 6),
                      Text('${_today.day} ${_months[_today.month - 1]}', style: text.bodyMedium?.copyWith(color: slate)),
                    ]),
                  ),
                ),
                const SizedBox(height: 24),
                if (rows.isEmpty)
                  Panel(
                    onTap: _add,
                    child: Text('Nothing here yet. Start with your bank balance, a deposit or your home.', style: text.bodyLarge),
                  )
                else
                  Panel(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Column(children: [
                      for (final (i, e) in rows.indexed)
                        MoneyRow(
                          icon: _icons[e.key],
                          tint: c.ramp[i < c.ramp.length ? i : c.ramp.length - 1],
                          name: classLabels[e.key]!,
                          sub: pct(e.value),
                          value: whole(e.value),
                          valueSub: e.key == AssetClass.mf && fr?.gainPct != null ? signed(fr!.gainPct!) : null,
                          valueSubColor: e.key == AssetClass.mf && fr?.gainPct != null ? gainColor(context, fr!.gain!) : null,
                          onTap: e.key == AssetClass.mf ? _funds : null,
                        ),
                    ]),
                  ),
                const SizedBox(height: 12),
                Panel(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Net worth, after what you owe', style: text.bodyLarge?.copyWith(color: slate)),
                    const SizedBox(height: 4),
                    Money(whole(w.net), textKey: const Key('netWorth'), size: 36),
                    if (change != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        '${change >= 0 ? 'Up' : 'Down'} ${whole(change.abs())} since $prevMonth',
                        key: const Key('change'),
                        style: text.bodyMedium?.copyWith(color: gainColor(context, change), fontWeight: FontWeight.w600),
                      ),
                    ],
                    const SizedBox(height: 16),
                    SizedBox(
                      height: d.trend.length < 2 ? (big ? 110 : 44) : 160,
                      child: TrendChart(points: d.trend, color: scheme.primary, labelStyle: text.bodyMedium!.copyWith(color: slate)),
                    ),
                    Divider(height: 36, color: c.rule),
                    Wrap(alignment: WrapAlignment.spaceBetween, spacing: 16, children: [
                      Text('You owe', style: text.bodyLarge),
                      Text('− ${whole(w.liabilities)}', key: const Key('owe'), style: text.titleMedium),
                    ]),
                    for (final l in d.loans)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Wrap(alignment: WrapAlignment.spaceBetween, spacing: 16, children: [
                          Text(l.emi == null ? l.name : '${l.name}, ${whole(l.emi!)} a month', style: text.bodyMedium?.copyWith(color: slate)),
                          Text(whole(l.outstanding), style: text.bodyMedium?.copyWith(color: slate)),
                        ]),
                      ),
                  ]),
                ),
                const SizedBox(height: 12),
                FutureBuilder<PlanInputs?>(
                  future: _plan,
                  builder: (_, ps) {
                    final p = ps.data;
                    if (ps.connectionState != ConnectionState.done) return const SizedBox();
                    if (p == null || !p.isSet) {
                      return Panel(
                        onTap: _openPlan,
                        child: Row(children: [
                          Expanded(child: Text('Set up your plan to see what you can spend each day', style: text.bodyLarge)),
                          Icon(Icons.chevron_right, color: slate),
                        ]),
                      );
                    }
                    final r = computePlan(p, _today);
                    return Panel(
                      key: const Key('safePanel'),
                      onTap: _openPlan,
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Safe to spend today', style: text.bodyLarge?.copyWith(color: slate)),
                        const SizedBox(height: 4),
                        Money(whole(r.safeToday), size: 36, color: scheme.primary),
                        const SizedBox(height: 4),
                        Text('${whole(r.allowance)} for this pay cycle, ${r.daysLeft} days left', style: text.bodyMedium?.copyWith(color: slate)),
                      ]),
                    );
                  },
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                  child: Text(
                    '${_portfolio == null ? 'From the amounts you typed.' : 'Funds from your statement of ${fmtDate(_portfolio!.statement.to)}. The rest is what you typed.'} Nothing you enter leaves this phone.',
                    style: text.bodyMedium?.copyWith(color: slate),
                  ),
                ),
                if (big) Padding(padding: const EdgeInsets.fromLTRB(16, 24, 16, 0), child: _nav()),
              ],
            );
          },
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: big ? null : Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 4), child: _nav()),
    );
  }

  Widget _nav() => CapsuleNav(onFunds: _funds, onPlan: _openPlan, onAdd: _add);
}
