// ignore: implementation_imports
import 'package:adaptive_liquid_glass/src/interaction/glass_press_controller.dart';
// ignore: implementation_imports
import 'package:adaptive_liquid_glass/src/core/glass_constants.dart';

import 'package:flutter/widgets.dart';

/// Owns press feedback so the underlying renderer never adds a second flash.
class ButtonMotion extends StatefulWidget {
  const ButtonMotion({
    super.key,
    required this.child,
    required this.label,
    required this.activate,
    this.buoyant = false,
    this.plain = false,
    this.groupScale,
  });
  final Widget child;
  final ValueNotifier<double>? groupScale;
  final bool buoyant, plain;
  final String label;
  final VoidCallback? activate;
  @override
  State<ButtonMotion> createState() => _ButtonMotionState();
}

class _ButtonMotionState extends State<ButtonMotion>
    with TickerProviderStateMixin {
  late final press = GlassPressController(
    vsync: this,
    motion: GlassConstants.standard.motion,
  );
  bool held = false;
  void _resizeGroup() {
    final scale = widget.groupScale;
    if (scale == null) return;
    // Keep a short tap from deforming the join during the gap spring.
    if (pointer != null && light.value > .55) held = true;
    if (held) scale.value = 1 + press.amount * strength;
    if (press.amount == 0) held = false;
  }

  @override
  void initState() {
    super.initState();
    if (widget.groupScale != null) {
      press.addListener(_resizeGroup);
      light.addListener(_resizeGroup);
    }
  }

  late final light = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 105),
    reverseDuration: const Duration(milliseconds: 205),
  )..addStatusListener(_status);
  int? pointer;
  bool reduce = false;
  bool focused = false;
  Alignment origin = Alignment.center;
  double strength = 0;

  void _status(AnimationStatus status) {
    if (status == AnimationStatus.completed &&
        light.value == 1 &&
        pointer == null) {
      press.up();
      light.reverse();
    }
  }

  void _press([Offset? hit]) {
    if (reduce) return;
    // A second press can interrupt either half of the pulse.
    final size = context.size!;
    origin = hit == null || size.isEmpty
        ? Alignment.center
        : Alignment(2 * hit.dx / size.width - 1, 2 * hit.dy / size.height - 1);
    final growth = pressScaleFor(GlassConstants.standard.motion, size) - 1;
    strength = growth > 0
        ? ((widget.buoyant ? .11 : .085) / growth).clamp(0.0, 1.0)
        : 0;
    press.down(hit ?? size.center(Offset.zero), size);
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
    if (light.isCompleted && light.value == 1) {
      press.up();
      light.reverse();
    }
  }

  void _activate() {
    _press();
    widget.activate?.call();
  }

  void _reset() {
    pointer = null;
    strength = 0;
    light.reset();
    press.up();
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
    press.dispose();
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
          onPointerMove: (e) {
            if (!reduce && pointer == e.pointer) press.move(e.localPosition);
          },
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
              animation: Listenable.merge([light, press]),
              child: ExcludeFocus(child: IgnorePointer(child: widget.child)),
              builder: (context, child) {
                final t = Curves.easeInOut.transform(light.value);
                final g = press.geometry();
                return Transform(
                  alignment: Alignment.center,
                  transformHitTests: false,
                  transform:
                      Matrix4.diagonal3Values(
                        1 + (g.scaleX - 1) * strength,
                        1 + (g.scaleY - 1) * strength,
                        1,
                      )..setTranslationRaw(
                        g.translation.dx * strength,
                        g.translation.dy * strength,
                        0,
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
                      gradient:
                          widget.groupScale != null || widget.plain || t == 0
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
                    child: widget.plain
                        ? Opacity(opacity: 1 - .42 * t, child: child)
                        : child,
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
