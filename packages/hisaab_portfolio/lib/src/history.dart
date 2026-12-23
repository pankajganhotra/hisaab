import 'package:hisaab_engine/hisaab_engine.dart';

import 'cas.dart';
import 'deposits.dart';
import 'valuation.dart';

class NavPoint {
  const NavPoint(this.date, this.navE4);
  final DateTime date;
  final int navE4;
}

class NetWorthPoint {
  const NetWorthPoint(this.date, this.assets, this.liabilities);
  final DateTime date;
  final Paise assets;
  final Paise liabilities;
  Paise get net => assets - liabilities;
}

/// Last day of each month from [from]'s month to [to]'s month.
List<DateTime> monthEnds(DateTime from, DateTime to) => [
      for (var d = DateTime(from.year, from.month); !d.isAfter(to); d = DateTime(d.year, d.month + 1)) DateTime(d.year, d.month, lastDayOf(d.year, d.month)),
    ];

/// Net worth at each date: fund units held then × NAV (history on or before, else the last
/// transaction NAV, else the statement NAV), plus deposits, minus loans.
List<NetWorthPoint> netWorthSeries({
  required List<DateTime> months,
  required List<CasHolding> holdings,
  required Map<String, List<NavPoint>> navHistory,
  required List<FixedDeposit> deposits,
  required List<LoanInput> loans,
  List<RecurringDeposit> recurring = const [],
}) {
  int navAt(CasHolding h, DateTime d) {
    DateTime? best;
    var nav = h.statementNavE4;
    for (final p in navHistory[h.isin] ?? const <NavPoint>[]) {
      if (!p.date.isAfter(d) && (best == null || p.date.isAfter(best))) {
        best = p.date;
        nav = p.navE4;
      }
    }
    if (best != null) return nav;
    for (final t in h.transactions) {
      if (!t.date.isAfter(d) && (best == null || !t.date.isBefore(best))) {
        best = t.date;
        nav = t.navE4;
      }
    }
    return nav;
  }

  return [
    for (final d in months)
      NetWorthPoint(
        d,
        [
          for (final h in holdings)
            unitsValue(h.openingUnitsMilli + h.transactions.where((t) => !t.date.isAfter(d)).fold<int>(0, (s, t) => s + t.unitsMilli), navAt(h, d)),
          for (final f in deposits) f.valueOn(d),
          for (final r in recurring) r.valueOn(d),
        ].fold<int>(0, (s, v) => s + v),
        loans.fold<int>(0, (s, l) => s + l.outstandingOn(d)),
      ),
  ];
}
