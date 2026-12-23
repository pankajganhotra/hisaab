/// A fund's stock mix: weights in basis points of the fund (caller supplies the factsheet data).
class FundMix {
  const FundMix(this.name, this.weightsBp);
  final String name;
  final Map<String, int> weightsBp;
}

/// Overlap of two funds: Σ over shared stocks of the smaller weight, in bp (10000 = identical).
int overlapBp(FundMix a, FundMix b) {
  var s = 0;
  a.weightsBp.forEach((k, w) {
    final o = b.weightsBp[k];
    if (o != null) s += w < o ? w : o;
  });
  return s;
}

class OverlapPair {
  const OverlapPair(this.a, this.b, this.bp);
  final String a;
  final String b;
  final int bp;
}

/// Every pair, highest overlap first.
List<OverlapPair> overlapPairs(List<FundMix> funds) {
  final out = <OverlapPair>[
    for (var i = 0; i < funds.length; i++)
      for (var j = i + 1; j < funds.length; j++) OverlapPair(funds[i].name, funds[j].name, overlapBp(funds[i], funds[j])),
  ];
  return out..sort((x, y) => y.bp.compareTo(x.bp));
}

/// Look-through: each stock's weight in the whole portfolio, bp. [valueByFund] keyed by FundMix.name.
Map<String, int> stockExposure(Map<String, int> valueByFund, List<FundMix> funds) {
  final total = funds.fold<int>(0, (s, f) => s + (valueByFund[f.name] ?? 0));
  if (total <= 0) return {};
  final raw = <String, int>{};
  for (final f in funds) {
    final v = valueByFund[f.name] ?? 0;
    f.weightsBp.forEach((k, w) => raw[k] = (raw[k] ?? 0) + w * v);
  }
  return {for (final e in raw.entries) e.key: e.value ~/ total};
}
