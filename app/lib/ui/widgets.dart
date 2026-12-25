import 'dart:math' as math;

import 'package:hisaab_engine/hisaab_engine.dart';
import 'package:material_ui/material_ui.dart';

import 'theme.dart';

HisaabColors hc(BuildContext c) =>
    Theme.of(c).extension<HisaabColors>() ??
    (Theme.of(c).brightness == Brightness.dark ? HisaabColors.dark : HisaabColors.light);

/// Whole rupees: paise only add noise to a wealth figure.
String whole(Paise p) => formatInr((p / 100).round() * 100);

/// A rupee figure, with a quiet rupee sign.
class Money extends StatelessWidget {
  const Money(this.formatted, {super.key, this.textKey, required this.size, this.color});
  final String formatted; // output of formatInr
  final Key? textKey; // key of the inner Text (tests read it)
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? Theme.of(context).colorScheme.onSurface;
    final at = formatted.indexOf('₹') + 1;
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text.rich(
        TextSpan(children: [
          TextSpan(text: formatted.substring(0, at), style: TextStyle(color: c.withValues(alpha: .62), fontWeight: FontWeight.w400)),
          TextSpan(text: formatted.substring(at)),
        ]),
        key: textKey,
        textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.35),
        softWrap: false,
        maxLines: 1,
        style: Theme.of(context).textTheme.displayLarge!.copyWith(fontSize: size, letterSpacing: size * -.04, height: 1.1, color: c),
      ),
    );
  }
}

/// Plain text of a Money (for tests).
String moneyText(Text t) => t.textSpan!.toPlainText();

bool bigText(BuildContext c) => MediaQuery.textScalerOf(c).scale(16) >= 24;

/// The one shape every screen shares: an arc split by share, with the screen's figure inside it.
class ArcGauge extends StatelessWidget {
  const ArcGauge({super.key, required this.parts, this.total, required this.child});

  /// Shares drawn from the left. With [total], the rest of the arc stays empty.
  final List<int> parts;
  final int? total;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    if (bigText(context)) {
      return Column(children: [child, const SizedBox(height: 16), if (parts.isNotEmpty && total == null) ClassBar(values: parts)]);
    }
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: AspectRatio(
          aspectRatio: 2 / (1 + _sinTail),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            builder: (_, v, inner) => CustomPaint(
              painter: _Arc(parts, total, hc(context).ramp, t.colorScheme.onSurface.withValues(alpha: .09), t.brightness == Brightness.dark, v),
              child: inner,
            ),
            child: Align(
              alignment: const Alignment(0, .72),
              child: FractionallySizedBox(widthFactor: .76, child: Column(mainAxisSize: MainAxisSize.min, children: [child])),
            ),
          ),
        ),
      ),
    );
  }
}

const _tail = 12 * math.pi / 180; // how far the arc runs below its centre line
final _sinTail = math.sin(_tail);

class _Arc extends CustomPainter {
  _Arc(this.parts, this.total, this.ramp, this.track, this.glow, this.reveal);
  final List<int> parts;
  final int? total;
  final List<Color> ramp;
  final Color track;
  final bool glow;
  final double reveal;

  @override
  void paint(Canvas canvas, Size size) {
    const w = 13.0;
    final r = size.width / 2 - w / 2, centre = Offset(size.width / 2, size.width / 2);
    final box = Rect.fromCircle(center: centre, radius: r);
    if (glow) {
      canvas.drawCircle(
        centre,
        r,
        Paint()..shader = RadialGradient(colors: [ramp[1].withValues(alpha: .20), ramp[1].withValues(alpha: 0)]).createShader(box),
      );
    }
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round;
    const start = math.pi - _tail, sweep = math.pi + 2 * _tail;
    final cap = w / 2 / r, sum = total ?? parts.fold<int>(0, (a, b) => a + b);
    if (total != null || parts.isEmpty || sum <= 0) {
      canvas.drawArc(box, start + cap, sweep - 2 * cap, false, pen..color = track);
      if (sum <= 0) return;
    }
    // A tiny share still gets a visible dot; the exact shares are in the rows.
    final shares = [for (final p in parts) math.max(p / sum, total == null ? .035 : 0.0)];
    final scale = total == null ? shares.fold<double>(0, (a, b) => a + b) : 1.0;
    var a = start;
    for (var i = 0; i < shares.length; i++) {
      final s = sweep * shares[i] / scale;
      const gap = .012;
      final len = s - 2 * cap - 2 * gap;
      if (s > 0 && a - start < sweep * reveal) {
        canvas.drawArc(box, a + cap + gap, math.max(len * reveal, .001), false, pen..color = ramp[math.min(i, ramp.length - 1)]);
      }
      a += s;
    }
  }

  @override
  bool shouldRepaint(_Arc o) => o.reveal != reveal || o.parts != parts || o.total != total || o.track != track;
}

/// A soft raised surface.
class Panel extends StatelessWidget {
  const Panel({super.key, required this.child, this.onTap, this.padding = const EdgeInsets.all(22)});
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 12),
    child: Material(
      color: Theme.of(context).colorScheme.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(HisaabSize.rSheet),
      clipBehavior: Clip.antiAlias,
      child: InkWell(onTap: onTap, child: Padding(padding: padding, child: child)),
    ),
  );
}

/// Section title with an optional quiet figure on the right.
class SectionHead extends StatelessWidget {
  const SectionHead(this.title, {super.key, this.trailing});
  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(HisaabSize.gutter + 4, 40, HisaabSize.gutter + 4, 12),
      child: EdgePair(
        Text(title, style: t.textTheme.headlineSmall),
        Text(trailing ?? '', style: t.textTheme.bodyLarge?.copyWith(color: t.colorScheme.onSurfaceVariant)),
      ),
    );
  }
}

/// Words on the left, figure on the right; wraps to two lines at large text.
class EdgePair extends StatelessWidget {
  const EdgePair(this.left, this.right, {super.key});
  final Widget left, right;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: Wrap(alignment: WrapAlignment.spaceBetween, crossAxisAlignment: WrapCrossAlignment.center, spacing: 16, children: [left, right]),
  );
}

/// A label over its figure. Figures sit side by side, or stack at large text.
class Stat extends StatelessWidget {
  const Stat(this.label, this.value, {super.key, this.valueKey, this.color});
  final String label, value;
  final Key? valueKey;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurfaceVariant)),
      const SizedBox(height: 2),
      Text(value, key: valueKey, style: t.textTheme.titleLarge?.copyWith(color: color)),
    ]);
  }
}

class StatRow extends StatelessWidget {
  const StatRow(this.stats, {super.key});
  final List<Stat> stats;

  @override
  Widget build(BuildContext context) => bigText(context)
      ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [for (final s in stats) Padding(padding: const EdgeInsets.only(bottom: 12), child: s)])
      : Row(crossAxisAlignment: CrossAxisAlignment.start, children: [for (final s in stats) Expanded(child: s)]);
}

/// Stacked bar of shares. Decorative: the rows beside it carry the figures.
class ClassBar extends StatelessWidget {
  const ClassBar({super.key, required this.values});
  final List<int> values;

  @override
  Widget build(BuildContext context) {
    final ramp = hc(context).ramp;
    return ExcludeSemantics(
      child: SizedBox(
        height: 12,
        child: Row(
          children: [
            for (var i = 0; i < values.length; i++) ...[
              if (i > 0) const SizedBox(width: 3),
              Expanded(
                flex: math.max(values[i], 1),
                child: DecoratedBox(decoration: ShapeDecoration(color: ramp[math.min(i, ramp.length - 1)], shape: const StadiumBorder()), child: const SizedBox.expand()),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// One line of money: mark, name with a quiet second line, value with a quiet second line.
class MoneyRow extends StatelessWidget {
  const MoneyRow({super.key, required this.name, required this.value, this.icon, this.tint, this.sub, this.valueSub, this.valueSubColor, this.onTap});
  final String name, value;
  final IconData? icon;
  final Color? tint, valueSubColor;
  final String? sub, valueSub;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context), text = t.textTheme;
    final quiet = text.bodyMedium?.copyWith(color: t.colorScheme.onSurfaceVariant);
    final big = bigText(context);
    final left = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(name, maxLines: 2, overflow: TextOverflow.ellipsis, style: text.bodyLarge?.copyWith(fontWeight: FontWeight.w500, height: 1.35)),
      if (sub != null)
        Row(mainAxisSize: MainAxisSize.min, children: [
          Flexible(child: Text(sub!, style: quiet)),
          if (onTap != null) Icon(Icons.chevron_right, size: 20, color: t.colorScheme.onSurfaceVariant),
        ]),
    ]);
    final right = Column(crossAxisAlignment: big ? CrossAxisAlignment.start : CrossAxisAlignment.end, children: [
      Text(value, style: text.bodyLarge?.copyWith(fontWeight: FontWeight.w600, height: 1.35)),
      if (valueSub != null) Text(valueSub!, style: quiet?.copyWith(color: valueSubColor)),
    ]);
    final mark = icon == null
        ? null
        : Container(
            width: 44,
            height: 44,
            margin: const EdgeInsets.only(right: 14),
            decoration: BoxDecoration(shape: BoxShape.circle, color: (tint ?? t.colorScheme.primary).withValues(alpha: .16)),
            child: Icon(icon, size: 22, color: Color.lerp(tint ?? t.colorScheme.primary, t.colorScheme.onSurface, .5)),
          );
    return InkWell(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: 68),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        child: big
            ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [left, right])
            : Row(children: [
                ?mark,
                Expanded(child: left),
                const SizedBox(width: 12),
                right,
              ]),
      ),
    );
  }
}

/// Floating capsule nav: Home, Funds, Plan, then the Add capsule.
class CapsuleNav extends StatelessWidget {
  const CapsuleNav({super.key, required this.onFunds, required this.onPlan, required this.onAdd});
  final VoidCallback onFunds, onPlan, onAdd;

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    final dark = s.brightness == Brightness.dark;
    final big = bigText(context);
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
                Icon(i, size: 24, color: sel ? s.onPrimaryContainer : s.onSurfaceVariant),
                if (!big && sel) ...[
                  const SizedBox(width: 6),
                  ExcludeSemantics(child: Text(l, style: Theme.of(context).textTheme.labelLarge?.copyWith(color: sel ? s.onPrimaryContainer : s.onSurfaceVariant, fontWeight: sel ? FontWeight.w600 : FontWeight.w500))),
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
