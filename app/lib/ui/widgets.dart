import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'theme.dart';

HisaabColors hc(BuildContext c) =>
    Theme.of(c).extension<HisaabColors>() ??
    (Theme.of(c).brightness == Brightness.dark ? HisaabColors.dark : HisaabColors.light);

/// A rupee figure. Fraunces has no good rupee sign, so it is set in Inter.
class Money extends StatelessWidget {
  const Money(
    this.formatted, {
    super.key,
    this.textKey,
    required this.size,
    this.color,
    this.display = true,
    this.maxScale = 1.35,
    this.fit = true,
  });
  final String formatted; // output of formatInr
  final Key? textKey; // key of the inner Text (tests read it)
  final double size;
  final Color? color;
  final bool display; // Fraunces figure; false = Inter
  final double maxScale;
  final bool fit;

  @override
  Widget build(BuildContext context) {
    final neg = formatted.startsWith('-');
    final digits = formatted.replaceFirst('-', '').replaceFirst('₹', '');
    final c = color ?? Theme.of(context).colorScheme.onSurface;
    final base = display
        ? Theme.of(context).textTheme.displayLarge!
        : Theme.of(context).textTheme.titleLarge!;
    final scaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: maxScale);
    final t = Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(top: size * 0.14, right: size * 0.05),
          child: Text(
            '₹',
            textScaler: scaler,
            softWrap: false,
            style: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w500, fontSize: size * 0.45, height: 1, color: c),
          ),
        ),
        Text.rich(
          TextSpan(text: '${neg ? '-' : ''}$digits', style: base.copyWith(fontSize: size, height: 1, color: c)),
          key: textKey,
          textScaler: scaler,
          softWrap: false,
          maxLines: 1,
        ),
      ],
    );
    return fit ? FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: t) : t;
  }
}

/// Plain text of a Money (for tests and semantics).
String moneyText(Text t) {
  final p = t.textSpan!.toPlainText();
  return p.startsWith('-') ? '-₹${p.substring(1)}' : '₹$p';
}

/// The security-print rosette, a port of `guil()` in docs/tvc-208/mock.html.
class GuillochePainter extends CustomPainter {
  const GuillochePainter(this.cx, this.cy, this.radius, this.rings, this.color);
  final double cx, cy, radius;
  final int rings;
  final Color color;

  Path _band(double r0, double a, int n, double phase, double k, double shift) {
    final p = Path();
    for (var t = 0; t <= 540; t++) {
      final th = t / 540 * math.pi * 2;
      final rr = r0 + a * math.sin(n * th + phase) + a * .45 * math.sin((n + 1) * th + k);
      final x = cx + rr * math.cos(th), y = cy + rr * math.sin(th);
      t == 0 ? p.moveTo(x, y) : p.lineTo(x, y);
    }
    return p..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = .6
      ..color = color;
    for (var k = 0; k < rings; k++) {
      final r0 = radius - k * radius * .14, a = r0 * .13, n = 18 + k * 6;
      canvas.drawPath(_band(r0, a, n, 0, k.toDouble(), 0), paint);
      for (var j = 1; j < 4; j++) {
        canvas.drawPath(_band(r0 - j * 3, a, n, j * .5, k.toDouble(), 0), paint);
      }
    }
  }

  @override
  bool shouldRepaint(GuillochePainter o) => o.color != color || o.radius != radius;
}

/// Static rosette, faded at the edge by a radial mask, painted once. It appears
/// after the first frame so it never delays app start.
class Guilloche extends StatefulWidget {
  const Guilloche({super.key, required this.cx, required this.cy, required this.radius, this.rings = 4, this.height = 380});
  final double cx, cy, radius, height;
  final int rings;

  @override
  State<Guilloche> createState() => _GuillocheState();
}

class _GuillocheState extends State<Guilloche> {
  bool _ready = false;
  Timer? _t;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _t = Timer(const Duration(milliseconds: 400), () {
        if (mounted) setState(() => _ready = true);
      });
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) return const SizedBox.expand();
    final cx = widget.cx, cy = widget.cy, radius = widget.radius;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final c = Theme.of(context).colorScheme.primary.withValues(alpha: dark ? .22 : .16);
    return ExcludeSemantics(
      child: IgnorePointer(
        child: RepaintBoundary(
          child: ShaderMask(
            blendMode: BlendMode.dstIn,
            shaderCallback: (r) => RadialGradient(
              center: Alignment((cx / r.width) * 2 - 1, (cy / r.height) * 2 - 1),
              radius: radius * 1.1 / math.min(r.width, r.height) * 1.6,
              colors: const [Color(0xFF000000), Color(0x00000000)],
              stops: const [.3, 1],
            ).createShader(r),
            child: CustomPaint(size: Size.infinite, painter: GuillochePainter(cx, cy, radius, widget.rings, c)),
          ),
        ),
      ),
    );
  }
}

/// The dark theme, used on the indigo panel in both light and dark mode.
final panelTheme = hisaabTheme(Brightness.dark);
const panelGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFF383BA8), Color(0xFF1B1D5C), Color(0xFF14153F)],
  stops: [0, .62, 1],
);

/// The engraved indigo panel that carries the one figure a screen is about.
class NotePanel extends StatelessWidget {
  const NotePanel({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.fromLTRB(8, 8, 8, 0),
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(gradient: panelGradient, borderRadius: BorderRadius.circular(36)),
    child: Theme(
      data: panelTheme,
      child: Material(
        type: MaterialType.transparency,
        child: Stack(children: [
          const Positioned.fill(child: Guilloche(cx: 312, cy: 96, radius: 170)),
          child,
        ]),
      ),
    ),
  );
}

/// Days left in the pay cycle: the ring empties as payday gets closer.
class CycleRing extends StatelessWidget {
  const CycleRing({super.key, required this.left, required this.days});
  final int left, days;

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: 80,
        child: Stack(alignment: Alignment.center, children: [
          SizedBox.square(
            dimension: 72,
            child: CircularProgressIndicator(
              value: left / days,
              strokeWidth: 7,
              strokeCap: StrokeCap.round,
              color: s.primary,
              backgroundColor: s.primary.withValues(alpha: .18),
            ),
          ),
          Text.rich(
            TextSpan(text: '$left\n', children: [TextSpan(text: left == 1 ? 'day' : 'days', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500))]),
            textAlign: TextAlign.center,
            textScaler: TextScaler.noScaling,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 22, height: 1),
          ),
        ]),
      ),
    );
  }
}

/// Stacked 14 dp bar, one semantics node.
class ClassBar extends StatelessWidget {
  const ClassBar({super.key, required this.values, required this.label});
  final List<int> values;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ramp = hc(context).ramp;
    return Semantics(
      label: label,
      child: ExcludeSemantics(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: SizedBox(
            height: 14,
            child: Row(
              children: [
                for (var i = 0; i < values.length; i++) ...[
                  if (i > 0) const SizedBox(width: 3),
                  Expanded(
                    flex: math.max(values[i], 1),
                    child: ColoredBox(color: ramp[math.min(i, ramp.length - 1)], child: const SizedBox.expand()),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class Dot extends StatelessWidget {
  const Dot(this.color, {super.key});
  final Color color;
  @override
  Widget build(BuildContext context) => Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle));
}

/// Hairline row: dot, name, optional second line, value, optional percent. Stacks at large text.
class MoneyRow extends StatelessWidget {
  const MoneyRow({super.key, required this.name, required this.value, this.dot, this.pct, this.sub, this.valueKey});
  final String name, value;
  final String? pct, sub;
  final Color? dot;
  final Key? valueKey;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final big = MediaQuery.textScalerOf(context).scale(16) >= 24;
    final left = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(name, style: text.bodyLarge?.copyWith(fontWeight: FontWeight.w500)),
        if (sub != null) Text(sub!, style: text.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
      ],
    );
    final right = Text(pct == null ? value : '$value  $pct', key: valueKey, style: text.bodyLarge);
    return Container(
      constraints: const BoxConstraints(minHeight: HisaabSize.rowMin),
      padding: const EdgeInsets.symmetric(horizontal: HisaabSize.gutter, vertical: 8),
      decoration: BoxDecoration(border: Border(top: BorderSide(color: hc(context).rule))),
      child: big
          ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Row(children: [if (dot != null) ...[Dot(dot!), const SizedBox(width: 12)], Expanded(child: left)]), right])
          : Row(children: [if (dot != null) ...[Dot(dot!), const SizedBox(width: 12)], Expanded(child: left), const SizedBox(width: 12), right]),
    );
  }
}

/// Floating capsule nav: Home, Funds, Plan, then the Neel Add capsule.
class CapsuleNav extends StatelessWidget {
  const CapsuleNav({super.key, required this.onFunds, required this.onPlan, required this.onAdd});
  final VoidCallback onFunds, onPlan, onAdd;

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    final dark = s.brightness == Brightness.dark;
    final big = MediaQuery.textScalerOf(context).scale(16) >= 24;
    Widget tab(IconData i, String l, VoidCallback? f, {bool sel = false}) => Semantics(
      button: true,
      selected: sel,
      label: l,
      child: Tooltip(
        message: l,
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: f,
          child: Container(
            constraints: const BoxConstraints(minHeight: HisaabSize.touch, minWidth: HisaabSize.touch),
            padding: EdgeInsets.symmetric(horizontal: big ? 12 : 14),
            decoration: ShapeDecoration(shape: const StadiumBorder(), color: sel ? s.primaryContainer : null),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(i, size: 24, color: sel ? hc(context).neelDeep : s.onSurfaceVariant),
                if (!big && sel) ...[
                  const SizedBox(width: 6),
                  ExcludeSemantics(child: Text(l, style: Theme.of(context).textTheme.labelLarge?.copyWith(color: sel ? hc(context).neelDeep : s.onSurfaceVariant, fontWeight: sel ? FontWeight.w600 : FontWeight.w500))),
                ],
              ],
            ),
          ),
        ),
      ),
    );
    final add = Semantics(
      button: true,
      label: 'Add',
      child: Material(
        color: s.primary,
        shape: const StadiumBorder(),
        child: InkWell(
          key: const Key('add'),
          customBorder: const StadiumBorder(),
          onTap: onAdd,
          child: Container(
            constraints: const BoxConstraints(minHeight: 52, minWidth: 52),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.add, color: s.onPrimary),
              if (!big) ...[const SizedBox(width: 6), ExcludeSemantics(child: Text('Add', style: Theme.of(context).textTheme.labelLarge?.copyWith(color: s.onPrimary, fontWeight: FontWeight.w600)))],
            ]),
          ),
        ),
      ),
    );
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: ShapeDecoration(
        color: s.surfaceContainerLowest,
        shape: StadiumBorder(side: dark ? BorderSide(color: hc(context).rule) : BorderSide.none),
        shadows: dark ? null : const [BoxShadow(color: Color(0x24000000), blurRadius: 30, offset: Offset(0, 10))],
      ),
      child: Row(
        children: [
          tab(Icons.home_rounded, 'Home', null, sel: true),
          const SizedBox(width: 2),
          tab(Icons.pie_chart_outline, 'Funds', onFunds),
          const SizedBox(width: 2),
          tab(Icons.event_available_outlined, 'Plan', onPlan),
          const Spacer(),
          add,
        ],
      ),
    );
  }
}

/// Docked full-width capsule used on sheets.
class DockedButton extends StatelessWidget {
  const DockedButton({super.key, required this.label, required this.onPressed});
  final String label;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) => FilledButton(onPressed: onPressed, child: Text(label));
}
