// Adapted from adaptive_liquid_glass 0.8.0 (MIT, see LICENSE.adaptive_liquid_glass).
// The public control has no lens builder. Keep internal imports pinned.
// ignore_for_file: implementation_imports
import 'moving_lens.dart';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/gestures.dart'
    show DeviceGestureSettings, LongPressGestureRecognizer;
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:material_ui/material_ui.dart' show Slider, Theme;

import 'package:adaptive_liquid_glass/src/core/effective_glass_mode.dart';
import 'package:adaptive_liquid_glass/src/core/glass_colors.dart';
import 'package:adaptive_liquid_glass/src/core/glass_mode_builder.dart';
import 'package:adaptive_liquid_glass/src/core/glass_render_mode.dart';
import 'package:adaptive_liquid_glass/src/controls/control_metrics.dart';
import 'package:adaptive_liquid_glass/src/controls/slider_geometry.dart';
import 'package:adaptive_liquid_glass/src/controls/slider_scale.dart';
import 'package:adaptive_liquid_glass/src/controls/slider_track.dart';

/// iOS 26's slider: a thin track whose capsule thumb turns into a clear
/// glass lens while dragged.
///
/// ```dart
/// GlassSlider(value: volume, onChanged: (v) => setState(() => volume = v))
/// ```
///
/// Drag anywhere on it, or tap to jump. With [divisions] it snaps, with a
/// selection haptic at each step. Fills from the reading direction's start.
/// Null [onChanged] disables it. On the Material path it is a Material 3
/// [Slider].
///
/// [axis] [Axis.vertical] stands it up, minimum at the bottom, as SwiftUI's
/// `Slider` turned with `.rotationEffect(.degrees(-90))` (Control Center's
/// volume): give it a bounded height. Assistive tech's increase moves the
/// thumb up.
class GlassSlider extends StatefulWidget {
  /// Creates a slider.
  const GlassSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.restoring = false,
    this.onChangeStart,
    this.onChangeEnd,
    Color? tint,
    @Deprecated('Use tint. Will be removed in 1.0.') Color? activeColor,
    this.semanticFormatter,
    this.mode,
    this.axis = Axis.horizontal,
  }) : assert(
         tint == null || activeColor == null,
         'Pass tint only; activeColor is its old name.',
       ),
       tint = tint ?? activeColor,
       assert(min < max, 'min must be less than max'),
       assert(divisions == null || divisions > 0, 'divisions must be > 0');

  /// The current value, from [min] to [max].
  final bool restoring;
  final double value;

  /// Called as the user drags; null disables the slider.
  final ValueChanged<double>? onChanged;

  /// The least value.
  final double min;

  /// The greatest value.
  final double max;

  /// The number of steps between [min] and [max]; null is continuous.
  final int? divisions;

  /// Called when a drag starts, with the value then.
  final ValueChanged<double>? onChangeStart;

  /// Called when a drag ends, with the final value.
  final ValueChanged<double>? onChangeEnd;

  /// The filled part of the track. Defaults to iOS 26's accent blue, as
  /// SwiftUI draws it, or Material 3's colour on the Material path.
  final Color? tint;

  /// The old name of [tint].
  @Deprecated('Use tint. Will be removed in 1.0.')
  Color? get activeColor => tint;

  /// The value as assistive tech reads it; defaults to a percentage.
  final String Function(double value)? semanticFormatter;

  /// The rendering path for the thumb's lens; see [GlassRenderMode].
  final GlassRenderMode? mode;

  /// The track's direction: horizontal, or vertical with [min] at the
  /// bottom.
  final Axis axis;

  @override
  State<GlassSlider> createState() => _GlassSliderState();
}

class _GlassSliderState extends State<GlassSlider>
    with TickerProviderStateMixin {
  /// 0 at rest, 1 held.
  late final AnimationController _press;

  late final AnimationController _travel;
  late final AnimationController _edge;
  double _from = 0;
  late double _target;
  double _speed = 0;
  Duration? _sampleTime;
  double _sampleX = 0;
  bool _touching = false;
  bool _dragging = false;
  double get _raw => _travel.isAnimating
      ? _from +
            (_target - _from) *
                (_dragging ? Curves.easeOutCubic : Curves.easeInOutCubic)
                    .transform(_travel.value)
      : _target;
  // Keep the end stops just inside the travel. After release the
  // resting thumb finishes the remaining distance without a second lift.
  double _stop(double fraction) {
    if (widget.divisions == null || _vertical || _geometry.travel <= 0)
      return fraction;
    final inset = (8 / _geometry.travel).clamp(0.0, .08);
    return inset + fraction * (1 - 2 * inset);
  }

  double get _shown {
    if (_travel.isAnimating)
      return _from +
          (_stop(_target) - _from) *
              (_dragging ? Curves.easeOutCubic : Curves.easeInOutCubic)
                  .transform(_travel.value);
    final progress = const Interval(
      .4,
      1,
      curve: Curves.easeInOut,
    ).transform(_edge.value);
    return _stop(_raw) + (_raw - _stop(_raw)) * progress;
  }

  double get _fill {
    final pos = _shown;
    if (_geometry.travel <= 0) return pos;
    final end = ControlMetrics.sliderThumbWidth / 2 / _geometry.travel;
    if (pos <= end) return pos * 2 - end;
    if (pos >= 1 - end) return pos * 2 - 1 + end;
    return pos;
  }

  void _finishEdge() {
    if (widget.divisions != null &&
        _edge.isDismissed &&
        !_touching &&
        (_target == 0 || _target == 1)) {
      if (MediaQuery.disableAnimationsOf(context)) {
        _edge.value = 1;
      } else {
        _edge.forward(from: 0);
      }
    }
  }

  void _go(double target, int ms, {bool drag = false, bool tap = false}) {
    _from = _shown;
    _target = target;
    _dragging = drag;
    _edge.reset();
    _travel.stop();
    if (MediaQuery.disableAnimationsOf(context) || _from == _stop(target)) {
      _travel.value = 1;
      if (tap && !_touching) {
        _release();
      } else {
        _finishEdge();
      }
      return;
    }
    _travel.duration = Duration(milliseconds: ms);
    _travel.forward(from: 0).then((_) {
      if (!mounted) return;
      if (tap && !_touching) {
        _release();
      } else {
        _finishEdge();
      }
    });
  }

  void _tap(TapUpDetails d) => _set(d.localPosition, tap: true);

  @override
  void didUpdateWidget(GlassSlider old) {
    super.didUpdateWidget(old);
    if (!_touching && old.restoring != widget.restoring)
      _springPress(widget.restoring ? 1 : 0);
    if (_fraction == _target) return;
    if (widget.divisions != null) {
      if (!_touching) _springPress(1);
      _go(_fraction, 370, tap: !_touching);
    } else {
      _travel.stop();
      _target = _fraction;
    }
  }

  void _sample(Offset position, Duration time) {
    final x = _vertical ? position.dy : position.dx;
    final previous = _sampleTime;
    if (previous != null && time > previous) {
      final instant =
          (x - _sampleX).abs() * 1e6 / (time - previous).inMicroseconds;
      _speed = _speed == 0 ? instant : _speed * .5 + instant * .5;
    }
    _sampleX = x;
    _sampleTime = time;
  }

  double _length = 0;

  bool get _enabled => widget.onChanged != null;

  bool get _vertical => widget.axis == Axis.vertical;

  SliderScale get _scale => SliderScale(
    min: widget.min,
    max: widget.max,
    divisions: widget.divisions,
  );

  SliderGeometry get _geometry => SliderGeometry(
    axis: widget.axis,
    length: _length,
    rtl: Directionality.of(context) == TextDirection.rtl,
  );

  double get _fraction => _scale.fractionOf(widget.value);

  void _springPress(double target) {
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _press.value = target;
    } else {
      _press.animateWith(
        SpringSimulation(
          ControlMetrics.press,
          _press.value,
          target,
          _press.velocity,
        ),
      );
    }
  }

  // Created here, not lazily: one first read in dispose would create
  // its ticker on a deactivated element.
  @override
  void initState() {
    super.initState();
    _target = _fraction;
    _edge = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
      value: _target == 0 || _target == 1 ? 1 : 0,
    );
    _travel = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 310),
    );
    _press = AnimationController.unbounded(vsync: this);
  }

  @override
  void dispose() {
    _edge.dispose();
    _travel.dispose();
    _press.dispose();
    super.dispose();
  }

  void _set(Offset local, {bool tap = false}) {
    final value = _scale.valueAt(_geometry.fractionAt(local));
    final target = _scale.fractionOf(value);
    if (target == _target && !tap) return;
    if (widget.divisions != null && target != _target)
      HapticFeedback.selectionClick();
    if (tap) {
      _go(target, widget.divisions == null ? 310 : 355, tap: true);
    } else if (widget.divisions != null) {
      final duration = 175 + 175 / (1 + _speed / 310);
      _go(target, duration.round(), drag: true);
    } else {
      _travel.stop();
      _target = target;
    }
    if (value == widget.value) return;
    widget.onChanged?.call(value);
  }

  @override
  Widget build(BuildContext context) => GlassModeBuilder(
    mode: widget.mode,
    builder: (context, mode) =>
        mode == EffectiveGlassMode.material ? _material() : _glass(context),
  );

  Widget _material() {
    final slider = Slider(
      value: widget.value,
      min: widget.min,
      max: widget.max,
      divisions: widget.divisions,
      onChanged: widget.onChanged,
      onChangeStart: widget.onChangeStart,
      onChangeEnd: widget.onChangeEnd,
      activeColor: widget.tint,
      semanticFormatterCallback: widget.semanticFormatter,
    );
    return _vertical
        ? RotatedBox(
            quarterTurns: 3,
            child: Directionality(
              textDirection: TextDirection.ltr,
              // Its preferred thickness: a Material slider fills a bounded
              // height, which the turn makes the vertical slot's width.
              child: IntrinsicHeight(child: slider),
            ),
          )
        : slider;
  }

  String _label(double value) =>
      widget.semanticFormatter?.call(value) ?? _scale.percent(value);

  Widget _glass(BuildContext context) {
    final active = CupertinoDynamicColor.resolve(
      widget.tint ?? GlassColors.sliderFill,
      context,
    );
    final inactive = Theme.of(context).brightness == Brightness.dark
        ? const Color(0xff303033)
        : CupertinoDynamicColor.resolve(GlassColors.sliderRest, context);
    final scale = _scale;
    final up = scale.valueAt(_fraction + scale.step);
    final down = scale.valueAt(_fraction - scale.step);
    return Semantics(
      slider: true,
      enabled: _enabled,
      value: _label(widget.value),
      increasedValue: _label(up),
      decreasedValue: _label(down),
      onIncrease: _enabled ? () => widget.onChanged!(up) : null,
      onDecrease: _enabled ? () => widget.onChanged!(down) : null,
      child: MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(gestureSettings: const DeviceGestureSettings(touchSlop: 3)),
        child: Listener(
          behavior: HitTestBehavior.opaque,
          onPointerDown: _enabled
              ? (e) {
                  _touching = true;
                  _speed = 0;
                  _sampleTime = null;
                  _sample(e.localPosition, e.timeStamp);
                  _springPress(1);
                  widget.onChangeStart?.call(widget.value);
                }
              : null,
          onPointerMove: _enabled
              ? (e) => _sample(e.localPosition, e.timeStamp)
              : null,
          onPointerCancel: _enabled
              ? (_) {
                  _touching = false;
                  _release();
                }
              : null,
          onPointerUp: _enabled
              ? (_) {
                  _touching = false;
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted && !_travel.isAnimating && _press.value > 0)
                      _springPress(0);
                  });
                }
              : null,
          // Claim a deliberate hold before the parent scroll view can
          // take a vertical excursion. Quick vertical swipes still scroll.
          child: RawGestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            gestures: {
              if (_enabled)
                LongPressGestureRecognizer:
                    GestureRecognizerFactoryWithHandlers<
                      LongPressGestureRecognizer
                    >(
                      () => LongPressGestureRecognizer(
                        duration: const Duration(milliseconds: 150),
                      ),
                      (g) {
                        g.onLongPressMoveUpdate = (d) => _set(d.localPosition);
                        g.onLongPressEnd = (d) {
                          _set(d.localPosition);
                          _release();
                        };
                      },
                    ),
            },
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTapUp: _enabled ? _tap : null,
              onHorizontalDragStart: _enabled && !_vertical
                  ? (d) => _set(d.localPosition)
                  : null,
              onHorizontalDragEnd: _enabled && !_vertical
                  ? (_) => _release()
                  : null,
              onVerticalDragStart: _enabled && _vertical
                  ? (d) => _set(d.localPosition)
                  : null,
              onVerticalDragEnd: _enabled && _vertical
                  ? (_) => _release()
                  : null,
              onHorizontalDragUpdate: _enabled && !_vertical
                  ? (d) => _set(d.localPosition)
                  : null,
              onVerticalDragUpdate: _enabled && _vertical
                  ? (d) => _set(d.localPosition)
                  : null,
              child: Opacity(
                opacity: _enabled ? 1 : 0.5,
                child: SizedBox(
                  width: _vertical ? ControlMetrics.sliderHeight : null,
                  height: _vertical ? null : ControlMetrics.sliderHeight,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      _length = _vertical
                          ? constraints.maxHeight
                          : constraints.maxWidth;
                      return AnimatedBuilder(
                        animation: Listenable.merge([_press, _travel, _edge]),
                        builder: (context, _) => Stack(
                          clipBehavior: Clip.none,
                          fit: StackFit.expand,
                          children: [
                            if (widget.divisions != null && !_vertical)
                              for (int i = 0; i <= widget.divisions!; i++)
                                Positioned(
                                  left:
                                      _geometry.centre(
                                        _stop(i / widget.divisions!),
                                      ) -
                                      2,
                                  top: constraints.maxHeight / 2 + 8,
                                  child: AnimatedOpacity(
                                    key: ValueKey('minute-tick-$i'),
                                    opacity:
                                        (_raw * widget.divisions! - i).abs() <
                                            .21
                                        ? 0
                                        : 1,
                                    duration:
                                        MediaQuery.disableAnimationsOf(context)
                                        ? Duration.zero
                                        : const Duration(milliseconds: 120),
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onSurface
                                            .withValues(alpha: .18),
                                      ),
                                      child: const SizedBox.square(
                                        dimension: 4,
                                      ),
                                    ),
                                  ),
                                ),
                            SliderTrack(
                              geometry: _geometry,
                              thumbBuilder: (_, thumb) => MovingLens(
                                pressed: _press.value,
                                position:
                                    (_geometry.rtl ? -1 : 1) *
                                    _geometry.centre(_shown),
                                slider: true,
                                // Compensate for the rest-scale inset without
                                // changing lens dimensions or track geometry.
                                frame: widget.divisions == null || _vertical
                                    ? null
                                    : (lens, offset, sx, sy) {
                                        final inset =
                                            ControlMetrics.sliderThumbWidth /
                                            2 *
                                            (1 - sx).clamp(0.0, 1.0);
                                        final edge =
                                            (_shown * 2 - 1) *
                                            (_geometry.rtl ? -1 : 1);
                                        return Transform.translate(
                                          offset: Offset(edge * inset, 0),
                                          child: lens,
                                        );
                                      },
                                track: (
                                  active: active,
                                  inactive: inactive,
                                  rtl: _geometry.rtl,
                                  before: _geometry.centre(_shown),
                                  after: _length - _geometry.centre(_shown),
                                ),
                                child: const DecoratedBox(
                                  key: ValueKey('slider-thumb-surface'),
                                  decoration: ShapeDecoration(
                                    shape: StadiumBorder(),
                                    color: GlassColors.thumb,
                                  ),
                                ),
                              ),
                              fillFrom: null,
                              fillTo: _fill,
                              thumbs: [_shown],
                              pressed: [_press.value],
                              active: active,
                              inactive: inactive,
                              mode: widget.mode,
                            ),
                          ],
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

  void _release() {
    _touching = false;
    if (!_travel.isAnimating) _finishEdge();
    _springPress(0);
    widget.onChangeEnd?.call(widget.value);
  }
}
