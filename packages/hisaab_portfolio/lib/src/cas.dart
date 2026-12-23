import 'package:hisaab_engine/hisaab_engine.dart';

import 'amfi.dart';

enum TxnType { purchase, sip, redemption, switchIn, switchOut, dividendReinvest }

class CasTxn {
  const CasTxn({required this.date, required this.type, required this.amount, required this.unitsMilli, required this.navE4});
  final DateTime date;
  final TxnType type;

  /// Paise; positive = money invested, negative = money received.
  final Paise amount;

  /// Milli-units; negative on redemption/switch-out.
  final int unitsMilli;
  final int navE4;
}

class CasHolding {
  const CasHolding({
    required this.folio,
    required this.isin,
    required this.name,
    required this.openingUnitsMilli,
    required this.closingUnitsMilli,
    required this.statementNavE4,
    required this.statementValue,
    required this.transactions,
  });
  final String folio;
  final String isin;
  final String name;
  final int openingUnitsMilli;
  final int closingUnitsMilli;
  final int statementNavE4;
  final Paise statementValue;
  final List<CasTxn> transactions;
}

class CasStatement {
  const CasStatement(this.from, this.to, this.holdings);
  final DateTime from;
  final DateTime to;
  final List<CasHolding> holdings;
}

/// All or nothing: either [statement] is complete and checked, or it is null and [error] says why.
class CasImport {
  const CasImport.ok(CasStatement this.statement) : error = null;
  const CasImport.fail(String this.error) : statement = null;
  final CasStatement? statement;
  final String? error;
  bool get ok => statement != null;
}

class _Bad implements Exception {
  _Bad(this.msg);
  final String msg;
}

final _period = RegExp(r'(\d{2}-[A-Za-z]{3}-\d{4})\s+To\s+(\d{2}-[A-Za-z]{3}-\d{4})');
final _folio = RegExp(r'^Folio No:\s*([\d\s/]+?)(?:\s+(?:PAN|KYC).*)?$');
final _scheme = RegExp(r'^(.*?)\s*(?:-\s*)?(?:ISIN:\s*(INF[0-9A-Z]{9})|\((INF[0-9A-Z]{9})\))');
final _opening = RegExp(r'^Opening Unit Balance:\s*([\d,.]+)$');
final _closing = RegExp(r'^Closing Unit Balance:\s*([\d,.]+)\s+NAV on \S+:\s*INR\s*([\d,.]+)\s+(?:Total Cost Value:\s*[\d,.]+\s+)?Market Value on \S+:\s*INR\s*([\d,.]+)$');
const _n = r'(\(?[\d,]+\.\d+\)?)';
final _txn = RegExp('^(\\d{2}-[A-Za-z]{3}-\\d{4})\\s+(.+?)\\s+$_n\\s+$_n\\s+([\\d,]+\\.\\d+)\\s+$_n\$');
final _fee = RegExp(r'^\d{2}-[A-Za-z]{3}-\d{4}\s+\*\*\*.*\*\*\*\s+[\d,.]+$');
final _dated = RegExp(r'^\d{2}-[A-Za-z]{3}-\d{4}\b');

int _val(String s, int dp, String what) {
  final neg = s.startsWith('(') && s.endsWith(')');
  final v = parseScaled(s.replaceAll(RegExp(r'[()]'), ''), dp);
  if (v == null) throw _Bad('Unreadable $what "$s"');
  return neg ? -v : v;
}

TxnType _type(String d) {
  final s = d.toLowerCase();
  if (s.contains('switch') && s.contains('out')) return TxnType.switchOut;
  if (s.contains('switch')) return TxnType.switchIn;
  if (s.contains('redemption')) return TxnType.redemption;
  if (s.contains('reinvest')) return TxnType.dividendReinvest;
  if (s.contains('systematic') || s.startsWith('sip')) return TxnType.sip;
  if (s.contains('purchase')) return TxnType.purchase;
  throw _Bad('Unknown transaction "$d"');
}

/// Parses the text of a CAMS/KFintech detailed CAS (extract the PDF text first, in the app).
/// PAN, e-mail and holder name are never read into the result.
CasImport parseCas(String text) {
  try {
    return CasImport.ok(_parse(text));
  } on _Bad catch (e) {
    return CasImport.fail('Could not read this statement: ${e.msg}. Nothing was imported.');
  } on FormatException catch (e) {
    return CasImport.fail('Could not read this statement: ${e.message}. Nothing was imported.');
  }
}

CasStatement _parse(String text) {
  final lines = text.split(RegExp(r'\r?\n')).map((l) => l.trim()).where((l) => l.isNotEmpty).toList();
  final pm = _period.firstMatch(text);
  if (pm == null) throw _Bad('no statement period found');
  final from = parseDmy(pm.group(1)!), to = parseDmy(pm.group(2)!);
  if (from == null || to == null) throw _Bad('bad statement period');

  final holdings = <CasHolding>[];
  String? folio, isin, name;
  int? opening, running;
  var txns = <CasTxn>[];

  for (final l in lines) {
    RegExpMatch? m;
    if ((m = _folio.firstMatch(l)) != null) {
      if (isin != null) throw _Bad('scheme ${name ?? isin} has no closing balance');
      folio = m!.group(1)!.replaceAll(RegExp(r'\s'), '');
    } else if ((m = _scheme.firstMatch(l)) != null) {
      if (folio == null) throw _Bad('scheme before any folio');
      if (isin != null) throw _Bad('scheme ${name ?? isin} has no closing balance');
      isin = m!.group(2) ?? m.group(3);
      name = m.group(1)!.replaceFirst(RegExp(r'^[A-Z0-9]{2,10}-'), '').trim();
      opening = running = null;
      txns = [];
    } else if ((m = _opening.firstMatch(l)) != null) {
      if (isin == null) throw _Bad('opening balance outside a scheme');
      opening = running = _val(m!.group(1)!, 3, 'units');
    } else if ((m = _closing.firstMatch(l)) != null) {
      if (isin == null || opening == null) throw _Bad('closing balance without an opening balance');
      final closing = _val(m!.group(1)!, 3, 'units');
      final nav = _val(m.group(2)!, 4, 'NAV'), value = _val(m.group(3)!, 2, 'value');
      if (running != closing) throw _Bad('units do not add up for $name (transactions give ${running! / 1000}, statement says ${closing / 1000})');
      if ((closing * nav / 100000 - value).abs() > 100) throw _Bad('value does not match units × NAV for $name');
      holdings.add(CasHolding(
        folio: folio!, isin: isin, name: name!, openingUnitsMilli: opening, closingUnitsMilli: closing,
        statementNavE4: nav, statementValue: value, transactions: txns,
      ));
      isin = null;
    } else if (_fee.hasMatch(l)) {
      continue;
    } else if (_dated.hasMatch(l)) {
      if (folio == null) continue; // header lines such as the period
      if (isin == null || running == null) throw _Bad('transaction outside a scheme: "$l"');
      m = _txn.firstMatch(l);
      if (m == null) throw _Bad('unreadable transaction line "$l"');
      final date = parseDmy(m.group(1)!);
      if (date == null) throw _Bad('bad date in "$l"');
      final amt = _val(m.group(3)!, 2, 'amount'), units = _val(m.group(4)!, 3, 'units');
      final navv = _val(m.group(5)!, 4, 'NAV'), bal = _val(m.group(6)!, 3, 'balance');
      if (amt.sign != units.sign) throw _Bad('amount and units disagree in "$l"');
      running = running + units;
      if (running != bal) throw _Bad('balance column does not match in "$l"');
      txns.add(CasTxn(date: date, type: _type(m.group(2)!), amount: amt, unitsMilli: units, navE4: navv));
    }
  }
  if (isin != null) throw _Bad('scheme ${name ?? isin} has no closing balance');
  if (holdings.isEmpty) throw _Bad('no holdings found');
  return CasStatement(dateOnly(from), dateOnly(to), holdings);
}
