import 'package:hisaab_engine/hisaab_engine.dart';

import 'valuation.dart';

class Slice {
  const Slice(this.key, this.value, this.bp);
  final String key;
  final Paise value;

  /// Share in basis points (10000 = 100%).
  final int bp;
}

/// Shares of the total, largest first. Zero and negative entries are dropped; bp sum to 10000.
List<Slice> allocate(Map<String, Paise> values) {
  final e = values.entries.where((x) => x.value > 0).toList()..sort((a, b) => b.value.compareTo(a.value));
  final total = e.fold<int>(0, (s, x) => s + x.value);
  if (total == 0) return [];
  final bp = [for (final x in e) x.value * 10000 ~/ total];
  final order = List.generate(e.length, (i) => i)..sort((a, b) => ((e[b].value * 10000) % total).compareTo((e[a].value * 10000) % total));
  for (var i = 0, left = 10000 - bp.fold<int>(0, (s, x) => s + x); left > 0; i++, left--) {
    bp[order[i]]++;
  }
  return [for (var i = 0; i < e.length; i++) Slice(e[i].key, e[i].value, bp[i])];
}

List<Slice> allocateByBucket(List<Position> ps) {
  final m = <String, Paise>{};
  for (final p in ps) {
    m[p.bucket.name] = (m[p.bucket.name] ?? 0) + p.value;
  }
  return allocate(m);
}
