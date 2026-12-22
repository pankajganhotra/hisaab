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
    Offset at(int i) => Offset(
      size.width * i / (pts.length - 1),
      size.height - 8 - (size.height - 16) * (pts[i].net - lo) / span,
    );
    final path = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i < pts.length; i++) {
      path.lineTo(at(i).dx, at(i).dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeJoin = StrokeJoin.round,
    );
    for (var i = 0; i < pts.length; i++) {
      canvas.drawCircle(at(i), 4, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(_Line o) => o.pts != pts || o.color != color;
}
