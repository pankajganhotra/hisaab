import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:hisaab_portfolio/hisaab_portfolio.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../db/database.dart';

Map<String, Object?> _txn(CasTxn t) => {
  'd': t.date.toIso8601String(), 't': t.type.name, 'a': t.amount, 'u': t.unitsMilli, 'n': t.navE4,
};

String statementToJson(CasStatement s) => jsonEncode({
  'from': s.from.toIso8601String(),
  'to': s.to.toIso8601String(),
  'h': [
    for (final h in s.holdings)
      {
        'folio': h.folio, 'isin': h.isin, 'name': h.name, 'o': h.openingUnitsMilli, 'c': h.closingUnitsMilli,
        'nav': h.statementNavE4, 'v': h.statementValue, 'tx': [for (final t in h.transactions) _txn(t)],
      },
  ],
});

CasStatement statementFromJson(String j) {
  final m = jsonDecode(j) as Map<String, dynamic>;
  return CasStatement(DateTime.parse(m['from']), DateTime.parse(m['to']), [
    for (final h in m['h'] as List)
      CasHolding(
        folio: h['folio'], isin: h['isin'], name: h['name'], openingUnitsMilli: h['o'], closingUnitsMilli: h['c'],
        statementNavE4: h['nav'], statementValue: h['v'],
        transactions: [
          for (final t in h['tx'] as List)
            CasTxn(
              date: DateTime.parse(t['d']), type: TxnType.values.byName(t['t']), amount: t['a'],
              unitsMilli: t['u'], navE4: t['n'],
            ),
        ],
      ),
  ]);
}

class CasStore {
  CasStore(this.db);
  final HisaabDb db;

  Future<void> replace(CasStatement s) => db.transaction(() async {
    await db.delete(db.casStatements).go();
    await db.into(db.casStatements).insert(
      CasStatementsCompanion.insert(importedOn: DateTime.now(), json: statementToJson(s)),
    );
  });

  Future<CasStatement?> latest() async {
    final r = await (db.select(db.casStatements)..orderBy([(t) => OrderingTerm.desc(t.id)])..limit(1)).getSingleOrNull();
    return r == null ? null : statementFromJson(r.json);
  }
}

/// AMFI NAVs: cached on disk; fetched at most once a day. Offline keeps the last file and its date.
class NavFeed {
  static final _url = Uri.parse('https://www.amfiindia.com/spages/NAVAll.txt');

  Future<File> _file() async => File(p.join((await getApplicationSupportDirectory()).path, 'amfi_nav.txt'));

  /// The prices already on the phone; never touches the network.
  Future<Map<String, AmfiNav>> cached() async {
    try {
      final f = await _file();
      return f.existsSync() ? parseAmfiNav(await f.readAsString()) : const {};
    } catch (_) {
      return const {};
    }
  }

  Future<({Map<String, AmfiNav> navs, bool offline})> load({http.Client? client}) async {
    final f = await _file();
    final fresh = f.existsSync() && DateTime.now().difference(f.lastModifiedSync()) < const Duration(hours: 20);
    if (!fresh) {
      try {
        final r = await (client ?? http.Client()).get(_url).timeout(const Duration(seconds: 25));
        if (r.statusCode == 200 && parseAmfiNav(r.body).isNotEmpty) {
          await f.writeAsString(r.body);
          return (navs: parseAmfiNav(r.body), offline: false);
        }
      } catch (_) {}
      if (!f.existsSync()) return (navs: <String, AmfiNav>{}, offline: true);
      return (navs: parseAmfiNav(await f.readAsString()), offline: true);
    }
    return (navs: parseAmfiNav(await f.readAsString()), offline: false);
  }
}
