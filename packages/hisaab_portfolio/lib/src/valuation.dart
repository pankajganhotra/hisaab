import 'package:hisaab_engine/hisaab_engine.dart';

import 'amfi.dart';
import 'cas.dart';
import 'xirr.dart';

enum NavSource { amfi, statement }

class Position {
  const Position({required this.isin, required this.name, required this.unitsMilli, required this.navE4, required this.value, required this.bucket, required this.priced});
  final String isin;
  final String name;
  final int unitsMilli;
  final int navE4;
  final Paise value;
  final FundBucket bucket;
  final NavSource priced;
}

/// units (milli) × NAV (1/10000 rupee) → paise, rounded.
Paise unitsValue(int unitsMilli, int navE4) => (unitsMilli * navE4 + 50000) ~/ 100000;

/// One position per ISIN (folios merged), priced at the AMFI NAV when known, else the statement's.
List<Position> valuePositions(CasStatement s, Map<String, AmfiNav> navs) {
  final by = <String, Position>{};
  for (final h in s.holdings) {
    final a = navs[h.isin];
    final nav = a?.navE4 ?? h.statementNavE4;
    final units = h.closingUnitsMilli + (by[h.isin]?.unitsMilli ?? 0);
    by[h.isin] = Position(
      isin: h.isin, name: h.name, unitsMilli: units, navE4: nav, value: unitsValue(units, nav),
      bucket: a?.bucket ?? FundBucket.other, priced: a == null ? NavSource.statement : NavSource.amfi,
    );
  }
  return by.values.toList();
}

/// Reinvested dividends add units but no money leaves the investor, so they are not cash flows.
List<CashFlow> _flows(CasHolding h) =>
    [for (final t in h.transactions) if (t.type != TxnType.dividendReinvest) CashFlow(t.date, -t.amount)];

/// XIRR of one holding. Null when units were already held at the statement start (cost unknown).
double? holdingXirr(CasHolding h, {required Paise valueNow, required DateTime asOn}) {
  if (h.openingUnitsMilli != 0) return null;
  return xirr([..._flows(h), CashFlow(asOn, valueNow)]);
}

/// XIRR across the statement, valued on [asOn] (the date of the NAVs behind [valueByIsin]).
/// Null if any holding's cost is unknown: no partial numbers.
double? portfolioXirr(CasStatement s, Map<String, Paise> valueByIsin, {required DateTime asOn}) {
  if (s.holdings.any((h) => h.openingUnitsMilli != 0)) return null;
  final flows = <CashFlow>[];
  final values = <String, Paise>{};
  for (final h in s.holdings) {
    flows.addAll(_flows(h));
    values[h.isin] = (values[h.isin] ?? 0) + h.statementValue;
  }
  for (final e in values.entries) {
    flows.add(CashFlow(asOn, valueByIsin[e.key] ?? e.value));
  }
  return xirr(flows);
}
