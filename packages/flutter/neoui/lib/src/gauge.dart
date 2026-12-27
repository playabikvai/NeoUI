import 'dart:math' as math;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:material_ui/material_ui.dart';

import 'accessibility.dart';
import 'style.dart';

/// How a [NeoGauge] is drawn, as SwiftUI's gauge styles.
enum NeoGaugeStyle {
  /// A capsule track filled to the value, with its label above and its
  /// minimum and maximum below (`.linearCapacity`).
  linearCapacity,

  /// An open ring with a marker at the value and the current value in the
  /// middle (`.accessoryCircular`).
  accessoryCircular,

  /// A closed ring filled to the value around the current value
  /// (`.accessoryCircularCapacity`).
  accessoryCircularCapacity,
}

/// iOS's gauge (SwiftUI's `Gauge`): a value within a range, shown as a
/// filled capsule or ring. A new [value] eases into place.
///
/// ```dart
/// NeoGauge(value: 0.62, label: 'Storage', currentValueLabel: '62 GB',
///     minLabel: '0', maxLabel: '100 GB')
/// NeoGauge(value: 72, min: 0, max: 100,
///     style: NeoGaugeStyle.accessoryCircular, currentValueLabel: '72')
/// ```
class NeoGauge extends StatefulWidget {
  const NeoGauge({
    super.key,
    required this.value,
    this.min = 0,
    this.max = 1,
    this.style = NeoGaugeStyle.linearCapacity,
    this.label,
    this.currentValueLabel,
    this.minLabel,
    this.maxLabel,
    this.color,
    this.colors,
    this.size = 58,
    this.semanticLabel,
  }) : assert(max > min);

  final double value;
  final double min;
  final double max;
  final NeoGaugeStyle style;

  /// What the gauge measures, above a linear gauge.
  final String? label;

  /// The value as text: above a linear gauge at its trailing end, in the
  /// middle of a circular one.
  final String? currentValueLabel;
  final String? minLabel;
  final String? maxLabel;

  /// The fill: the [NeoTheme]'s accent by default.
  final Color? color;

  /// A gradient along the track from minimum to maximum, instead of
  /// [color] (at least two colors).
  final List<Color>? colors;

  /// A circular gauge's diameter.
  final double size;

  /// What screen readers call it; defaults to [label].
  final String? semanticLabel;

  @override
  State<NeoGauge> createState() => _NeoGaugeState();
}

class _NeoGaugeState extends State<NeoGauge>
    with SingleTickerProviderStateMixin {
  double get _fraction =>
      ((widget.value - widget.min) / (widget.max - widget.min)).clamp(0.0, 1.0);

  late final AnimationController _t = AnimationController(
    vsync: this,
    value: _fraction,
  );

  @override
  void didUpdateWidget(NeoGauge old) {
    super.didUpdateWidget(old);
    // Only a new value moves the fill: an unrelated rebuild mid-animation
    // must not restart the ease from where the fill happens to be.
    final double was = ((old.value - old.min) / (old.max - old.min)).clamp(
      0.0,
      1.0,
    );
    if (_fraction != was) {
      _t.animateTo(
        _fraction,
        duration: NeoAccessibility.of(context)
            .motion(const Duration(milliseconds: 480)),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final NeoFonts fonts = NeoTheme.of(context).fonts;
    final Color label = neoLabel(context);
    final Color secondary = label.withValues(alpha: .6);
    final painter = _GaugePainter(
      t: _t,
      style: widget.style,
      fill: widget.color ?? neoAccent(context),
      colors: widget.colors,
      track: neoFill(context),
      marker: Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFF000000)
          : const Color(0xFFFFFFFF),
      rtl: Directionality.maybeOf(context) == TextDirection.rtl,
    );
    TextStyle text(double size, FontWeight weight, Color color) => fonts.apply(
      TextStyle(
        fontSize: size,
        fontWeight: weight,
        color: color,
        decoration: TextDecoration.none,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
    final Widget gauge;
    if (widget.style == NeoGaugeStyle.linearCapacity) {
      final bool top = widget.label != null || widget.currentValueLabel != null;
      final bool bottom = widget.minLabel != null || widget.maxLabel != null;
      gauge = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (top)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.label ?? '',
                      style: text(15, FontWeight.w400, label),
                    ),
                  ),
                  if (widget.currentValueLabel != null)
                    Text(
                      widget.currentValueLabel!,
                      style: text(15, FontWeight.w400, secondary),
                    ),
                ],
              ),
            ),
          RepaintBoundary(
            child: SizedBox(height: 8, child: CustomPaint(painter: painter)),
          ),
          if (bottom)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                children: [
                  Text(
                    widget.minLabel ?? '',
                    style: text(12, FontWeight.w400, secondary),
                  ),
                  const Spacer(),
                  Text(
                    widget.maxLabel ?? '',
                    style: text(12, FontWeight.w400, secondary),
                  ),
                ],
              ),
            ),
        ],
      );
    } else {
      final double s = widget.size;
      gauge = SizedBox.square(
        dimension: s,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: RepaintBoundary(child: CustomPaint(painter: painter)),
            ),
            if (widget.currentValueLabel != null)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: s * .16),
                child: FittedBox(
                  child: Text(
                    widget.currentValueLabel!,
                    style: text(s * .31, FontWeight.w600, label),
                  ),
                ),
              ),
            if (widget.style == NeoGaugeStyle.accessoryCircular &&
                (widget.minLabel != null || widget.maxLabel != null))
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      widget.minLabel ?? '',
                      style: text(s * .17, FontWeight.w500, secondary),
                    ),
                    Text(
                      widget.maxLabel ?? '',
                      style: text(s * .17, FontWeight.w500, secondary),
                    ),
                  ],
                ),
              ),
          ],
        ),
      );
    }
    return Semantics(
      label: widget.semanticLabel ?? widget.label,
      value: widget.currentValueLabel ?? '${(_fraction * 100).round()}%',
      container: true,
      excludeSemantics: true,
      child: gauge,
    );
  }
}

class _GaugePainter extends CustomPainter {
  _GaugePainter({
    required this.t,
    required this.style,
    required this.fill,
    required this.colors,
    required this.track,
    required this.marker,
    required this.rtl,
  }) : super(repaint: t);

  final Animation<double> t;
  final NeoGaugeStyle style;
  final Color fill;
  final List<Color>? colors;
  final Color track;
  final Color marker;
  final bool rtl;

  // The open ring's gap faces down: it runs 270 degrees from bottom left.
  static const double _start = math.pi * 3 / 4;
  static const double _sweep = math.pi * 3 / 2;

  Color _colorAt(double f) {
    final List<Color>? c = colors;
    if (c == null || c.length < 2) return fill;
    final double x = f * (c.length - 1);
    final int i = x.floor().clamp(0, c.length - 2);
    return Color.lerp(c[i], c[i + 1], x - i)!;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final double f = t.value;
    switch (style) {
      case NeoGaugeStyle.linearCapacity:
        final double h = size.height;
        final Radius r = Radius.circular(h / 2);
        final RRect whole = RRect.fromRectAndRadius(Offset.zero & size, r);
        canvas.drawRRect(whole, Paint()..color = track);
        canvas.save();
        if (rtl) {
          canvas.translate(size.width, 0);
          canvas.scale(-1, 1);
        }
        final double w = size.width * f;
        if (w > 0) {
          final Paint p = Paint();
          if (colors != null && colors!.length >= 2) {
            p.shader = LinearGradient(colors: colors!)
                .createShader(Offset.zero & size);
          } else {
            p.color = fill;
          }
          canvas.clipRRect(whole);
          canvas.drawRRect(RRect.fromLTRBR(w - math.max(w, h), 0, w, h, r), p);
        }
        canvas.restore();
      case NeoGaugeStyle.accessoryCircular:
        final double d = size.shortestSide;
        final double stroke = d * .1;
        final Offset c = size.center(Offset.zero);
        final Rect ring = Rect.fromCircle(center: c, radius: (d - stroke) / 2);
        final Paint p = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..strokeCap = StrokeCap.round;
        if (colors != null && colors!.length >= 2) {
          p.shader = SweepGradient(
            startAngle: 0,
            endAngle: _sweep,
            colors: colors!,
            transform: const GradientRotation(_start),
          ).createShader(ring);
          canvas.drawArc(ring, _start, _sweep, false, p);
        } else {
          canvas.drawArc(ring, _start, _sweep, false, p..color = track);
          canvas.drawArc(ring, _start, _sweep * f, false, p..color = fill);
        }
        // The marker: a ring at the value, cut out of the track.
        final double a = _start + _sweep * f;
        final Offset m =
            c + Offset(math.cos(a), math.sin(a)) * ((d - stroke) / 2);
        canvas.drawCircle(m, stroke * .78, Paint()..color = marker);
        canvas.drawCircle(m, stroke * .42, Paint()..color = _colorAt(f));
      case NeoGaugeStyle.accessoryCircularCapacity:
        final double d = size.shortestSide;
        final double stroke = d * .1;
        final Offset c = size.center(Offset.zero);
        final Rect ring = Rect.fromCircle(center: c, radius: (d - stroke) / 2);
        final Paint p = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..strokeCap = StrokeCap.round;
        canvas.drawArc(ring, 0, math.pi * 2, false, p..color = track);
        if (f > 0) {
          canvas.drawArc(
            ring,
            -math.pi / 2,
            math.pi * 2 * f,
            false,
            p..color = _colorAt(f),
          );
        }
    }
  }

  @override
  bool shouldRepaint(_GaugePainter old) =>
      old.style != style ||
      old.fill != fill ||
      old.track != track ||
      old.marker != marker ||
      old.rtl != rtl ||
      !listEquals(old.colors, colors);
}
