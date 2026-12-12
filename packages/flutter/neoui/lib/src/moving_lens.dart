import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Paint-only response. The package owns hit testing, values and refraction.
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
      // ~50 x 32 held. Compensate for GlassThumb's built-in growth.
      return Transform.translate(
        offset: Offset(drift + lag * t, 0),
        transformHitTests: false,
        child: Transform.scale(
          scaleX:
              (widget.slider ? .865 + .135 * t : 1 + .12 * t) * (1 + stretch),
          scaleY: (widget.slider ? .833 + .027 * t : 1) * (1 - stretch * .55),
          child: child,
        ),
      );
    },
  );
}
