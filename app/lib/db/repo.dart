import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:hisaab_engine/hisaab_engine.dart';
import 'package:hisaab_portfolio/hisaab_portfolio.dart';

import '../portfolio/cas_store.dart';
import 'database.dart';

/// Everything the add sheet can create. Value is the current worth, in paise.
enum AddKind {
  mf('Mutual fund', AssetClass.mf, 'folio'),
  stock('Stock', AssetClass.stock, 'demat'),
  fd('Fixed deposit', AssetClass.fd, 'deposit'),
  rd('Recurring deposit', AssetClass.rd, 'deposit'),
  epf('EPF', AssetClass.epf, 'retirement'),
  ppf('PPF', AssetClass.ppf, 'retirement'),
  nps('NPS', AssetClass.nps, 'retirement'),
  gold('Gold', AssetClass.gold, 'physical'),
  property('Property', AssetClass.property, 'physical'),
  cash('Cash / bank', AssetClass.cash, 'bank');

  const AddKind(this.label, this.cls, this.accountKind);
  final String label;
  final AssetClass cls;
  final String accountKind;
}

class LoanLine {
  const LoanLine(this.name, this.outstanding, this.emi);
  final String name;
  final Paise outstanding;
  final Paise? emi;
}

class HomeData {
  const HomeData(this.worth, this.trend, [this.entries = 0, this.loans = const []]);
  final NetWorth worth;
  final List<SnapshotPoint> trend;

  /// Rows the user typed (assets and loans).
  final int entries;
  final List<LoanLine> loans;
}

class HisaabRepo {
  HisaabRepo(this.db, [this.cachedNavs]);

  /// Fund prices already on the phone. Without them, funds count at their statement price.
  final Future<Map<String, AmfiNav>> Function()? cachedNavs;
  final HisaabDb db;

  Future<int> _member() async {
    final m = await db.select(db.members).get();
    if (m.isNotEmpty) return m.first.id;
    return db.into(db.members).insert(MembersCompanion.insert(name: 'Me'));
  }

  Future<void> addAsset({
    required AddKind kind,
    required String name,
    required Paise value,
    DateTime? today,
  }) async {
    final member = await _member();
    final acc = await db
        .into(db.accounts)
        .insert(
          AccountsCompanion.insert(memberId: member, kind: kind.accountKind),
        );
    final ins = await db
        .into(db.instruments)
        .insert(InstrumentsCompanion.insert(kind: kind.name, name: name));
    await db
        .into(db.holdings)
        .insert(
          HoldingsCompanion.insert(
            accountId: acc,
            instrumentId: ins,
            openedOn: dateOnly(today ?? DateTime.now()),
            manualValuePaise: Value(value),
          ),
        );
  }

  Future<void> addLoan({
    required String name,
    required Paise outstanding,
    Paise? emiPaise,
    String kind = 'other',
    DateTime? today,
  }) async {
    final member = await _member();
    final id = await db
        .into(db.liabilities)
        .insert(
          LiabilitiesCompanion.insert(
            memberId: member,
            kind: kind,
            name: Value(name),
            principalPaise: outstanding,
            rateBp: 0,
            emiPaise: emiPaise ?? 0,
            startOn: dateOnly(today ?? DateTime.now()),
            tenureMonths: 1,
            manualOutstandingPaise: Value(outstanding),
          ),
        );
    if (emiPaise != null && emiPaise > 0) {
      await db
          .into(db.recurrings)
          .insert(
            RecurringsCompanion.insert(
              memberId: member,
              kind: 'emi',
              amountPaise: emiPaise,
              every: 'month',
              day: 1,
              liabilityId: Value(id),
            ),
          );
    }
  }

  Future<NetWorth> currentWorth(DateTime today) async {
    final rows = await (db.select(db.holdings).join([
      innerJoin(
        db.instruments,
        db.instruments.id.equalsExp(db.holdings.instrumentId),
      ),
    ])).get();
    final assets = <AssetInput>[];
    // An imported statement lists every fund, so it stands in for typed fund amounts: adding both would count twice.
    final cas = await CasStore(db).latest();
    if (cas != null) {
      final navs = await cachedNavs?.call() ?? const <String, AmfiNav>{};
      assets.add(AssetInput(AssetClass.mf, valuePositions(cas, navs).fold(0, (a, p) => a + p.value)));
    }
    for (final r in rows) {
      final h = r.readTable(db.holdings);
      final kind = r.readTable(db.instruments).kind;
      if (cas != null && kind == AssetClass.mf.name) continue;
      var value = h.manualValuePaise ?? 0;
      if (h.manualValuePaise == null && h.unitsMilli != null) {
        final price =
            await (db.select(db.prices)
                  ..where((t) => t.instrumentId.equals(h.instrumentId))
                  ..orderBy([(t) => OrderingTerm.desc(t.date)])
                  ..limit(1))
                .getSingleOrNull();
        value = holdingValue(
          unitsMilli: h.unitsMilli!,
          pricePaise: price?.valuePaise ?? 0,
        );
      }
      assets.add(AssetInput(AssetClass.values.byName(kind), value));
    }
    final loans = [
      for (final l in await db.select(db.liabilities).get())
        LoanInput(
          principal: l.principalPaise,
          annualRatePct: l.rateBp / 100,
          months: l.tenureMonths,
          startOn: l.startOn,
          manualOutstanding: l.manualOutstandingPaise,
        ),
    ];
    return netWorth(assets: assets, loans: loans, asOn: today);
  }

  /// Writes this month's snapshot if none exists yet. Returns true when it wrote one.
  Future<bool> ensureMonthlySnapshot(DateTime today) async {
    final have = {for (final s in await db.select(db.snapshots).get()) s.month};
    if (!shouldSnapshot(existingMonths: have, today: today)) return false;
    final member = await _member();
    final w = await currentWorth(today);
    await db
        .into(db.snapshots)
        .insert(
          SnapshotsCompanion.insert(
            month: monthKey(today),
            memberId: member,
            assetsPaise: w.assets,
            liabilitiesPaise: w.liabilities,
            byClassJson: jsonEncode({
              for (final e in w.byClass.entries) e.key.name: e.value,
            }),
          ),
        );
    return true;
  }

  Future<HomeData> home(DateTime today) async {
    await ensureMonthlySnapshot(today);
    final w = await currentWorth(today);
    final snaps = await (db.select(
      db.snapshots,
    )..orderBy([(t) => OrderingTerm.asc(t.month)])).get();
    // Sum per month across members; the live month shows today's value, not the stale first-open one.
    final by = <String, Paise>{};
    for (final s in snaps) {
      by[s.month] = (by[s.month] ?? 0) + s.assetsPaise - s.liabilitiesPaise;
    }
    by[monthKey(today)] = w.net;
    final trend = [for (final e in by.entries) SnapshotPoint(e.key, e.value)];
    final ls = await db.select(db.liabilities).get();
    final n = (await db.select(db.holdings).get()).length + ls.length;
    final loans = [
      for (final l in ls)
        LoanLine(l.name, l.manualOutstandingPaise ?? l.principalPaise, l.emiPaise > 0 ? l.emiPaise : null),
    ];
    return HomeData(w, trend, n, loans);
  }
}
