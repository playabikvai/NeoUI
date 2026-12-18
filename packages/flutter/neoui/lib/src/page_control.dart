import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'accessibility.dart';
import 'neo_surface.dart';

/// iOS's page control (`UIPageControl`): a row of dots, one per page, the
/// current one brighter.
///
/// The current dot moves to a new page by stretching toward it and letting
/// go of the old one. Tapping before or after the current dot goes back or
/// forward a page, and dragging along the dots scrubs through them. Give a
/// [controller] and the dot follows the pages' scroll position itself,
/// between pages too.
///
/// ```dart
/// NeoPageControl(
///   count: 5,
///   currentPage: page,
///   onPageChanged: (p) => pages.animateToPage(p, ...),
///   glass: true,
/// )
/// ```
class NeoPageControl extends StatefulWidget {
  const NeoPageControl({
    super.key,
    required this.count,
    required this.currentPage,
    this.onPageChanged,
    this.controller,
    this.glass = false,
    this.activeColor,
    this.inactiveColor,
    this.semanticLabel,
  }) : assert(count > 0);

  final int count;
  final int currentPage;

  /// Called with the page a tap or a drag picked; null makes it read-only.
  final ValueChanged<int>? onPageChanged;

  /// The pages' controller: the current dot follows its scroll position.
  final PageController? controller;

  /// A capsule of glass behind the dots, as UIKit's prominent background.
  final bool glass;

  /// The current dot: the label color by default.
  final Color? activeColor;

  /// The other dots: the active color at 30% by default.
  final Color? inactiveColor;

  /// What screen readers call it; "Page" by default.
  final String? semanticLabel;

  /// Distance between dot centers, and a dot's diameter.
  static const double pitch = 16;
  static const double dot = 7;

  @override
  State<NeoPageControl> createState() => _NeoPageControlState();
}

class _NeoPageControlState extends State<NeoPageControl>
    with SingleTickerProviderStateMixin {
  late final AnimationController _position = AnimationController.unbounded(
    vsync: this,
    value: widget.currentPage.toDouble(),
  );
  int? _scrubbed;

  @override
  void didUpdateWidget(NeoPageControl old) {
    super.didUpdateWidget(old);
    if (widget.currentPage != old.currentPage && widget.controller == null) {
      _position.animateTo(
        widget.currentPage.toDouble(),
        duration: NeoAccessibility.of(context)
            .motion(const Duration(milliseconds: 360)),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  @override
  void dispose() {
    _position.dispose();
    super.dispose();
  }

  void _go(int page) {
    final int p = page.clamp(0, widget.count - 1);
    if (p == widget.currentPage || widget.onPageChanged == null) return;
    HapticFeedback.selectionClick();
    widget.onPageChanged!(p);
  }

  double get _inset => widget.glass ? 10 : 6;

  int _pageAt(double dx) => ((dx - _inset) / NeoPageControl.pitch).floor();

  void _tap(TapUpDetails d) {
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final double width = _width;
    final double x = rtl ? width - d.localPosition.dx : d.localPosition.dx;
    final double current =
        _inset + (widget.currentPage + .5) * NeoPageControl.pitch;
    _go(widget.currentPage + (x < current ? -1 : 1));
  }

  void _scrub(Offset local) {
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final double x = rtl ? _width - local.dx : local.dx;
    final int p = _pageAt(x).clamp(0, widget.count - 1);
    if (p != _scrubbed) {
      _scrubbed = p;
      _go(p);
    }
  }

  double get _width => widget.count * NeoPageControl.pitch + _inset * 2;

  @override
  Widget build(BuildContext context) {
    final Color active = widget.activeColor ?? neoLabel(context);
    final Color inactive =
        widget.inactiveColor ??
        active.withValues(
          alpha: NeoAccessibility.of(context).highContrast ? .5 : .3,
        );
    final Listenable position = widget.controller ?? _position;
    double read() {
      final PageController? c = widget.controller;
      if (c != null) {
        return c.hasClients && c.position.hasContentDimensions
            ? (c.page ?? widget.currentPage.toDouble())
            : widget.currentPage.toDouble();
      }
      return _position.value;
    }

    Widget dots = SizedBox(
      width: _width,
      height: widget.glass ? 26 : 22,
      child: CustomPaint(
        painter: _DotsPainter(
          repaint: position,
          read: read,
          count: widget.count,
          inset: _inset,
          active: active,
          inactive: inactive,
          stretch: !NeoAccessibility.of(context).reduceMotion,
          rtl: Directionality.of(context) == TextDirection.rtl,
        ),
      ),
    );
    if (widget.glass) dots = NeoGlassSurface(child: dots);
    final bool enabled = widget.onPageChanged != null;
    return Semantics(
      label: widget.semanticLabel ?? 'Page',
      value: '${widget.currentPage + 1} of ${widget.count}',
      increasedValue: widget.currentPage + 1 < widget.count
          ? '${widget.currentPage + 2} of ${widget.count}'
          : null,
      decreasedValue: widget.currentPage > 0
          ? '${widget.currentPage} of ${widget.count}'
          : null,
      onIncrease: enabled && widget.currentPage + 1 < widget.count
          ? () => _go(widget.currentPage + 1)
          : null,
      onDecrease: enabled && widget.currentPage > 0
          ? () => _go(widget.currentPage - 1)
          : null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapUp: enabled ? _tap : null,
        onHorizontalDragStart: enabled
            ? (d) {
                _scrubbed = widget.currentPage;
                _scrub(d.localPosition);
              }
            : null,
        onHorizontalDragUpdate: enabled ? (d) => _scrub(d.localPosition) : null,
        onHorizontalDragEnd: enabled ? (_) => _scrubbed = null : null,
        child: RepaintBoundary(child: dots),
      ),
    );
  }
}

class _DotsPainter extends CustomPainter {
  _DotsPainter({
    required Listenable repaint,
    required this.read,
    required this.count,
    required this.inset,
    required this.active,
    required this.inactive,
    required this.stretch,
    required this.rtl,
  }) : super(repaint: repaint);

  final double Function() read;
  final int count;
  final double inset;
  final Color active;
  final Color inactive;
  final bool stretch;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    if (rtl) {
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }
    const double pitch = NeoPageControl.pitch;
    const double r = NeoPageControl.dot / 2;
    final double cy = size.height / 2;
    double cx(double i) => inset + (i + .5) * pitch;
    final Paint off = Paint()..color = inactive;
    for (int i = 0; i < count; i++) {
      canvas.drawCircle(Offset(cx(i.toDouble()), cy), r, off);
    }
    final double p = read().clamp(0.0, (count - 1).toDouble());
    final int i = p.floor();
    final double f = p - i;
    // The current dot stretches toward the next page over the first half
    // of the move and lets go of the old one over the second.
    final double from = stretch
        ? i + math.max(0, f * 2 - 1)
        : p.roundToDouble();
    final double to = stretch ? i + math.min(1, f * 2) : p.roundToDouble();
    canvas.drawRRect(
      RRect.fromLTRBR(
        cx(from) - r,
        cy - r,
        cx(to) + r,
        cy + r,
        const Radius.circular(r),
      ),
      Paint()..color = active,
    );
  }

  @override
  bool shouldRepaint(_DotsPainter old) =>
      old.count != count ||
      old.inset != inset ||
      old.active != active ||
      old.inactive != inactive ||
      old.stretch != stretch ||
      old.rtl != rtl ||
      old.read != read;
}
