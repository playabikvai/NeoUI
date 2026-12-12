import 'dart:math' as math;

import 'package:flutter/widgets.dart';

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
          child: t == 0
              ? child
              : DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(40),
                    border: Border.all(
                      color: Color.fromRGBO(30, 30, 34, .30 * t),
                      width: .45,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Color.fromRGBO(0, 0, 0, .18 * t),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                        blurStyle: BlurStyle.outer,
                      ),
                    ],
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: const [0, .055, .32, .54, .92, 1],
                      colors: [
                        Color.fromRGBO(255, 255, 255, .46 * t),
                        Color.fromRGBO(255, 255, 255, .13 * t),
                        Color.fromRGBO(50, 50, 55, .04 * t),
                        Color.fromRGBO(255, 255, 255, .04 * t),
                        Color.fromRGBO(235, 235, 255, .12 * t),
                        Color.fromRGBO(255, 255, 255, .42 * t),
                      ],
                    ),
                  ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Color.fromRGBO(255, 255, 255, 1 - t),
                      borderRadius: BorderRadius.circular(40),
                    ),
                  ),
                ),
        ),
      );
    },
  );
}
