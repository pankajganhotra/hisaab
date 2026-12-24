import 'package:hisaab_engine/hisaab_engine.dart';
import 'package:material_ui/material_ui.dart';

import '../db/repo.dart';
import '../main.dart' show planRoute;
import '../portfolio/cas_store.dart';
import 'add_sheet.dart';
import 'cas_import_screen.dart';
import 'holdings_screen.dart';
import 'trend_chart.dart';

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

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.repo, this.today});
  final HisaabRepo repo;
  final DateTime? today;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<HomeData> _data = _load();
  Future<HomeData> _load() => widget.repo.home(widget.today ?? DateTime.now());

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

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hisaab'),
        actions: [
          IconButton(
            tooltip: 'Funds',
            icon: const Icon(Icons.pie_chart_outline),
            onPressed: _funds,
          ),
          IconButton(
            tooltip: 'Plan',
            icon: const Icon(Icons.event_available_outlined),
            onPressed: () => Navigator.push(context, planRoute()),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _add,
        icon: const Icon(Icons.add),
        label: const Text('Add'),
      ),
      body: FutureBuilder<HomeData>(
        future: _data,
        builder: (c, s) {
          if (!s.hasData) return const SizedBox();
          final w = s.data!.worth;
          final change = changeSincePrevious(s.data!.trend);
          final total = w.assets == 0 ? 1 : w.assets;
          final rows = w.byClass.entries.toList()
            ..sort((a, b) => b.value.compareTo(a.value));
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 104),
            children: [
              Text('Net worth', style: text.titleMedium),
              Text(
                formatInr(w.net),
                key: const Key('netWorth'),
                style: text.displaySmall?.copyWith(fontWeight: FontWeight.w700),
              ),
              if (change != null)
                Text(
                  '${change >= 0 ? '+' : ''}${formatInr(change)} since last month',
                  key: const Key('change'),
                  style: text.bodyLarge?.copyWith(
                    color: change >= 0 ? scheme.primary : scheme.error,
                  ),
                ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _Stat(
                      'You own',
                      formatInr(w.assets),
                      const Key('own'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _Stat(
                      'You owe',
                      formatInr(w.liabilities),
                      const Key('owe'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text('Trend', style: text.titleMedium),
              const SizedBox(height: 8),
              SizedBox(
                height: 140,
                child: TrendChart(
                  points: s.data!.trend,
                  color: scheme.primary,
                  labelStyle: text.bodySmall!,
                ),
              ),
              const SizedBox(height: 24),
              Text('What you own', style: text.titleMedium),
              const SizedBox(height: 8),
              if (rows.isEmpty)
                Text(
                  'Nothing yet. Tap Add to enter your first asset.',
                  style: text.bodyLarge,
                ),
              for (final e in rows)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              classLabels[e.key]!,
                              style: text.bodyLarge,
                            ),
                          ),
                          Text(
                            '${formatInr(e.value)} · ${(e.value * 100 / total).round()}%',
                            style: text.bodyLarge,
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: e.value / total,
                          minHeight: 8,
                          backgroundColor: scheme.surfaceContainerHighest,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.label, this.value, this.k);
  final String label, value;
  final Key k;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: text.bodyLarge),
          Text(
            value,
            key: k,
            style: text.titleLarge?.copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
