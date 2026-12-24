import 'package:hisaab_engine/hisaab_engine.dart';
import 'package:hisaab_portfolio/hisaab_portfolio.dart';
import 'package:material_ui/material_ui.dart';

import '../portfolio/cas_store.dart';
import 'returns_screen.dart';

class PortfolioData {
  const PortfolioData(this.statement, this.positions, this.navDate, this.offline);
  final CasStatement statement;
  final List<Position> positions;
  final DateTime? navDate;
  final bool offline;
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

/// Funds sorted by value, never by return.
class HoldingsScreen extends StatelessWidget {
  const HoldingsScreen({super.key, required this.data, required this.onImport});
  final Future<PortfolioData?> data;
  final VoidCallback onImport;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Holdings')),
      body: FutureBuilder<PortfolioData?>(
        future: data,
        builder: (c, s) {
          if (s.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator());
          final d = s.data;
          if (d == null) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('No funds yet', style: text.headlineSmall),
                const SizedBox(height: 8),
                const Text('Import a CAS and your funds appear here, valued at the latest NAV.'),
                const SizedBox(height: 20),
                FilledButton(onPressed: onImport, child: const Text('Import a statement')),
              ]),
            );
          }
          final total = d.positions.fold<int>(0, (a, p) => a + p.value);
          return ListView(padding: const EdgeInsets.all(20), children: [
            Text('Mutual funds', style: text.titleMedium),
            Text(formatInr(total), style: text.displaySmall, softWrap: false),
            const SizedBox(height: 4),
            Text(d.navDate == null
                ? 'Valued at the statement NAV from ${fmtDate(d.statement.to)}.'
                : d.offline
                    ? 'Offline. Last NAV is from ${fmtDate(d.navDate!)}.'
                    : 'NAV of ${fmtDate(d.navDate!)}.'),
            const Text('No live stock prices. Stocks are not tracked here.'),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => ReturnsScreen(d))),
              child: const Text('Returns and mix'),
            ),
            const Divider(height: 32),
            for (final p in d.positions)
              ListTile(
                contentPadding: EdgeInsets.zero,
                minVerticalPadding: 12,
                title: Text(p.name),
                subtitle: Text('${_units(p.unitsMilli)} units at NAV ${_nav(p.navE4)}'),
                trailing: Text(formatInr(p.value), style: text.titleMedium),
              ),
            const SizedBox(height: 16),
            const Text('Facts from your data. Not investment advice.'),
          ]);
        },
      ),
    );
  }
}

String _units(int milli) => (milli / 1000).toStringAsFixed(3);
String _nav(int e4) => '₹${(e4 / 10000).toStringAsFixed(4)}';
