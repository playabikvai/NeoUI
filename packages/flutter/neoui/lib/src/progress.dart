import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'accessibility.dart';

/// How a [NeoProgressIndicator] is drawn.
enum NeoProgressStyle {
  /// A thin capsule track that fills from the leading edge.
  linear,

  /// A ring that fills clockwise; while indeterminate, iOS's spinner.
  circular,
}

/// iOS's progress indicator (SwiftUI's `ProgressView`).
///
/// With a [value] (0 to 1) it is determinate and eases to each new value;
/// without one it is indeterminate: the linear bar sweeps a segment along
/// its track, the circular one is iOS's eight-spoke activity spinner.
/// Going from one to the other crossfades.
///
/// ```dart
/// NeoProgressIndicator(value: 0.4)          // linear, determinate
/// const NeoProgressIndicator.circular()     // spinner
/// ```
///
/// Only paint changes as it moves: nothing is rebuilt per frame.
class NeoProgressIndicator extends StatefulWidget {
  /// A linear bar, [height] points thick (4 by default), as wide as it is
  /// allowed.
  const NeoProgressIndicator({
    super.key,
    this.value,
    this.color,
    this.trackColor,
    this.height = 4,
    this.semanticLabel,
  }) : style = NeoProgressStyle.linear,
       size = null;

  /// A ring [size] points across (28 by default; the spinner is 20).
  const NeoProgressIndicator.circular({
    super.key,
    this.value,
    this.color,
    this.trackColor,
    this.size,
    this.semanticLabel,
  }) : style = NeoProgressStyle.circular,
       height = 4;

  /// 0 to 1, or null for indeterminate.
  final double? value;
  final NeoProgressStyle style;

  /// The fill: the [NeoTheme]'s accent (the system blue) by default; the
  /// spinner is gray by default.
  final Color? color;

  /// The unfilled track: UIKit's `systemFill` by default.
  final Color? trackColor;
  final double height;
  final double? size;

  /// What screen readers call it, read before its percentage.
  final String? semanticLabel;

  @override
  State<NeoProgressIndicator> createState() => _NeoProgressIndicatorState();
}

class _NeoProgressIndicatorState extends State<NeoProgressIndicator>
    with TickerProviderStateMixin {
  late final AnimationController _value = AnimationController(
    vsync: this,
    value: (widget.value ?? 0).clamp(0.0, 1.0),
  );
  // 1 while determinate, 0 while indeterminate.
  late final AnimationController _mode = AnimationController(
    vsync: this,
    value: widget.value == null ? 0 : 1,
  );
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: Duration(
      milliseconds: widget.style == NeoProgressStyle.linear ? 1500 : 1000,
    ),
  );

  @override
  void initState() {
    super.initState();
    if (widget.value == null) _spin.repeat();
  }

  Duration _motion(Duration d) => NeoAccessibility.of(context).motion(d);

  @override
  void didUpdateWidget(NeoProgressIndicator old) {
    super.didUpdateWidget(old);
    final double? v = widget.value;
    if (v != null && v != old.value) {
      _value.animateTo(
        v.clamp(0.0, 1.0),
        duration: _motion(const Duration(milliseconds: 420)),
        curve: Curves.easeOutCubic,
      );
    }
    if ((v == null) != (old.value == null)) {
      if (v == null && !_spin.isAnimating) _spin.repeat();
      _mode
          .animateTo(
            v == null ? 0 : 1,
            duration: _motion(const Duration(milliseconds: 260)),
            curve: Curves.easeInOut,
          )
          .whenComplete(() {
            if (mounted && widget.value != null) _spin.stop();
          });
    }
  }

  @override
  void dispose() {
    _value.dispose();
    _mode.dispose();
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool linear = widget.style == NeoProgressStyle.linear;
    final Color fill = widget.color ?? neoAccent(context);
    final Color track = widget.trackColor ?? neoFill(context);
    final Color spoke =
        widget.color ??
        (Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFFEBEBF5)
            : const Color(0xFF3C3C43));
    final painter = _ProgressPainter(
      linear: linear,
      value: _value,
      mode: _mode,
      spin: _spin,
      fill: fill,
      track: track,
      spoke: spoke,
      rtl: Directionality.maybeOf(context) == TextDirection.rtl,
    );
    final double? v = widget.value;
    final Widget paint = linear
        ? SizedBox(
            height: widget.height,
            width: double.infinity,
            child: CustomPaint(painter: painter),
          )
        : SizedBox.square(
            dimension: widget.size ?? (v == null ? 20 : 28),
            child: CustomPaint(painter: painter),
          );
    return Semantics(
      label: widget.semanticLabel,
      value: v == null ? null : '${(v.clamp(0.0, 1.0) * 100).round()}%',
      child: RepaintBoundary(child: paint),
    );
  }
}

class _ProgressPainter extends CustomPainter {
  _ProgressPainter({
    required this.linear,
    required this.value,
    required this.mode,
    required this.spin,
    required this.fill,
    required this.track,
    required this.spoke,
    required this.rtl,
  }) : super(repaint: Listenable.merge([value, mode, spin]));

  final bool linear;
  final Animation<double> value;
  final Animation<double> mode;
  final Animation<double> spin;
  final Color fill;
  final Color track;
  final Color spoke;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) =>
      linear ? _linear(canvas, size) : _circular(canvas, size);

  void _linear(Canvas canvas, Size size) {
    final double h = size.height;
    final Radius r = Radius.circular(h / 2);
    final RRect whole = RRect.fromRectAndRadius(Offset.zero & size, r);
    canvas.drawRRect(whole, Paint()..color = track);
    canvas.save();
    canvas.clipRRect(whole);
    if (rtl) {
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }
    final double m = mode.value;
    if (m > 0) {
      final double w = size.width * value.value;
      canvas.drawRRect(
        RRect.fromLTRBR(w - math.max(w, h), 0, w, h, r),
        Paint()..color = fill.withValues(alpha: fill.a * m),
      );
    }
    if (m < 1) {
      // A segment a third of the track wide sweeps across it, easing.
      final double t = Curves.easeInOutCubic.transform(spin.value);
      final double seg = size.width * .32;
      final double x = -seg + (size.width + seg) * t;
      canvas.drawRRect(
        RRect.fromLTRBR(x, 0, x + seg, h, r),
        Paint()..color = fill.withValues(alpha: fill.a * (1 - m)),
      );
    }
    canvas.restore();
  }

  void _circular(Canvas canvas, Size size) {
    final double d = size.shortestSide;
    final Offset c = size.center(Offset.zero);
    final double m = mode.value;
    if (m > 0) {
      final double stroke = math.max(2.5, d * .13);
      final Rect ring = Rect.fromCircle(center: c, radius: (d - stroke) / 2);
      final Paint p = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        ring,
        0,
        math.pi * 2,
        false,
        p..color = track.withValues(alpha: track.a * m),
      );
      final double sweep = math.pi * 2 * value.value;
      if (sweep > 0) {
        canvas.drawArc(
          ring,
          -math.pi / 2,
          sweep,
          false,
          p..color = fill.withValues(alpha: fill.a * m),
        );
      }
    }
    if (m < 1) {
      // UIActivityIndicatorView: eight spokes, the brightest stepping round.
      const int spokes = 8;
      final double step = (spin.value * spokes).floorToDouble();
      final Paint p = Paint()
        ..strokeCap = StrokeCap.round
        ..strokeWidth = d * .1;
      for (int i = 0; i < spokes; i++) {
        final double age = ((step - i) % spokes) / spokes;
        final double a = (1 - age * .85) * (1 - m);
        final double angle = -math.pi / 2 + i * math.pi * 2 / spokes;
        final Offset dir = Offset(math.cos(angle), math.sin(angle));
        canvas.drawLine(
          c + dir * d * .24,
          c + dir * d * .45,
          p..color = spoke.withValues(alpha: spoke.a * a),
        );
      }
    }
  }

  @override
  bool shouldRepaint(_ProgressPainter old) =>
      old.fill != fill ||
      old.track != track ||
      old.spoke != spoke ||
      old.rtl != rtl ||
      old.linear != linear;
}
