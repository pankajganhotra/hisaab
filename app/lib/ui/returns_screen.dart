import 'package:hisaab_portfolio/hisaab_portfolio.dart';
import 'package:material_ui/material_ui.dart';

import '../portfolio/returns.dart';
import 'holdings_screen.dart';
import 'widgets.dart';

/// Money put in against worth now, XIRR, the mix and plain facts. Cost unknown means no return is shown at all.
class ReturnsScreen extends StatelessWidget {
  const ReturnsScreen(this.d, {super.key});
  final PortfolioData d;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context), text = t.textTheme, slate = t.colorScheme.onSurfaceVariant;
    final r = d.returns();
    final mix = allocateByBucket(d.positions);
    final facts = portfolioFacts(d.positions);
    final ramp = hc(context).ramp;
    return Scaffold(
      appBar: AppBar(title: const Text('Returns')),
      body: ListView(padding: const EdgeInsets.only(bottom: 40), children: [
        if (r.put == null)
          Panel(
            child: Text(
              'Some funds were bought before this statement starts, so the money you put in is not in it. '
              'Import a statement from the first purchase to see returns.',
              style: text.bodyLarge,
            ),
          )
        else ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(r.gain! >= 0 ? 'Your money has grown by' : 'Your money is down by', style: text.bodyLarge?.copyWith(color: slate)),
              const SizedBox(height: 4),
              Money(whole(r.gain!.abs()), size: 52, color: gainColor(context, r.gain!)),
            ]),
          ),
          Panel(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _Bars(put: r.put!, value: r.value),
              const SizedBox(height: 20),
              if (r.xirr != null)
                Row(children: [
                  Expanded(child: Text('Yearly return (XIRR)', style: text.bodyLarge)),
                  Text('${(r.xirr! * 100).toStringAsFixed(1)}%', style: text.headlineSmall?.copyWith(color: gainColor(context, r.xirr!))),
                ]),
              Text('From the dates and amounts in your statement, valued on ${fmtDate(d.asOn)}.', style: text.bodyMedium?.copyWith(color: slate)),
            ]),
          ),
        ],
        const SectionHead('Mix'),
        Panel(
          padding: const EdgeInsets.fromLTRB(0, 22, 0, 8),
          child: Column(children: [
            Padding(padding: const EdgeInsets.fromLTRB(20, 0, 20, 10), child: ClassBar(values: [for (final m in mix) m.bp])),
            for (var i = 0; i < mix.length; i++)
              MoneyRow(
                icon: Icons.circle,
                tint: ramp[i],
                name: bucketLabels[FundBucket.values.byName(mix[i].key)]!,
                value: whole(mix[i].value),
                valueSub: '${(mix[i].bp / 100).toStringAsFixed(1)}%',
              ),
          ]),
        ),
        if (facts.isNotEmpty) ...[
          const SectionHead('Portfolio check'),
          Panel(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              for (final (i, f) in facts.indexed) ...[
                if (i > 0) Divider(height: 36, color: hc(context).rule),
                Text(f.$1, style: text.headlineLarge?.copyWith(color: t.colorScheme.primary)),
                Text(f.$2, style: text.bodyLarge),
              ],
            ]),
          ),
        ],
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
          child: Text('Facts from your data. Not investment advice.', style: text.bodyMedium?.copyWith(color: slate)),
        ),
      ]),
    );
  }
}

/// Two columns on one scale: what went in, what it is worth.
class _Bars extends StatelessWidget {
  const _Bars({required this.put, required this.value});
  final int put, value;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context), text = t.textTheme;
    final top = [put, value, 1].reduce((a, b) => a > b ? a : b);
    Widget bar(String label, int v, Color a, Color b) => Expanded(
      child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
        FittedBox(child: Text(whole(v), style: text.titleMedium)),
        const SizedBox(height: 8),
        Container(
          width: 76,
          height: (170 * v / top).clamp(4, 170).toDouble(),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [a, b]),
          ),
        ),
        const SizedBox(height: 10),
        Text(label, style: text.bodyMedium?.copyWith(color: t.colorScheme.onSurfaceVariant)),
      ]),
    );
    final ramp = hc(context).ramp, grey = t.colorScheme.onSurface;
    return Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
      bar('Put in', put, grey.withValues(alpha: .24), grey.withValues(alpha: .10)),
      const SizedBox(width: 16),
      bar('Worth now', value, ramp[0], ramp[2]),
    ]);
  }
}
