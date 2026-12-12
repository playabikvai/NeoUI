// ignore: implementation_imports
import 'package:adaptive_liquid_glass/src/interaction/glass_press_controller.dart';
// ignore: implementation_imports
import 'package:adaptive_liquid_glass/src/core/glass_constants.dart';

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Owns press feedback so the underlying renderer never adds a second flash.
class ButtonMotion extends StatefulWidget {
  const ButtonMotion({
    super.key,
    required this.child,
    required this.label,
    required this.activate,
    this.buoyant = false,
  });
  final Widget child;
  final bool buoyant;
  final String label;
  final VoidCallback? activate;
  @override
  State<ButtonMotion> createState() => _ButtonMotionState();
}

class _ButtonMotionState extends State<ButtonMotion>
    with TickerProviderStateMixin {
  late final phase = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1150),
  );
  late final light = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 105),
    reverseDuration: const Duration(milliseconds: 205),
  )..addStatusListener(_status);
  int? pointer;
  bool reduce = false;
  bool focused = false;
  Alignment origin = Alignment.center;
  double growth = .06;

  void _status(AnimationStatus status) {
    if (status == AnimationStatus.completed &&
        light.value == 1 &&
        pointer == null)
      light.reverse();
    if (status == AnimationStatus.dismissed) phase.reset();
  }

  void _press([Offset? hit]) {
    if (reduce) return;
    // A second press can interrupt either half of the pulse.
    final size = context.size!;
    origin = hit == null || size.isEmpty
        ? Alignment.center
        : Alignment(2 * hit.dx / size.width - 1, 2 * hit.dy / size.height - 1);
    growth = (pressScaleFor(GlassConstants.standard.motion, size) - 1).clamp(
      .02,
      widget.buoyant ? .095 : .065,
    );
    if (!phase.isAnimating) phase.repeat();
    if (light.value > .22) {
      light
          .animateTo(
            light.value * .52,
            duration: const Duration(milliseconds: 42),
          )
          .then((_) {
            if (mounted && !reduce) light.forward();
          });
    } else {
      light.animateTo(1, duration: const Duration(milliseconds: 105));
    }
  }

  void _end() {
    pointer = null;
    if (light.isCompleted && light.value == 1) light.reverse();
  }

  void _activate() {
    _press();
    widget.activate?.call();
  }

  void _reset() {
    pointer = null;
    light.reset();
    phase.reset();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    reduce = MediaQuery.disableAnimationsOf(context);
    if (reduce) _reset();
  }

  @override
  void didUpdateWidget(ButtonMotion old) {
    super.didUpdateWidget(old);
    if (widget.activate == null && old.activate != null) _reset();
  }

  @override
  void dispose() {
    light.dispose();
    phase.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.activate != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.label,
      excludeSemantics: true,
      onTap: enabled ? _activate : null,
      child: FocusableActionDetector(
        enabled: enabled,
        onShowFocusHighlight: (v) => setState(() => focused = v),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              _activate();
              return null;
            },
          ),
        },
        child: Listener(
          behavior: HitTestBehavior.opaque,
          onPointerDown: enabled
              ? (e) {
                  if (pointer == null) {
                    pointer = e.pointer;
                    _press(e.localPosition);
                  }
                }
              : null,
          onPointerCancel: (e) {
            if (pointer == e.pointer) _end();
          },
          onPointerUp: (e) {
            if (pointer == e.pointer) _end();
          },
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTap: widget.activate,
            onTapCancel: _end,
            child: AnimatedBuilder(
              animation: Listenable.merge([light, phase]),
              child: ExcludeFocus(child: IgnorePointer(child: widget.child)),
              builder: (context, child) {
                final t = Curves.easeInOut.transform(light.value);
                final wave = math.sin(phase.value * math.pi * 2);
                final stretch = .012 * t * wave;
                final scale = 1 + growth * Curves.easeOutBack.transform(t);
                return Transform(
                  alignment: Alignment.center,
                  transformHitTests: false,
                  transform: Matrix4.diagonal3Values(
                    scale + stretch,
                    scale - stretch,
                    1,
                  ),
                  child: DecoratedBox(
                    position: DecorationPosition.foreground,
                    decoration: ShapeDecoration(
                      shape: StadiumBorder(
                        side: focused
                            ? const BorderSide(
                                color: Color(0xff2288ff),
                                width: 2,
                              )
                            : BorderSide.none,
                      ),
                      gradient: t == 0
                          ? null
                          : RadialGradient(
                              center: origin,
                              radius: 1.25,
                              colors: [
                                Color.fromRGBO(255, 255, 255, .34 * t),
                                Color.fromRGBO(255, 255, 255, .04 * t),
                              ],
                            ),
                    ),
                    child: child,
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
