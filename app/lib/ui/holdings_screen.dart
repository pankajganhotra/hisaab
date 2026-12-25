import 'package:hisaab_engine/hisaab_engine.dart';
import 'package:hisaab_portfolio/hisaab_portfolio.dart';
import 'package:material_ui/material_ui.dart';

import '../portfolio/cas_store.dart';
import '../portfolio/returns.dart';
import 'fund_screen.dart';
import 'returns_screen.dart';
import 'theme.dart';
import 'widgets.dart';

class PortfolioData {
  const PortfolioData(this.statement, this.positions, this.navDate, this.offline);
  final CasStatement statement;
  final List<Position> positions;
  final DateTime? navDate;
  final bool offline;

  DateTime get asOn => navDate ?? statement.to;
  Paise get value => positions.fold(0, (a, p) => a + p.value);
  FundReturn returns([String? isin]) => fundReturn(statement, positions, asOn, isin: isin);
}

Future<PortfolioData?> loadPortfolio(CasStore store, NavFeed feed) async {
  final s = await store.latest();
  if (s == null) return null;
  final nav = await feed.load();
  final ps = valuePositions(s, nav.navs)..sort((a, b) => b.value.compareTo(a.value));
  final dates = [for (final p in ps) if (p.priced == NavSource.amfi) nav.navs[p.isin]!.asOn];
  return PortfolioData(s, ps, dates.isEmpty ? null : dates.reduce((a, b) => a.isAfter(b) ? a : b), nav.offline);
}

const _mon = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
String fmtDate(DateTime d) => '${d.day} ${_mon[d.month - 1]} ${d.year}';

const bucketLabels = {
  FundBucket.equity: 'Equity',
  FundBucket.debt: 'Debt',
  FundBucket.hybrid: 'Hybrid',
  FundBucket.gold: 'Gold and silver',
  FundBucket.other: 'Other',
};

String signed(double pct) => '${pct >= 0 ? '+' : '−'}${pct.abs().toStringAsFixed(1)}%';
Color gainColor(BuildContext c, num v) => v >= 0 ? hc(c).gain : hc(c).loss;

/// Funds sorted by value, never by return.
class HoldingsScreen extends StatelessWidget {
  const HoldingsScreen({super.key, required this.data, required this.onImport});
  final Future<PortfolioData?> data;
  final VoidCallback onImport;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context), text = t.textTheme;
    final quiet = text.bodyMedium?.copyWith(color: t.colorScheme.onSurfaceVariant);
    void go(Widget w) => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => w));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mutual funds'),
        actions: [IconButton(tooltip: 'Import a statement', onPressed: onImport, icon: const Icon(Icons.upload_file_outlined)), const SizedBox(width: 8)],
      ),
      body: FutureBuilder<PortfolioData?>(
        future: data,
        builder: (c, s) {
          if (s.hasError) return const Padding(padding: EdgeInsets.all(24), child: Text('Your funds could not be opened. Go back and try again.'));
          if (s.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator());
          final d = s.data;
          if (d == null) {
            return ListView(padding: const EdgeInsets.fromLTRB(24, 24, 24, 32), children: [
              ArcGauge(parts: const [], child: Icon(Icons.pie_chart_outline_rounded, size: 44, color: t.colorScheme.primary)),
              const SizedBox(height: 32),
              Text('No funds yet', textAlign: TextAlign.center, style: text.headlineMedium),
              const SizedBox(height: 10),
              Text('Import one statement and every fund you hold appears here, valued at the latest price.', textAlign: TextAlign.center, style: text.bodyLarge?.copyWith(color: t.colorScheme.onSurfaceVariant)),
              const SizedBox(height: 28),
              FilledButton(onPressed: onImport, child: const Text('Import a statement')),
            ]);
          }
          final r = d.returns();
          final mix = allocateByBucket(d.positions);
          return ListView(padding: const EdgeInsets.only(bottom: 40), children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: ArcGauge(
                parts: [for (final m in mix) m.bp],
                child: Column(children: [
                  Text('Worth now', style: text.bodyLarge?.copyWith(color: t.colorScheme.onSurfaceVariant)),
                  const SizedBox(height: 4),
                  Money(whole(d.value), size: 42),
                  const SizedBox(height: 6),
                  if (r.gainPct != null)
                    Text('${signed(r.gainPct!)} on the money you put in', textAlign: TextAlign.center, style: text.bodyMedium?.copyWith(color: gainColor(context, r.gain!), fontWeight: FontWeight.w600)),
                ]),
              ),
            ),
            Panel(
              onTap: () => go(ReturnsScreen(d)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                if (r.put != null) ...[
                  StatRow([
                    Stat('Put in', whole(r.put!)),
                    Stat('Gain', whole(r.gain!), color: gainColor(context, r.gain!)),
                  ]),
                  const SizedBox(height: 14),
                ],
                Row(children: [
                  Expanded(child: Text('Returns, mix and portfolio check', style: text.titleSmall?.copyWith(color: t.colorScheme.primary))),
                  Icon(Icons.chevron_right, color: t.colorScheme.primary),
                ]),
              ]),
            ),
            SectionHead('Your funds', trailing: '${d.positions.length}'),
            Panel(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(children: [
                for (final p in d.positions)
                  () {
                    final f = d.returns(p.isin);
                    return MoneyRow(
                      name: p.name,
                      sub: bucketLabels[p.bucket],
                      value: whole(p.value),
                      valueSub: f.gainPct == null ? null : signed(f.gainPct!),
                      valueSubColor: f.gainPct == null ? null : gainColor(context, f.gain!),
                      onTap: () => go(FundScreen(d, p)),
                    );
                  }(),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
              child: Text(
                '${d.navDate == null ? 'Valued at the prices in your statement of ${fmtDate(d.statement.to)}.' : d.offline ? 'Offline. Last prices are from ${fmtDate(d.navDate!)}.' : 'Prices of ${fmtDate(d.navDate!)}, from AMFI.'} '
                'Facts from your data. Not investment advice.',
                style: quiet,
              ),
            ),
          ]);
        },
      ),
    );
  }
}
