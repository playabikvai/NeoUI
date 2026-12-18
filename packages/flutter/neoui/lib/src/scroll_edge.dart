// Liquidum keeps its scroll-edge effect internal to its bars; NeoUI reuses
// it as a stand-alone effect.
// ignore_for_file: implementation_imports
import 'package:liquidum/src/bars/scroll_edge.dart' as liquid;
import 'package:material_ui/material_ui.dart';

/// The edge a [NeoScrollEdgeEffect] covers.
enum NeoScrollEdge { top, bottom }

/// How a [NeoScrollEdgeEffect] softens the content under its edge.
enum NeoScrollEdgeStyle {
  /// Washed toward the background color, as UIKit's soft edge over light
  /// content (and its lighter wash in the dark).
  soft,

  /// Dimmed toward black, as UIKit's edge over dark, busy content.
  dim,
}

/// iOS 26's scroll-edge effect, built as Liquidum's (the one under its glass
/// bars): where content scrolls under a bar, it is blurred a little and
/// washed toward [backgroundColor] (or dimmed, with [NeoScrollEdgeStyle.dim])
/// in a soft step at [extent] points from the [edge]. Put it in a [Stack]
/// over the scrolling content and under the bar; it places itself and lets
/// touches through.
///
/// ```dart
/// Stack(children: [
///   ListView(controller: controller, children: rows),
///   NeoScrollEdgeEffect(controller: controller, extent: 100),
///   myGlassBar,
/// ])
/// ```
///
/// With a [controller], it fades in (in 250ms) while content is scrolled
/// under the edge and out at rest, as UIKit's; without one it always shows.
/// Only the effect itself repaints as it fades.
class NeoScrollEdgeEffect extends StatefulWidget {
  const NeoScrollEdgeEffect({
    super.key,
    this.edge = NeoScrollEdge.top,
    this.controller,
    this.extent,
    this.style = NeoScrollEdgeStyle.soft,
    this.backgroundColor,
  }) : assert(extent == null || extent >= 0);

  final NeoScrollEdge edge;

  /// The scroll view under the edge; the effect shows while it is scrolled
  /// away from this edge.
  final ScrollController? controller;

  /// How far from the [edge] the soft step lies: the bar's height plus the
  /// safe area. By default the top safe area plus 44, or the bottom safe
  /// area plus 48.
  final double? extent;
  final NeoScrollEdgeStyle style;

  /// What a soft edge washes toward: the theme's background by default.
  final Color? backgroundColor;

  /// The effect's reach past the step, into the content (as Liquidum's).
  static const double reachTop = 64.8, reachBottom = 74.8;

  @override
  State<NeoScrollEdgeEffect> createState() => _NeoScrollEdgeEffectState();
}

class _NeoScrollEdgeEffectState extends State<NeoScrollEdgeEffect>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shown = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 250),
    value: widget.controller == null ? 1 : 0,
  );

  @override
  void initState() {
    super.initState();
    widget.controller?.addListener(_check);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _check();
    });
  }

  @override
  void didUpdateWidget(NeoScrollEdgeEffect old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      old.controller?.removeListener(_check);
      widget.controller?.addListener(_check);
      _check();
    }
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_check);
    _shown.dispose();
    super.dispose();
  }

  void _check() {
    final c = widget.controller;
    bool on = true;
    if (c != null) {
      if (!c.hasClients || c.positions.length != 1) {
        on = false;
      } else {
        final p = c.position;
        if (!p.hasContentDimensions || !p.hasPixels) {
          on = false;
        } else {
          on = widget.edge == NeoScrollEdge.top
              ? p.pixels - p.minScrollExtent > 0.5
              : p.maxScrollExtent - p.pixels > 0.5;
        }
      }
    }
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _shown.value = on ? 1 : 0;
    } else if (on &&
        _shown.status != AnimationStatus.forward &&
        _shown.value < 1) {
      _shown.forward();
    } else if (!on &&
        _shown.status != AnimationStatus.reverse &&
        _shown.value > 0) {
      _shown.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final top = widget.edge == NeoScrollEdge.top;
    final padding = MediaQuery.paddingOf(context);
    final extent =
        widget.extent ?? (top ? padding.top + 44 : padding.bottom + 48);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final background =
        widget.backgroundColor ?? Theme.of(context).scaffoldBackgroundColor;
    // Liquidum's looks: a wash of 0.8 (0.6 in the dark), or a dim of 0.25.
    final dim = widget.style == NeoScrollEdgeStyle.dim;
    final double black = dim ? 0.25 : 0;
    final double wash = dim ? 0 : (dark ? 0.6 : 0.8);
    final Widget effect = IgnorePointer(
      child: AnimatedBuilder(
        animation: _shown,
        builder: (context, _) {
          final t = Curves.easeInOut.transform(_shown.value);
          return liquid.ScrollEdgeEffect(
            edge: top ? extent : NeoScrollEdgeEffect.reachBottom,
            barAbove: top,
            blur: top ? t : 0,
            black: black * t,
            wash: wash * t,
            washColor: background,
          );
        },
      ),
    );
    return top
        ? Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: extent + NeoScrollEdgeEffect.reachTop,
            child: effect,
          )
        : Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: extent + NeoScrollEdgeEffect.reachBottom,
            child: effect,
          );
  }
}
