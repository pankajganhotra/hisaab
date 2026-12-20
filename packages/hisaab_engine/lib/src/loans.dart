import 'dart:math' as math;

import 'money.dart';

void _check(Paise principal, int months) {
  if (months < 1) throw ArgumentError.value(months, 'months', 'must be ≥ 1');
  if (principal < 0) throw ArgumentError.value(principal, 'principal', 'must be ≥ 0');
}

/// Reducing-balance EMI, rounded to the nearest paisa; 0% = principal ÷ months rounded up.
Paise emi({required Paise principal, required double annualRatePct, required int months}) {
  _check(principal, months);
  if (annualRatePct == 0) return (principal + months - 1) ~/ months;
  final r = annualRatePct / 1200;
  final f = math.pow(1 + r, months);
  return (principal * r * f / (f - 1)).round();
}

/// Balance left after [paid] EMIs of the rounded [emi]; never below zero.
Paise outstandingAfter({required Paise principal, required double annualRatePct, required int months, required int paid}) {
  final e = emi(principal: principal, annualRatePct: annualRatePct, months: months);
  if (paid >= months) return 0;
  final double left;
  if (annualRatePct == 0) {
    left = (principal - e * paid).toDouble();
  } else {
    final r = annualRatePct / 1200;
    final f = math.pow(1 + r, paid);
    left = principal * f - e * (f - 1) / r;
  }
  return left <= 0 ? 0 : left.round();
}

/// RD maturity, Indian bank convention: each instalment compounds quarterly for its remaining term.
Paise rdMaturity({required Paise monthly, required double annualRatePct, required int months}) {
  if (months < 1) throw ArgumentError.value(months, 'months', 'must be ≥ 1');
  var total = 0.0;
  for (var k = 0; k < months; k++) {
    total += monthly * math.pow(1 + annualRatePct / 400, 4 * (months - k) / 12);
  }
  return total.round();
}
