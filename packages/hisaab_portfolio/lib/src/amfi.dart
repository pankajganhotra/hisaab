enum FundBucket { equity, debt, hybrid, gold, other }

FundBucket bucketOf(String heading) {
  final h = heading.toLowerCase();
  if (h.contains('gold') || h.contains('silver')) return FundBucket.gold;
  if (h.contains('hybrid')) return FundBucket.hybrid;
  if (h.contains('equity') || h.contains('index fund') || h.contains('etf')) return FundBucket.equity;
  if (h.contains('debt') || h.contains('liquid') || h.contains('income')) return FundBucket.debt;
  return FundBucket.other;
}

class AmfiNav {
  const AmfiNav({required this.schemeCode, required this.isin, required this.name, required this.navE4, required this.asOn, required this.bucket});
  final String schemeCode;
  final String isin;
  final String name;

  /// NAV in 1/10000 rupee (amfi gives 4 decimals).
  final int navE4;
  final DateTime asOn;
  final FundBucket bucket;
  DateTime get asOf => asOn;
}

const _months = {'jan': 1, 'feb': 2, 'mar': 3, 'apr': 4, 'may': 5, 'jun': 6, 'jul': 7, 'aug': 8, 'sep': 9, 'oct': 10, 'nov': 11, 'dec': 12};

/// "31-Dec-2024"; null if it is not one.
DateTime? parseDmy(String s) {
  final m = RegExp(r'^(\d{1,2})-([A-Za-z]{3})-(\d{4})$').firstMatch(s.trim());
  final mo = m == null ? null : _months[m.group(2)!.toLowerCase()];
  if (m == null || mo == null) return null;
  final d = DateTime(int.parse(m.group(3)!), mo, int.parse(m.group(1)!));
  return d.month == mo ? d : null;
}

/// Scaled decimal ("1,234.5" → 12345 at 1 decimal); null if malformed or more decimals than [dp].
int? parseScaled(String s, int dp) {
  final m = RegExp(r'^(\d+)(?:\.(\d+))?$').firstMatch(s.replaceAll(',', '').trim());
  if (m == null) return null;
  final frac = m.group(2) ?? '';
  if (frac.length > dp) return null;
  return int.parse(m.group(1)! + frac.padRight(dp, '0'));
}

/// Parses AMFI's NAVAll.txt into a map by ISIN (growth/payout ISIN and reinvestment ISIN both
/// point at the scheme's NAV). Rows with no NAV ("N.A.") and unreadable rows are skipped.
Map<String, AmfiNav> parseAmfiNav(String text) {
  final out = <String, AmfiNav>{};
  var bucket = FundBucket.other;
  for (final raw in text.split(RegExp(r'\r?\n'))) {
    final line = raw.trim();
    if (line.isEmpty || line.startsWith('Scheme Code')) continue;
    final p = line.split(';');
    if (p.length < 6) {
      if (line.contains('(') && line.contains('Scheme')) bucket = bucketOf(line);
      continue;
    }
    final nav = parseScaled(p[4], 4), date = parseDmy(p[5]);
    if (nav == null || date == null) continue;
    for (final isin in [p[1].trim(), p[2].trim()]) {
      if (isin.length != 12) continue;
      out[isin] = AmfiNav(schemeCode: p[0].trim(), isin: isin, name: p[3].trim(), navE4: nav, asOn: date, bucket: bucket);
    }
  }
  return out;
}
