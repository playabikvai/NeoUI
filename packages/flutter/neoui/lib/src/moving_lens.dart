import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show Theme;

/// Paint-only response. The parent control owns gestures and values.
class MovingLens extends StatefulWidget {
  const MovingLens({
    super.key,
    required this.pressed,
    required this.position,
    required this.child,
    this.slider = false,
  });
  final double pressed, position;
  final Widget child;
  final bool slider;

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
      final t = widget.pressed.clamp(0.0, 1.0);
      final a = phase.value * 2 * math.pi;
      final drift = (1.55 * math.sin(a) + .45 * math.sin(3 * a)) * t;
      final stretch = (.035 * math.sin(2 * a) + lag.abs() * .025) * t;
      // At 63 x 28 switch scale the clip's slider is ~32 x 20 at rest,
      // ~58 x 38 held. Keep the track visible through the lens.
      return Transform.translate(
        offset: Offset(drift + lag * t, 0),
        transformHitTests: false,
        child: Transform.scale(
          scaleX:
              (widget.slider ? .865 + .715 * t : 1 + .58 * t) * (1 + stretch),
          scaleY:
              (widget.slider ? .833 + .75 * t : 1 + .58 * t) *
              (1 - stretch * .55),
          child: CustomPaint(
            painter: _Optics(
              t,
              widget.slider,
              Theme.of(context).brightness == Brightness.dark,
            ),
            child: Opacity(opacity: 1 - t, child: child),
          ),
        ),
      );
    },
  );
}

class _Optics extends CustomPainter {
  const _Optics(this.t, this.slider, this.dark);
  final double t;
  final bool slider, dark;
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
      pill.shift(Offset(0, 1 + 3.5 * t)),
      Paint()
        ..color = Color.fromRGBO(
          0,
          0,
          0,
          (slider ? .13 : 0) * (1 - t) + (dark ? .32 : .115) * t,
        )
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 2 + t * 1.2),
    );
    c.restore();
    if (t == 0) return;
    c.save();
    c.clipRRect(pill);
    Color black(double a) => Color.fromRGBO(0, 0, 0, t * a);
    Color white(double a) => Color.fromRGBO(255, 255, 255, t * a);
    c.drawRect(
      r,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: const [0, .09, .29, .49, .78, .96, 1],
          colors: [
            white(.43),
            white(.115),
            dark ? white(.06) : black(.075),
            white(.035),
            white(.075),
            white(.19),
            black(.14),
          ],
        ).createShader(r),
    );
    // The rim catches light where the track crosses the curved sides.
    for (final side in [-1, 1]) {
      final center = Offset(side < 0 ? 0 : size.width, size.height / 2);
      c.drawCircle(
        center,
        5,
        Paint()
          ..shader = RadialGradient(colors: [black(.15), white(.08), white(0)])
              .createShader(Rect.fromCircle(center: center, radius: 5)),
      );
    }
    c.drawRRect(
      pill.deflate(.22),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = .5
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [black(.29), white(.45), black(.2), white(.56), black(.24)],
        ).createShader(r),
    );
    c.restore();
  }

  @override
  bool shouldRepaint(_Optics old) =>
      old.t != t || old.slider != slider || old.dark != dark;
}
