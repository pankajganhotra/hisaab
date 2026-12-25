import 'package:hisaab_engine/hisaab_engine.dart';
import 'package:hisaab_portfolio/hisaab_portfolio.dart';
import 'package:material_ui/material_ui.dart';

import 'holdings_screen.dart';

const _bucketLabel = {
  FundBucket.equity: 'Equity',
  FundBucket.debt: 'Debt',
  FundBucket.hybrid: 'Hybrid',
  FundBucket.gold: 'Gold and silver',
  FundBucket.other: 'Other',
};

/// Value, money put in, gain and XIRR. Cost unknown means no return is shown at all.
class ReturnsScreen extends StatelessWidget {
  const ReturnsScreen(this.d, {super.key});
  final PortfolioData d;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final value = d.positions.fold<int>(0, (a, p) => a + p.value);
    final asOn = d.navDate ?? d.statement.to;
    final costKnown = d.statement.holdings.every((h) => h.openingUnitsMilli == 0);
    final put = d.statement.holdings.fold<int>(
      0, (a, h) => a + h.transactions.where((t) => t.type != TxnType.dividendReinvest).fold<int>(0, (b, t) => b + t.amount));
    final x = portfolioXirr(d.statement, {for (final p in d.positions) p.isin: p.value}, asOn: asOn);
    final mix = allocateByBucket(d.positions);
    final gain = value - put;
    return Scaffold(
      appBar: AppBar(title: const Text('Returns and mix')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Text('Value on ${fmtDate(asOn)}', style: text.titleMedium),
        Text(formatInr(value), style: text.displaySmall, softWrap: false),
        const Divider(height: 32),
        if (!costKnown)
          const Text('Some funds were bought before this statement starts, so the money you put in is not in it. '
              'Import a statement from the first purchase to see returns.')
        else ...[
          _row(text, 'Put in', formatInr(put)),
          _row(text, 'Gain on amount put in', '${gain >= 0 ? '↑ ' : '↓ '}${formatInr(gain.abs())}'),
          if (x != null) _row(text, 'Yearly return (XIRR)', '${(x * 100).toStringAsFixed(1)}%'),
          const SizedBox(height: 4),
          const Text('Based on the dates and amounts in your statement.'),
        ],
        const Divider(height: 32),
        Text('Mix', style: text.titleLarge),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(7),
          child: SizedBox(height: 14, child: Row(children: [
            for (var i = 0; i < mix.length; i++)
              Expanded(flex: mix[i].bp, child: Container(
                margin: EdgeInsets.only(right: i == mix.length - 1 ? 0 : 3),
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 1 - i * 0.18),
              )),
          ])),
        ),
        const SizedBox(height: 8),
        for (final s in mix)
          _row(text, _bucketLabel[FundBucket.values.byName(s.key)]!, '${(s.bp / 100).toStringAsFixed(1)}%  ${formatInr(s.value)}'),
        const SizedBox(height: 24),
        const Text('Facts from your data. Not investment advice.'),
      ]),
    );
  }

  Widget _row(TextTheme t, String a, String b) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Flexible(child: Text(a, style: t.bodyLarge)),
      Text(b, style: t.titleMedium),
    ]),
  );
}
