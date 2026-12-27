// Adapted from adaptive_liquid_glass 0.8.0 (MIT, see LICENSE.adaptive_liquid_glass).
// Larger touch targets, animated feedback and bounded hold-to-repeat.
// ignore_for_file: implementation_imports
import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:material_ui/material_ui.dart' show IconButton, Icons;

import 'package:adaptive_liquid_glass/src/core/effective_glass_mode.dart';
import 'package:adaptive_liquid_glass/src/core/glass_colors.dart';
import 'package:adaptive_liquid_glass/src/core/glass_mode_builder.dart';
import 'package:adaptive_liquid_glass/src/core/glass_render_mode.dart';

/// iOS 26's stepper, like SwiftUI's `Stepper`: a capsule with minus and
/// plus halves.
///
/// ```dart
/// GlassStepper(
///   value: count,
///   min: 0,
///   max: 10,
///   onChanged: (v) => setState(() => count = v),
/// )
/// ```
///
/// A half is disabled at its bound. Measured from SwiftUI on iOS 26.4
/// (93 by 31.33 pt). On the Material path it is a pair of icon buttons.
class GlassStepper extends StatefulWidget {
  /// Creates a stepper.
  const GlassStepper({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 100,
    this.step = 1,
    this.decrementLabel = 'Decrement',
    this.incrementLabel = 'Increment',
    this.mode,
  }) : assert(min <= max, 'min must not exceed max');

  /// The current value.
  final double value;

  /// Called with the new value; null disables the stepper.
  final ValueChanged<double>? onChanged;

  /// The least value.
  final double min;

  /// The greatest value.
  final double max;

  /// How much each tap changes the value.
  final double step;

  /// What assistive tech reads for the minus half.
  final String decrementLabel;

  /// What assistive tech reads for the plus half.
  final String incrementLabel;

  /// The rendering path; see [GlassRenderMode].
  final GlassRenderMode? mode;

  /// The capsule's size (measured).
  static const Size size = Size(93, 31.33);

  /// The divider's height (measured).
  static const double dividerHeight = 24;

  /// The minus and plus glyphs' size (13 pt of ink measured).
  static const double glyphSize = 17;

  @override
  State<GlassStepper> createState() => _GlassStepperState();
}

class _GlassStepperState extends State<GlassStepper> {
  /// The half being pressed: -1 minus, 1 plus, 0 none.
  int _pressed = 0;
  Timer? repeat, feedback;
  void _begin(int direction) {
    feedback?.cancel();
    setState(() => _pressed = direction);
  }

  void _tap(int direction) {
    _begin(direction);
    feedback = Timer(const Duration(milliseconds: 120), _end);
    _change(direction);
  }

  void _end() {
    feedback?.cancel();
    repeat?.cancel();
    repeat = null;
    if (_pressed != 0) setState(() => _pressed = 0);
  }

  void _hold(int direction) {
    _end();
    setState(() => _pressed = direction);
    _change(direction);
    repeat = Timer.periodic(const Duration(milliseconds: 145), (_) {
      if (!(direction < 0 ? _canDown : _canUp)) {
        _end();
        return;
      }
      _change(direction);
    });
  }

  @override
  void dispose() {
    feedback?.cancel();
    repeat?.cancel();
    repeat = null;
    super.dispose();
  }

  bool get _canDown =>
      widget.onChanged != null && widget.value - widget.step >= widget.min;

  bool get _canUp =>
      widget.onChanged != null && widget.value + widget.step <= widget.max;

  void _change(int direction) {
    final next = (widget.value + direction * widget.step).clamp(
      widget.min,
      widget.max,
    );
    if (next == widget.value) return;
    HapticFeedback.selectionClick();
    widget.onChanged?.call(next);
  }

  @override
  Widget build(BuildContext context) => GlassModeBuilder(
    mode: widget.mode,
    builder: (context, effective) => effective == EffectiveGlassMode.material
        ? Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.remove),
                tooltip: widget.decrementLabel,
                onPressed: _canDown ? () => _change(-1) : null,
              ),
              IconButton(
                icon: const Icon(Icons.add),
                tooltip: widget.incrementLabel,
                onPressed: _canUp ? () => _change(1) : null,
              ),
            ],
          )
        : _glass(context),
  );

  Widget _half(BuildContext context, int direction) {
    final enabled = direction < 0 ? _canDown : _canUp;
    final colour = CupertinoDynamicColor.resolve(
      enabled ? GlassColors.label : GlassColors.tertiaryLabel,
      context,
    );
    return Expanded(
      child: Semantics(
        button: true,
        enabled: enabled,
        label: direction < 0 ? widget.decrementLabel : widget.incrementLabel,
        // The tap action only while enabled: the detector always has a
        // cancel handler, which would otherwise advertise an inert tap.
        onTap: enabled ? () => _tap(direction) : null,
        child: GestureDetector(
          excludeFromSemantics: true,
          behavior: HitTestBehavior.opaque,
          onLongPressStart: enabled ? (_) => _hold(direction) : null,
          onLongPressEnd: (_) => _end(),
          onLongPressCancel: () {
            if (repeat != null) _end();
          },
          onTapDown: enabled ? (_) => _begin(direction) : null,
          onTapCancel: _end,
          onTapUp: enabled ? (_) => _tap(direction) : null,
          child: Center(
            child: AnimatedContainer(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 110),
              height: GlassStepper.size.height,
              alignment: Alignment.center,
              decoration: ShapeDecoration(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadiusDirectional.horizontal(
                    start: Radius.circular(
                      direction < 0 ? GlassStepper.size.height / 2 : 4,
                    ),
                    end: Radius.circular(
                      direction > 0 ? GlassStepper.size.height / 2 : 4,
                    ),
                  ),
                ),
                color: colour.withValues(
                  alpha: _pressed == direction ? .13 : 0,
                ),
              ),
              child: AnimatedScale(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 150),
                curve: Curves.easeOutBack,
                scale: _pressed == direction ? 1.11 : 1,
                child: Icon(
                  direction < 0 ? CupertinoIcons.minus : CupertinoIcons.plus,
                  size: GlassStepper.glyphSize,
                  color: colour,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _glass(BuildContext context) {
    final ink = CupertinoDynamicColor.resolve(GlassColors.label, context);
    return SizedBox(
      width: GlassStepper.size.width,
      height: 44,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox.fromSize(
            size: GlassStepper.size,
            child: DecoratedBox(
              decoration: ShapeDecoration(
                shape: StadiumBorder(
                  side: BorderSide(
                    width: .6,
                    color: ink.withValues(alpha: .09),
                  ),
                ),
                color: ink.withValues(alpha: .09),
              ),
            ),
          ),
          Row(
            children: [
              _half(context, -1),
              Container(
                width: 1,
                height: GlassStepper.dividerHeight,
                color: ink.withValues(alpha: .17),
              ),
              _half(context, 1),
            ],
          ),
        ],
      ),
    );
  }
}
