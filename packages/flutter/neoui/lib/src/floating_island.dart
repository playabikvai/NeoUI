import 'dart:ui' show lerpDouble;

import 'package:flutter/physics.dart';

import 'engine/liquidum.dart' as liquid;

import 'package:material_ui/material_ui.dart';

import 'accessibility.dart';
import 'neo_surface.dart';

/// A floating island of glass, such as a mini player or a live status: a
/// pill showing [child] that grows into a large rounded panel showing
/// [expandedChild], and shrinks back.
///
/// The glass morphs between the two on a spring, its corners rounding from
/// a capsule into the panel's, and the two contents crossfade inside it.
/// An optional [accessory] sits in a glass circle of its own beside the
/// pill; as the island expands, the circle slides in and melts into the
/// panel (they are one Liquidum glass group), staying as a button in its
/// top trailing corner.
///
/// ```dart
/// NeoFloatingIsland(
///   expanded: open,
///   onExpandedChanged: (v) => setState(() => open = v),
///   child: const Text('Now Playing'),
///   expandedChild: PlayerControls(),
///   accessory: const NeoIcon(NeoIcons.play),
/// )
/// ```
///
/// Tapping the pill asks to expand it ([onExpandedChanged] with true);
/// the panel collapses when [expanded] turns false. Only the glass's
/// geometry changes as it moves; both contents are built once.
class NeoFloatingIsland extends StatefulWidget {
  const NeoFloatingIsland({
    super.key,
    required this.child,
    this.expandedChild,
    this.expanded = false,
    this.onExpandedChanged,
    this.accessory,
    this.onAccessoryTap,
    this.collapsedWidth = 220,
    this.collapsedHeight = 52,
    this.expandedWidth,
    this.expandedHeight = 180,
    this.expandedRadius = 34,
  });

  /// The pill's content.
  final Widget child;

  /// The panel's content, laid out at the expanded size.
  final Widget? expandedChild;
  final bool expanded;
  final ValueChanged<bool>? onExpandedChanged;

  /// A glyph in a glass circle beside the pill, such as play or close.
  final Widget? accessory;
  final VoidCallback? onAccessoryTap;

  final double collapsedWidth;
  final double collapsedHeight;

  /// The panel's width: as wide as the island is allowed by default.
  final double? expandedWidth;
  final double expandedHeight;
  final double expandedRadius;

  @override
  State<NeoFloatingIsland> createState() => _NeoFloatingIslandState();
}

class _NeoFloatingIslandState extends State<NeoFloatingIsland>
    with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController.unbounded(
    vsync: this,
    value: widget.expanded ? 1 : 0,
  );

  // UIKit-like: quick, with a slight overshoot.
  static const SpringDescription _spring = SpringDescription(
    mass: 1,
    stiffness: 260,
    damping: 27,
  );

  @override
  void didUpdateWidget(NeoFloatingIsland old) {
    super.didUpdateWidget(old);
    if (widget.expanded != old.expanded) {
      final double target = widget.expanded ? 1 : 0;
      if (NeoAccessibility.of(context).reduceMotion) {
        _t.animateTo(
          target,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
        );
      } else {
        _t
            .animateWith(
              SpringSimulation(_spring, _t.value, target, _t.velocity),
            )
            .whenComplete(() {
              // The spring settles within its tolerance: land exactly.
              if (mounted && !_t.isAnimating) _t.value = target;
            });
      }
    }
  }

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Color label = neoLabel(context);
    final double ch = widget.collapsedHeight;
    const double gap = 12;
    final bool hasAccessory = widget.accessory != null;
    // Built once; the motion below only moves and fades them.
    final Widget collapsed = Semantics(
      button: widget.onExpandedChanged != null,
      onTapHint: widget.onExpandedChanged == null ? null : 'Expand',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onExpandedChanged == null || widget.expanded
            ? null
            : () => widget.onExpandedChanged!(true),
        child: SizedBox(
          width: widget.collapsedWidth,
          height: ch,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: ch * .36),
            child: Center(child: widget.child),
          ),
        ),
      ),
    );
    final Widget accessory = hasAccessory
        ? Semantics(
            button: widget.onAccessoryTap != null,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: widget.onAccessoryTap,
              child: SizedBox.square(
                dimension: ch,
                child: Center(child: widget.accessory),
              ),
            ),
          )
        : const SizedBox.shrink();
    return IconTheme.merge(
      data: IconThemeData(color: label),
      child: DefaultTextStyle.merge(
        style: TextStyle(color: label, decoration: TextDecoration.none),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final double full = constraints.maxWidth.isFinite
                ? constraints.maxWidth
                : 400;
            final double ew = (widget.expandedWidth ?? full).clamp(0, full);
            final double eh = widget.expandedHeight;
            final double pairWidth =
                widget.collapsedWidth + (hasAccessory ? gap + ch : 0);
            final Widget expanded = widget.expandedChild == null
                ? const SizedBox.shrink()
                : SizedBox(width: ew, height: eh, child: widget.expandedChild);
            return AnimatedBuilder(
              animation: _t,
              builder: (context, _) {
                final double t = _t.value;
                final double c = t.clamp(0.0, 1.0);
                final double w = lerpDouble(
                  widget.collapsedWidth,
                  ew,
                  t,
                )!.clamp(ch, full);
                final double h = lerpDouble(ch, eh, t)!.clamp(ch, eh * 1.1);
                // The pair is centered collapsed; the panel centered open.
                final double left0 = (full - pairWidth) / 2;
                final double left1 = (full - ew) / 2;
                final double left = lerpDouble(left0, left1, c)!;
                final double radius = lerpDouble(
                  ch / 2,
                  widget.expandedRadius,
                  c,
                )!.clamp(0, h / 2);
                // The accessory slides into the panel's top trailing corner.
                final double accLeft0 = left0 + widget.collapsedWidth + gap;
                final double accLeft1 = left1 + ew - ch - 6;
                final double accLeft = lerpDouble(accLeft0, accLeft1, c)!;
                final double accTop = lerpDouble(0, 6, c)!;
                // Right to left, the island mirrors: the accessory leads.
                final bool rtl =
                    Directionality.of(context) == TextDirection.rtl;
                final double pillX = rtl ? full - left - w : left;
                final double accX = rtl ? full - accLeft - ch : accLeft;
                return SizedBox(
                  width: full,
                  height: h,
                  child: liquid.GlassGroup(
                    spacing: 6,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned(
                          left: pillX,
                          top: 0,
                          width: w,
                          height: h,
                          child: NeoGlassSurface(
                            radius: radius,
                            interactive: widget.onExpandedChanged != null,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(radius),
                              child: Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  // The pill's content keeps its place
                                  // and fades out over the first half.
                                  PositionedDirectional(
                                    start: 0,
                                    top: 0,
                                    child: IgnorePointer(
                                      ignoring: c > .5,
                                      child: Opacity(
                                        opacity: (1 - c * 2).clamp(0.0, 1.0),
                                        child: collapsed,
                                      ),
                                    ),
                                  ),
                                  PositionedDirectional(
                                    start: 0,
                                    top: 0,
                                    child: IgnorePointer(
                                      ignoring: c < .5,
                                      child: Opacity(
                                        opacity: (c * 2 - 1).clamp(0.0, 1.0),
                                        child: expanded,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        if (hasAccessory)
                          Positioned(
                            left: accX,
                            top: accTop,
                            width: ch,
                            height: ch,
                            child: NeoGlassSurface(
                              interactive: widget.onAccessoryTap != null,
                              child: accessory,
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
