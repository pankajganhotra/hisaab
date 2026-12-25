import 'package:hisaab_engine/hisaab_engine.dart';
import 'package:hisaab_portfolio/hisaab_portfolio.dart';
import 'package:material_ui/material_ui.dart';

import 'holdings_screen.dart';
import 'trend_chart.dart';
import 'widgets.dart';

const _types = {
  TxnType.purchase: 'Purchase',
  TxnType.sip: 'SIP',
  TxnType.redemption: 'Redemption',
  TxnType.switchIn: 'Switch in',
  TxnType.switchOut: 'Switch out',
  TxnType.dividendReinvest: 'Dividend reinvested',
};

/// One fund: worth, return, its price on the days money moved, and every transaction.
class FundScreen extends StatelessWidget {
  const FundScreen(this.d, this.p, {super.key});
  final PortfolioData d;
  final Position p;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context), text = t.textTheme, slate = t.colorScheme.onSurfaceVariant;
    final r = d.returns(p.isin);
    final folios = [for (final h in d.statement.holdings) if (h.isin == p.isin) h];
    final tx = folios.expand((h) => h.transactions).toList()..sort((a, b) => b.date.compareTo(a.date));
    final navs = {for (final x in tx.reversed) monthKey(x.date): x.navE4, monthKey(d.asOn): p.navE4};
    return Scaffold(
      appBar: AppBar(),
      body: CustomScrollView(slivers: [
        SliverList.list(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 0),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(p.name, style: text.headlineSmall),
              const SizedBox(height: 4),
              Text(bucketLabels[p.bucket]!, style: text.bodyLarge?.copyWith(color: slate)),
              const SizedBox(height: 24),
              Money(whole(p.value), size: 48),
              if (r.gainPct != null) ...[
                const SizedBox(height: 6),
                Text(
                  '${r.gain! >= 0 ? 'Up' : 'Down'} ${whole(r.gain!.abs())}, ${signed(r.gainPct!)}',
                  style: text.bodyLarge?.copyWith(color: gainColor(context, r.gain!), fontWeight: FontWeight.w600),
                ),
              ],
            ]),
          ),
          if (navs.length > 1) ...[
            const SizedBox(height: 28),
            Panel(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Unit price on your transaction days', style: text.bodyLarge?.copyWith(color: slate)),
                const SizedBox(height: 16),
                SizedBox(
                  height: 170,
                  child: TrendChart(
                    points: [for (final e in navs.entries) SnapshotPoint(e.key, e.value)],
                    color: t.colorScheme.primary,
                    labelStyle: text.bodyMedium!.copyWith(color: slate),
                  ),
                ),
              ]),
            ),
          ],
          const SizedBox(height: 12),
          Panel(
            child: Column(children: [
              if (r.put != null) ...[
                StatRow([Stat('Put in', whole(r.put!)), Stat('Yearly return', r.xirr == null ? 'Too early' : '${(r.xirr! * 100).toStringAsFixed(1)}%')]),
                const SizedBox(height: 18),
              ],
              StatRow([Stat('Units', '${formatInr(p.unitsMilli ~/ 1000 * 100).substring(1)}.${'${p.unitsMilli % 1000}'.padLeft(3, '0')}'), Stat('Price per unit', '₹${(p.navE4 / 10000).toStringAsFixed(2)}')]),
            ]),
          ),
          if (r.put == null)
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
              child: Text('Bought before this statement starts, so its return is not shown.', style: text.bodyMedium?.copyWith(color: slate)),
            ),
          SectionHead('Transactions', trailing: '${tx.length}'),
        ]),
        SliverList.builder(
          itemCount: tx.length,
          itemBuilder: (_, i) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: MoneyRow(name: _types[tx[i].type]!, sub: fmtDate(tx[i].date), value: whole(tx[i].amount.abs())),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 40),
            child: Text(
              'Folio ${folios.map((h) => h.folio).toSet().join(', ')}. Facts from your data. Not investment advice.',
              style: text.bodyMedium?.copyWith(color: slate),
            ),
          ),
        ),
      ]),
    );
  }
}
