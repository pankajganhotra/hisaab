import 'package:hisaab_engine/hisaab_engine.dart';
import 'package:hisaab_portfolio/hisaab_portfolio.dart';

/// Money in against value now. [put] is null when units were bought before the statement starts.
class FundReturn {
  const FundReturn(this.value, this.put, this.xirr);
  final Paise value;
  final Paise? put;
  final double? xirr;
  Paise? get gain => put == null ? null : value - put!;

  /// Gain as a percent of the money still in; null once more came out than went in.
  double? get gainPct => put == null || put! <= 0 ? null : gain! * 100 / put!;
}

FundReturn fundReturn(CasStatement s, List<Position> ps, DateTime asOn, {String? isin}) {
  final hs = [for (final h in s.holdings) if (isin == null || h.isin == isin) h];
  final mine = [for (final p in ps) if (isin == null || p.isin == isin) p];
  final value = mine.fold<int>(0, (a, p) => a + p.value);
  if (hs.any((h) => h.openingUnitsMilli != 0)) return FundReturn(value, null, null);
  final put = hs.expand((h) => h.transactions).where((t) => t.type != TxnType.dividendReinvest).fold<int>(0, (a, t) => a + t.amount);
  return FundReturn(value, put, portfolioXirr(CasStatement(s.from, s.to, hs), {for (final p in mine) p.isin: p.value}, asOn: asOn));
}

/// Plain facts about the mix: a figure and what it counts. Never a recommendation.
List<(String, String)> portfolioFacts(List<Position> ps) {
  final held = [for (final p in ps) if (p.value > 0) p]..sort((a, b) => b.value.compareTo(a.value));
  final total = held.fold<int>(0, (a, p) => a + p.value);
  if (total == 0) return const [];
  String pct(int v) => '${(v * 100 / total).round()}%';
  final regular = held.where((p) => RegExp(r'\bregular\b', caseSensitive: false).hasMatch(p.name));
  return [
    (pct(held.first.value), 'is in your largest fund, ${held.first.name}.'),
    if (held.length > 3) (pct(held.take(3).fold<int>(0, (a, p) => a + p.value)), 'is in your three largest funds, out of ${held.length}.'),
    if (regular.isNotEmpty)
      (pct(regular.fold<int>(0, (a, p) => a + p.value)), 'is in regular plans. Their yearly cost includes a commission to the distributor. A direct plan has none.'),
  ];
}
