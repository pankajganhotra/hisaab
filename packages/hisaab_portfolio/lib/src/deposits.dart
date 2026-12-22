import 'dart:math' as math;

import 'package:hisaab_engine/hisaab_engine.dart';

/// Fixed deposit, interest compounded quarterly, value flat after maturity.
class FixedDeposit {
  FixedDeposit({required this.principal, required this.ratePct, required this.start, required this.maturity});
  final Paise principal;
  final double ratePct;
  final DateTime start;
  final DateTime maturity;

  Paise valueOn(DateTime day) {
    final end = day.isAfter(maturity) ? maturity : day;
    if (!end.isAfter(start)) return principal;
    final yrs = daysBetween(start, end) / 365;
    return (principal * math.pow(1 + ratePct / 400, 4 * yrs)).round();
  }

  AssetInput asset(DateTime day) => AssetInput(AssetClass.fd, valueOn(day));
}

/// Recurring deposit: one instalment per month on the start day; each compounds quarterly.
class RecurringDeposit {
  RecurringDeposit({required this.monthly, required this.ratePct, required this.start, required this.months});
  final Paise monthly;
  final double ratePct;
  final DateTime start;
  final int months;

  Paise valueOn(DateTime day) {
    var total = 0.0;
    final end = clampedDate(start.year, start.month + months, start.day);
    if (day.isAfter(end)) day = end; // flat after maturity
    for (var k = 0; k < months; k++) {
      final due = clampedDate(start.year, start.month + k, start.day);
      if (due.isAfter(day)) break;
      total += monthly * math.pow(1 + ratePct / 400, 4 * daysBetween(due, day) / 365);
    }
    return total.round();
  }

  AssetInput asset(DateTime day) => AssetInput(AssetClass.rd, valueOn(day));
}
