import 'loans.dart';
import 'money.dart';

enum AssetClass { mf, stock, fd, rd, epf, ppf, nps, gold, property, cash, other }

class AssetInput {
  const AssetInput(this.cls, this.value);
  final AssetClass cls;
  final Paise value;
}

/// Units are milli-units (1.000 unit = 1000); price is paise per whole unit.
Paise holdingValue({required int unitsMilli, required Paise pricePaise}) =>
    (unitsMilli * pricePaise + 500) ~/ 1000;

class LoanInput {
  LoanInput({required this.principal, required this.annualRatePct, required this.months, required this.startOn, this.manualOutstanding});
  final Paise principal;
  final double annualRatePct;
  final int months;
  final DateTime startOn;

  /// When the user types the balance from their statement, it wins over the schedule.
  final Paise? manualOutstanding;

  Paise outstandingOn(DateTime day) {
    if (manualOutstanding != null) return manualOutstanding!;
    var paid = (day.year - startOn.year) * 12 + day.month - startOn.month;
    if (day.day < startOn.day) paid--;
    if (paid <= 0) return principal;
    return outstandingAfter(principal: principal, annualRatePct: annualRatePct, months: months, paid: paid);
  }
}

class NetWorth {
  const NetWorth(this.assets, this.liabilities, this.byClass);
  final Paise assets;
  final Paise liabilities;
  final Map<AssetClass, Paise> byClass;
  Paise get net => assets - liabilities;
}

NetWorth netWorth({required List<AssetInput> assets, required List<LoanInput> loans, required DateTime asOn}) {
  final by = <AssetClass, Paise>{};
  var a = 0;
  for (final x in assets) {
    a += x.value;
    by[x.cls] = (by[x.cls] ?? 0) + x.value;
  }
  final l = loans.fold<Paise>(0, (s, x) => s + x.outstandingOn(asOn));
  return NetWorth(a, l, by);
}

/// "2026-03"
String monthKey(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}';

bool shouldSnapshot({required Set<String> existingMonths, required DateTime today}) =>
    !existingMonths.contains(monthKey(today));

class SnapshotPoint {
  const SnapshotPoint(this.month, this.net);
  final String month;
  final Paise net;
}

/// Net-worth change between the last two snapshots (sorted by month); null with fewer than two.
Paise? changeSincePrevious(List<SnapshotPoint> points) {
  if (points.length < 2) return null;
  final s = [...points]..sort((a, b) => a.month.compareTo(b.month));
  return s.last.net - s[s.length - 2].net;
}
