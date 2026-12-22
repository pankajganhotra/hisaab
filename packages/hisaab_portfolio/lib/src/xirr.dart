import 'dart:math' as math;

import 'package:hisaab_engine/hisaab_engine.dart';

class CashFlow {
  const CashFlow(this.date, this.amount);
  final DateTime date;

  /// Paise; money out of the user's pocket is negative, money back is positive.
  final Paise amount;
}

/// Annualised money-weighted return (Excel XIRR, actual/365) as a fraction (0.12 = 12%).
/// Null when it is undefined: fewer than two flows, no sign change, or no time between them.
double? xirr(List<CashFlow> flows) {
  if (flows.length < 2) return null;
  final hasIn = flows.any((f) => f.amount > 0), hasOut = flows.any((f) => f.amount < 0);
  if (!hasIn || !hasOut) return null;
  final t0 = flows.map((f) => dateOnly(f.date)).reduce((a, b) => a.isBefore(b) ? a : b);
  final yrs = [for (final f in flows) daysBetween(t0, f.date) / 365.0];
  double npv(double r) {
    var s = 0.0;
    for (var i = 0; i < flows.length; i++) {
      s += flows[i].amount / 100 * math.pow(1 + r, -yrs[i]);
    }
    return s;
  }

  var lo = -0.9999, hi = 1000.0;
  var fLo = npv(lo);
  final fHi = npv(hi);
  if (fLo.isNaN || fHi.isNaN || fLo.sign == fHi.sign || fLo == 0 && fHi == 0) return null;
  for (var i = 0; i < 200; i++) {
    final mid = (lo + hi) / 2;
    final fm = npv(mid);
    if (fm == 0) return mid;
    if (fm.sign == fLo.sign) {
      lo = mid;
      fLo = fm;
    } else {
      hi = mid;
    }
  }
  return (lo + hi) / 2;
}
