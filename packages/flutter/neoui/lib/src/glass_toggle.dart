// Adapted from adaptive_liquid_glass 0.8.0 (MIT, see LICENSE.adaptive_liquid_glass).
// The public control has no lens builder. Keep internal imports pinned.
// ignore_for_file: implementation_imports
import 'moving_lens.dart';

import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:material_ui/material_ui.dart' show Switch;

import 'package:adaptive_liquid_glass/src/core/effective_glass_mode.dart';
import 'package:adaptive_liquid_glass/src/core/glass_colors.dart';
import 'package:adaptive_liquid_glass/src/core/glass_mode_builder.dart';
import 'package:adaptive_liquid_glass/src/core/glass_render_mode.dart';
import 'package:adaptive_liquid_glass/src/core/glass_system_colors.dart';
import 'package:adaptive_liquid_glass/src/interaction/glass_focus_ring.dart';
import 'package:adaptive_liquid_glass/src/controls/control_metrics.dart';
import 'package:adaptive_liquid_glass/src/controls/glass_thumb.dart';
import 'package:adaptive_liquid_glass/src/controls/glass_toggle_labels.dart';

/// iOS 26's switch: a capsule track whose thumb turns into a clear glass
/// lens while pressed or dragged.
///
/// ```dart
/// GlassToggle(value: wifi, onChanged: (v) => setState(() => wifi = v))
/// ```
///
/// Tap to flip it, or drag the thumb across. Null [onChanged] disables
/// it. Follows the reading direction; with Reduce Motion the thumb moves
/// without animating; with On/Off Labels the track shows iOS's "I" and
/// "O" marks. On the Material path it is a Material 3 [Switch].
class GlassToggle extends StatefulWidget {
  /// Creates a toggle.
  const GlassToggle({
    super.key,
    this.onSettled,
    required this.value,
    required this.onChanged,
    Color? tint,
    @Deprecated('Use tint. Will be removed in 1.0.') Color? activeColor,
    this.mode,
  }) : assert(
         tint == null || activeColor == null,
         'Pass tint only; activeColor is its old name.',
       ),
       tint = tint ?? activeColor;

  /// Whether it is on.
  final ValueChanged<bool>? onSettled;
  final bool value;

  /// Called with the new value; the toggle shows [value] until the parent
  /// rebuilds it. If the parent keeps [value] unchanged, the thumb springs
  /// back to it. Null disables the toggle.
  final ValueChanged<bool>? onChanged;

  /// The track while on. Defaults to system green, or Material 3's colour
  /// on the Material path.
  final Color? tint;

  /// The old name of [tint].
  @Deprecated('Use tint. Will be removed in 1.0.')
  Color? get activeColor => tint;

  /// The rendering path for the thumb's lens; see [GlassRenderMode].
  final GlassRenderMode? mode;

  @override
  State<GlassToggle> createState() => _GlassToggleState();
}

class _GlassToggleState extends State<GlassToggle>
    with TickerProviderStateMixin {
  /// 0 off, 1 on.
  late final AnimationController _position;

  /// 0 at rest, 1 held.
  late final AnimationController _press;

  /// A drag is in progress; its updates own `_position`.
  bool _dragging = false;

  bool get _enabled => widget.onChanged != null;

  bool get _reduceMotion =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  bool get _rtl => Directionality.of(context) == TextDirection.rtl;

  double get _travel =>
      ControlMetrics.toggleWidth -
      ControlMetrics.toggleThumbWidth -
      ControlMetrics.thumbInset * 2;

  void _spring(AnimationController c, SpringDescription spring, double target) {
    if (_reduceMotion) {
      c.value = target;
    } else {
      c.animateWith(SpringSimulation(spring, c.value, target, c.velocity));
    }
  }

  // Created here, not lazily: one first read in dispose would create
  // its ticker on a deactivated element.
  @override
  void initState() {
    super.initState();
    _position = AnimationController.unbounded(
      vsync: this,
      value: widget.value ? 1 : 0,
    );
    _press = AnimationController.unbounded(vsync: this);
  }

  int generation = 0;
  void _settle(int id) {
    if (!mounted || generation != id) return;
    if ((_release?.isActive ?? false) ||
        _position.isAnimating ||
        _press.isAnimating) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _settle(id));
      return;
    }
    widget.onSettled?.call(widget.value);
  }

  @override
  void didUpdateWidget(GlassToggle old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value) {
      final id = ++generation;
      WidgetsBinding.instance.addPostFrameCallback((_) => _settle(id));
      _dragging = false; // The external value wins over any drag.
      _spring(_position, ControlMetrics.slide, widget.value ? 1 : 0);
    }
  }

  @override
  void dispose() {
    _release?.cancel();
    _position.dispose();
    _press.dispose();
    super.dispose();
  }

  Timer? _release;
  void _down() {
    _release?.cancel();
    _spring(_press, ControlMetrics.press, 1);
  }

  void _tap() {
    _down();
    _commit(!widget.value);
    if (_reduceMotion) {
      _up();
      return;
    }
    _release = Timer(const Duration(milliseconds: 185), _up);
  }

  void _up() => _spring(_press, ControlMetrics.press, 0);

  void _commit(bool value) {
    _spring(_position, ControlMetrics.slide, value ? 1 : 0);
    if (value != widget.value) {
      HapticFeedback.lightImpact();
      widget.onChanged?.call(value);
    }
    // If the parent rejects the change, spring back to the authoritative
    // value once this frame has had a chance to rebuild.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.value != value) _reconcile();
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  /// Springs the thumb back to [GlassToggle.value].
  void _reconcile() =>
      _spring(_position, ControlMetrics.slide, widget.value ? 1 : 0);

  void _drag(DragUpdateDetails d) {
    if (!_dragging) return;
    final dx = _rtl ? -d.delta.dx : d.delta.dx;
    _position.value = (_position.value + dx / _travel).clamp(0.0, 1.0);
  }

  /// Ends a drag; an abandoned one just reconciles.
  void _dragEnd() {
    if (!_dragging) {
      _reconcile();
      return;
    }
    _dragging = false;
    _commit(_position.value > 0.5);
  }

  /// A cancelled drag changes nothing.
  void _dragCancel() {
    _dragging = false;
    _reconcile();
  }

  @override
  Widget build(BuildContext context) => GlassModeBuilder(
    mode: widget.mode,
    builder: (context, mode) => mode == EffectiveGlassMode.material
        ? Switch(
            value: widget.value,
            onChanged: widget.onChanged,
            activeTrackColor: widget.tint,
          )
        : _glass(context),
  );

  Widget _glass(BuildContext context) {
    final on = CupertinoDynamicColor.resolve(
      widget.tint ?? GlassSystemColors.green,
      context,
    );
    final off = CupertinoDynamicColor.resolve(GlassColors.toggleOff, context);
    final labels = MediaQuery.onOffSwitchLabelsOf(context);
    return Semantics(
      toggled: widget.value,
      enabled: _enabled,
      onTap: _enabled ? _tap : null,
      child: FocusableActionDetector(
        enabled: _enabled,
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) => _commit(!widget.value),
          ),
        },
        // Keyboard focus rings the track.
        child: GlassFocusRing(
          // The thumb turns to glass on touch, before the gesture is known.
          child: Listener(
            onPointerDown: _enabled ? (_) => _down() : null,
            onPointerUp: _enabled ? (_) => _up() : null,
            onPointerCancel: _enabled ? (_) => _up() : null,
            child: GestureDetector(
              excludeFromSemantics: true,
              onTap: _enabled ? _tap : null,
              onHorizontalDragStart: _enabled ? (_) => _dragging = true : null,
              onHorizontalDragUpdate: _enabled ? _drag : null,
              onHorizontalDragEnd: _enabled ? (_) => _dragEnd() : null,
              onHorizontalDragCancel: _enabled ? _dragCancel : null,
              child: Opacity(
                opacity: _enabled ? 1 : 0.5,
                child: SizedBox(
                  width: ControlMetrics.toggleWidth,
                  height: ControlMetrics.toggleHeight,
                  child: AnimatedBuilder(
                    animation: Listenable.merge([_position, _press]),
                    builder: (context, _) {
                      final p = _position.value.clamp(0.0, 1.0);
                      final x = ControlMetrics.thumbInset + _travel * p;
                      return MovingLens(
                        pressed: _press.value,
                        position: _rtl ? -x : x,
                        toggleSide: (_rtl ? -1 : 1) * (2 * p - 1),
                        tint: Color.lerp(off, on, p),
                        frame: (lens, shift, sx, sy) {
                          const width = ControlMetrics.toggleThumbWidth;
                          const height =
                              ControlMetrics.toggleHeight -
                              2 * ControlMetrics.thumbInset;
                          final center = x + width / 2;
                          final lensRect = Rect.fromCenter(
                            center: Offset(
                              (_rtl
                                      ? ControlMetrics.toggleWidth - center
                                      : center) +
                                  shift,
                              ControlMetrics.toggleHeight / 2,
                            ),
                            width: width * sx,
                            height: height * sy,
                          );
                          return Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Positioned.fill(
                                child: CustomPaint(
                                  painter: _Track(
                                    !_reduceMotion && _press.velocity < 0,
                                    lensRect,
                                    Color.lerp(off, on, p)!,
                                    _rtl ? 1 - p : p,
                                    _press.value.clamp(0.0, 1.0),
                                  ),
                                ),
                              ),
                              if (labels)
                                Positioned.fill(
                                  child: GlassToggleLabels(
                                    position: p,
                                    pressed: _press.value,
                                  ),
                                ),
                              PositionedDirectional(
                                start: x,
                                top: ControlMetrics.thumbInset,
                                bottom: ControlMetrics.thumbInset,
                                width: ControlMetrics.toggleThumbWidth,
                                child: lens,
                              ),
                            ],
                          );
                        },
                        child: GlassThumb(
                          pressed: 0,
                          color: GlassColors.thumb,
                          mode: widget.mode,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Pinch the underlying track toward the lens centre, mirroring in RTL.
class _Track extends CustomPainter {
  final Rect lens;
  final bool closing;
  const _Track(this.closing, this.lens, this.color, this.position, this.t);
  final Color color;
  final double position, t;
  @override
  void paint(Canvas c, Size size) {
    final w = size.width, h = size.height / 2;
    final base = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(h),
    );
    final clip = RRect.fromRectAndRadius(
      lens,
      Radius.circular(lens.height / 2),
    );
    if (t == 0) {
      c.drawRRect(base, Paint()..color = color);
      return;
    }
    // Keep the unaltered stadium visible everywhere outside the moving lens.
    c.drawPath(
      Path.combine(
        PathOperation.difference,
        Path()..addRRect(base),
        Path()..addRRect(clip),
      ),
      Paint()..color = color,
    );
    // Mirror the same circular cap for both directions. The shoulder
    // narrows just inside the lens instead of tapering all the way to a tip.
    final amount = t * (2 * position - 1).abs();
    final inset = 3.2 * amount;
    final radius = h - inset;
    final end = w - 2.5 * amount - radius;
    // Ease the track into the narrower capsule inside the glass.
    final shoulder = w * .35;
    final path = Path()
      ..moveTo(h, 0)
      ..lineTo(shoulder, 0)
      ..cubicTo(shoulder + 3, 0, shoulder - 1, inset, shoulder + 7, inset)
      ..lineTo(end, inset)
      ..arcToPoint(Offset(end, 2 * h - inset), radius: Radius.circular(radius))
      ..lineTo(shoulder + 7, 2 * h - inset)
      ..cubicTo(
        shoulder - 1,
        2 * h - inset,
        shoulder + 3,
        2 * h,
        shoulder,
        2 * h,
      )
      ..lineTo(h, 2 * h)
      ..arcToPoint(Offset(h, 0), radius: Radius.circular(h))
      ..close();
    c.save();
    c.clipRRect(clip);
    if (position < .5) {
      c.translate(w, 0);
      c.scale(-1, 1);
    }
    final paint = Paint()..color = color;
    // Only blur the refracted track, with zero blur at either endpoint.
    if (closing && t > 0 && t < 1)
      paint.maskFilter = MaskFilter.blur(BlurStyle.normal, 8 * t * (1 - t));
    c.drawPath(path, paint);
    c.restore();
  }

  @override
  bool shouldRepaint(_Track old) =>
      old.closing != closing ||
      old.lens != lens ||
      old.t != t ||
      old.position != position ||
      old.color != color;
}
