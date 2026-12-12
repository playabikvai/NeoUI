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
  double _from = 0;
  double get _shown => _travel.isAnimating
      ? _from +
            (_fraction - _from) * Curves.easeInOutCubic.transform(_travel.value)
      : _fraction;

  void _tap(TapUpDetails d) {
    if (MediaQuery.disableAnimationsOf(context)) {
      _set(d.localPosition);
      _release();
      return;
    }
    _from = _shown;
    _set(d.localPosition, tap: true);
    _travel.forward(from: 0).whenComplete(_release);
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
    _travel = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 310),
    );
    _press = AnimationController.unbounded(vsync: this);
  }

  @override
  void dispose() {
    _travel.dispose();
    _press.dispose();
    super.dispose();
  }

  void _set(Offset local, {bool tap = false}) {
    final value = _scale.valueAt(_geometry.fractionAt(local));
    if (value == widget.value) return;
    if (widget.divisions != null) {
      HapticFeedback.selectionClick();
      if (!tap && !MediaQuery.disableAnimationsOf(context)) {
        _from = _shown;
        _travel.value = 0;
        _travel.animateTo(1, duration: const Duration(milliseconds: 115));
      }
    }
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
              ? (_) {
                  _travel.stop();
                  _springPress(1);
                  widget.onChangeStart?.call(widget.value);
                }
              : null,
          onPointerCancel: _enabled ? (_) => _release() : null,
          onPointerUp: _enabled
              ? (_) {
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
                        animation: Listenable.merge([_press, _travel]),
                        builder: (context, _) => Stack(
                          clipBehavior: Clip.none,
                          fit: StackFit.expand,
                          children: [
                            if (widget.divisions != null && !_vertical)
                              for (int i = 0; i <= widget.divisions!; i++)
                                Positioned(
                                  left:
                                      _geometry.centre(i / widget.divisions!) -
                                      2,
                                  top: constraints.maxHeight / 2 + 8,
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurface
                                          .withValues(alpha: .18),
                                    ),
                                    child: const SizedBox.square(dimension: 4),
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
                                track: (
                                  active: active,
                                  inactive: inactive,
                                  rtl: _geometry.rtl,
                                  before: _geometry.centre(_shown),
                                  after: _length - _geometry.centre(_shown),
                                ),
                                child: const DecoratedBox(
                                  decoration: ShapeDecoration(
                                    shape: StadiumBorder(),
                                    color: GlassColors.thumb,
                                  ),
                                ),
                              ),
                              fillFrom: null,
                              fillTo: _shown,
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
    _springPress(0);
    widget.onChangeEnd?.call(widget.value);
  }
}
