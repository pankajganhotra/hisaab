/// Money is always whole paise.
typedef Paise = int;

final _amount = RegExp(r'^(\d+)(?:\.(\d{1,2}))?$');

/// Parses "1,23,456.78", "450", "₹ 99.5" into paise.
Paise rupeesToPaise(String input) {
  final s = input.replaceAll(RegExp(r'[₹,\s]'), '');
  final m = _amount.firstMatch(s);
  if (m == null) throw FormatException('Not a rupee amount', input);
  final frac = (m.group(2) ?? '').padRight(2, '0');
  return int.parse(m.group(1)!) * 100 + int.parse(frac);
}

/// "₹1,23,456.78" with Indian grouping; decimals only when paise ≠ 0.
String formatInr(Paise p) {
  final neg = p < 0;
  final a = p.abs();
  final rupees = (a ~/ 100).toString();
  final paise = a % 100;
  String grouped;
  if (rupees.length <= 3) {
    grouped = rupees;
  } else {
    final head = rupees.substring(0, rupees.length - 3);
    final parts = <String>[];
    for (var i = head.length; i > 0; i -= 2) {
      parts.insert(0, head.substring(i - 2 < 0 ? 0 : i - 2, i));
    }
    grouped = '${parts.join(',')},${rupees.substring(rupees.length - 3)}';
  }
  final dec = paise == 0 ? '' : '.${paise.toString().padLeft(2, '0')}';
  return '${neg ? '-' : ''}₹$grouped$dec';
}

/// Splits [total] into [parts]; the remainder goes one paisa each to the first parts.
List<Paise> splitEvenly(Paise total, int parts) {
  if (parts < 1) throw ArgumentError.value(parts, 'parts', 'must be ≥ 1');
  final base = total ~/ parts;
  final rem = total - base * parts;
  return [for (var i = 0; i < parts; i++) base + (i < rem ? 1 : 0)];
}
