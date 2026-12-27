import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show Theme;

typedef LensTrack = ({
  Color active,
  Color inactive,
  bool rtl,
  double before,
  double after,
});

/// Paint-only response. The parent control owns gestures and values.
class MovingLens extends StatefulWidget {
  const MovingLens({
    super.key,
    required this.pressed,
    required this.position,
    required this.child,
    this.slider = false,
    this.toggleSide = 0,
    this.tint,
    this.track,
    this.frame,
  });
  final double pressed, position;
  final Widget child;
  // A switch uses the exact animated transform to clip its track refraction.
  final Widget Function(Widget lens, double offset, double sx, double sy)?
  frame;
  final bool slider;
  final double toggleSide;
  final Color? tint;
  final LensTrack? track;

  @override
  State<MovingLens> createState() => _MovingLensState();
}

class _MovingLensState extends State<MovingLens>
    with SingleTickerProviderStateMixin {
  late final AnimationController phase = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );
  bool reduced = false;
  double lag = 0;
  Duration last = Duration.zero;

  void sync() {
    if (widget.pressed > 0.05 && !reduced) {
      if (!phase.isAnimating) {
        last = Duration.zero;
        phase.repeat();
      }
    } else if (phase.isAnimating) {
      lag = 0;
      phase.reset();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    reduced = MediaQuery.disableAnimationsOf(context);
    sync();
  }

  @override
  void didUpdateWidget(MovingLens oldWidget) {
    super.didUpdateWidget(oldWidget);
    sync();
    if (phase.isAnimating) {
      lag = (lag + (oldWidget.position - widget.position) * .28).clamp(
        -4.0,
        4.0,
      );
    }
  }

  void decay() {
    if (!phase.isAnimating) return;
    final now = phase.lastElapsedDuration ?? Duration.zero;
    lag *= math.exp(-(now - last).inMicroseconds / 85000);
    last = now;
  }

  @override
  void initState() {
    super.initState();
    phase.addListener(decay);
  }

  @override
  void dispose() {
    phase.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: phase,
    child: widget.child,
    builder: (context, child) {
      final t = widget.pressed < .0001 ? 0.0 : widget.pressed.clamp(0.0, 1.0);
      final a = phase.value * 2 * math.pi;
      final drift = (1.55 * math.sin(a) + .45 * math.sin(3 * a)) * t;
      final stretch = (.035 * math.sin(2 * a) + lag.abs() * .025) * t;
      // At 63 x 28 switch scale the clip's slider is ~32 x 20 at rest,
      // ~58 x 38 held. Keep the track visible through the lens.
      final sx =
          (widget.slider ? .865 + .715 * t : 1 + .58 * t) * (1 + stretch);
      final sy =
          (widget.slider ? .833 + .75 * t : 1 + .58 * t) * (1 - stretch * .55);
      final shift = drift + lag * t + 2.2 * widget.toggleSide * t;
      final lens = Transform.translate(
        offset: Offset(shift, 0),
        transformHitTests: false,
        child: Transform.scale(
          scaleX: sx,
          scaleY: sy,
          child: CustomPaint(
            painter: _Optics(
              t,
              widget.slider,
              widget.track,
              widget.toggleSide,
              widget.tint,
              sx,
              sy,
              drift + lag * t,
              Theme.of(context).brightness == Brightness.dark,
            ),
            child: Opacity(opacity: 1 - t, child: child),
          ),
        ),
      );
      return widget.frame?.call(lens, shift, sx, sy) ?? lens;
    },
  );
}

class _Optics extends CustomPainter {
  const _Optics(
    this.t,
    this.slider,
    this.track,
    this.side,
    this.tint,
    this.sx,
    this.sy,
    this.dx,
    this.dark,
  );
  final double t;
  final bool slider, dark;
  final LensTrack? track;
  final double sx, sy, dx, side;
  final Color? tint;
  @override
  void paint(Canvas c, Size size) {
    final r = Offset.zero & size;
    final pill = RRect.fromRectAndRadius(r, Radius.circular(size.height / 2));
    // Cast a single diffuse shadow throughout the press and return.
    c.save();
    c.clipPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(r.inflate(24))
        ..addRRect(pill),
    );
    c.drawRRect(
      pill.shift(Offset(0, 1 + 1.6 * t)),
      Paint()
        ..color = Color.fromRGBO(
          0,
          0,
          0,
          (slider ? .13 : 0) * (1 - t) + (dark ? .17 : .10) * t,
        )
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 2 + t * 2),
    );
    c.restore();
    if (t == 0) return;
    c.save();
    c.clipRRect(pill);
    Color black(double a) => Color.fromRGBO(0, 0, 0, t * a);
    Color white(double a) => Color.fromRGBO(255, 255, 255, t * a);
    // Refract only the final few logical pixels where the track meets
    // each curved edge. Keep the middle and the value endpoint unchanged.
    // The green reflection follows the moving lens, fading into the
    // top and bottom rim. Draw one curved entry and mirror it in both axes.
    if (tint != null && side != 0) {
      final a = side.abs() * t;
      c.save();
      if (side < 0) {
        c.translate(size.width, 0);
        c.scale(-1, 1);
      }
      for (final top in [true, false]) {
        c.save();
        if (!top) {
          c.translate(0, size.height);
          c.scale(1, -1);
        }
        final flare = Path()
          ..moveTo(0, 12)
          ..lineTo(0, 0)
          ..lineTo(24, 0)
          ..cubicTo(19, .65, 12, .05, 9, 1.1)
          ..cubicTo(6, 2, 4.4, 5.1, 6.5, 5.2)
          ..cubicTo(7.5, 5.4, 10, 5.4, 12, 5.4)
          ..lineTo(12, 12)
          ..close();
        c.drawPath(
          flare,
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: const [0, .11, .45, 1],
              colors: [
                for (final f in [.46, 1.0, 1.0, 1.0])
                  tint!.withValues(alpha: a * f),
              ],
            ).createShader(r),
        );
        c.restore();
      }
      c.restore();
    }
    final bar = track;
    if (bar != null) {
      for (final left in [true, false]) {
        final filled = left != bar.rtl;
        final available = (filled ? bar.before : bar.after) + (left ? dx : -dx);
        final reach = ((available - size.width * sx / 2) / 5).clamp(0.0, 1.0);
        if (reach == 0) continue;
        c.save();
        c.translate(left ? 0 : size.width, size.height / 2);
        c.scale((left ? 1 : -1) / sx, 1 / sy);
        final rise = 3.6 * t * reach;
        final edge = Path()
          ..moveTo(0, -3 - rise)
          ..cubicTo(2, -3, 4, -3, 8, -3)
          ..lineTo(8, 3)
          ..cubicTo(4, 3, 2, 3, 0, 3 + rise)
          ..close();
        c.drawPath(edge, Paint()..color = filled ? bar.active : bar.inactive);
        c.restore();
      }
    }
    c.drawRect(
      r,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: const [0, .09, .29, .49, .78, .96, 1],
          colors: [
            white(.23),
            white(.115),
            dark ? white(.06) : black(.075),
            white(.035),
            white(.075),
            white(.115),
            black(.14),
          ],
        ).createShader(r),
    );
    c.drawRRect(
      pill.deflate(.22),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = .5
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [white(.20), black(.23), black(.29), black(.23), white(.15)],
        ).createShader(r),
    );
    c.restore();
  }

  @override
  bool shouldRepaint(_Optics old) =>
      old.tint != tint ||
      old.side != side ||
      old.track != track ||
      old.sx != sx ||
      old.sy != sy ||
      old.dx != dx ||
      old.t != t ||
      old.slider != slider ||
      old.dark != dark;
}
