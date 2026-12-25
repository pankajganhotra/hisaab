import 'package:hisaab_engine/hisaab_engine.dart';
import 'package:material_ui/material_ui.dart';

const _mon = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// Net worth by month: line over the monthly snapshots, first and last month labelled.
class TrendChart extends StatelessWidget {
  const TrendChart({
    super.key,
    required this.points,
    required this.color,
    required this.labelStyle,
  });
  final List<SnapshotPoint> points;
  final Color color;
  final TextStyle labelStyle;

  String _label(String m) =>
      '${_mon[int.parse(m.substring(5)) - 1]} ${m.substring(2, 4)}';

  @override
  Widget build(BuildContext context) {
    if (points.length < 2) {
      return Center(
        child: Text(
          'Your trend appears after your second month.',
          style: labelStyle,
        ),
      );
    }
    return Column(
      children: [
        Expanded(
          child: SizedBox(
            width: double.infinity,
            child: CustomPaint(
              key: const Key('trend'),
              painter: _Line(points, color),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(_label(points.first.month), style: labelStyle),
            Text(_label(points.last.month), style: labelStyle),
          ],
        ),
      ],
    );
  }
}

class _Line extends CustomPainter {
  _Line(this.pts, this.color);
  final List<SnapshotPoint> pts;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final lo = pts.map((p) => p.net).reduce((a, b) => a < b ? a : b);
    final hi = pts.map((p) => p.net).reduce((a, b) => a > b ? a : b);
    final span = (hi - lo) == 0 ? 1 : (hi - lo);
    // Placed by month, so a month without an entry keeps its width.
    int m(int i) => int.parse(pts[i].month.substring(0, 4)) * 12 + int.parse(pts[i].month.substring(5));
    Offset at(int i) => Offset(
      8 + (size.width - 20) * (m(i) - m(0)) / (m(pts.length - 1) - m(0)),
      size.height - 8 - (size.height - 20) * (pts[i].net - lo) / span,
    );
    double secant(int i) => (at(i + 1).dy - at(i).dy) / (at(i + 1).dx - at(i).dx);
    // Slope is zero at a turning point, so the curve never overshoots a real value.
    double slope(int i) {
      if (i == 0) return secant(0);
      if (i == pts.length - 1) return secant(i - 1);
      final a = secant(i - 1), b = secant(i);
      return a * b <= 0 ? 0 : 2 * a * b / (a + b);
    }

    final path = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i < pts.length; i++) {
      final p = at(i - 1), q = at(i), dx = (q.dx - p.dx) / 3;
      path.cubicTo(p.dx + dx, p.dy + slope(i - 1) * dx, q.dx - dx, q.dy - slope(i) * dx, q.dx, q.dy);
    }
    final end = at(pts.length - 1);
    canvas.drawPath(
      Path.from(path)
        ..lineTo(end.dx, size.height)
        ..lineTo(at(0).dx, size.height)
        ..close(),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [color.withValues(alpha: .26), color.withValues(alpha: 0)],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(end, 10, Paint()..color = color.withValues(alpha: .25));
    canvas.drawCircle(end, 5, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_Line o) => o.pts != pts || o.color != color;
}
