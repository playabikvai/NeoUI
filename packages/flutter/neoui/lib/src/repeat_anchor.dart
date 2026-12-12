// Adapted from adaptive_liquid_glass 0.8.0 (MIT, see LICENSE.adaptive_liquid_glass).
// Retain the package anchor, menu panel and spring. Reveal the panel from
// its corner without scaling its labels during the transition.
// ignore_for_file: implementation_imports
import 'dart:ui' show ImageFilter;

import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';

import 'package:adaptive_liquid_glass/src/core/cupertino_l10n.dart';
import 'package:adaptive_liquid_glass/src/core/glass_colors.dart';
import 'package:adaptive_liquid_glass/src/core/glass_render_mode.dart';
import 'package:adaptive_liquid_glass/src/layer/glass_layer.dart';
import 'package:adaptive_liquid_glass/src/layer/glass_layer_scope.dart';
import 'package:adaptive_liquid_glass/src/menu/glass_menu_item.dart';
import 'package:adaptive_liquid_glass/src/menu/glass_menu_panel.dart';
import 'package:adaptive_liquid_glass/src/menu/glass_menu_placement.dart';
import 'package:adaptive_liquid_glass/src/menu/menu_metrics.dart';

/// Opens a glass menu of [items] from whatever [builder] draws; the
/// builder gets the callback that opens it.
///
/// While the menu is open it takes the opener's place, as SwiftUI's does
/// (the opener leaves the tree: hiding native glass is not possible). A
/// tap outside closes it; choosing an item closes it, then runs the item.
class GlassMenuAnchor extends StatefulWidget {
  /// Creates the anchor.
  const GlassMenuAnchor({
    super.key,
    required this.items,
    required this.builder,
    this.placement = GlassMenuPlacement.corner,
    this.mode,
  });

  /// The menu's rows.
  final List<GlassMenuItem> items;

  /// Draws the opener; call the given callback to open the menu.
  final Widget Function(BuildContext context, VoidCallback open) builder;

  /// Where the menu opens.
  final GlassMenuPlacement placement;

  /// The rendering path.
  final GlassRenderMode? mode;

  @override
  State<GlassMenuAnchor> createState() => RepeatAnchorState();
}

class RepeatAnchorState extends State<GlassMenuAnchor>
    with SingleTickerProviderStateMixin {
  final OverlayPortalController _portal = OverlayPortalController();
  final LayerLink _link = LayerLink();

  /// The panel, to hit-test a gliding finger against.
  final GlobalKey<GlassMenuPanelState> _panel = GlobalKey();

  /// The row a glide highlights, if any.
  final ValueNotifier<int?> _highlighted = ValueNotifier(null);

  /// Whether a close is animating: gliding stops for it.
  bool _closing = false;

  // Created in initState: a lazy one first read in dispose would create
  // its ticker on a deactivated element.
  late final AnimationController _open;

  /// The opener's corner (or centre) the menu hangs from.
  Alignment _target = Alignment.topRight;

  /// The menu's matching point.
  Alignment _follower = Alignment.topRight;

  /// The opener's size, kept while the menu stands in for it.
  Size _openerSize = Size.zero;

  /// How far a centred menu moves sideways to stay on screen.
  double _shift = 0;

  @override
  void initState() {
    super.initState();
    _open = AnimationController.unbounded(vsync: this);
  }

  @override
  void dispose() {
    _highlighted.dispose();
    _open.dispose();
    super.dispose();
  }

  bool get _reduceMotion =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  void _show() {
    final box = context.findRenderObject()! as RenderBox;
    _openerSize = box.size;
    final centre = box.localToGlobal(box.size.center(Offset.zero));
    final screen = MediaQuery.sizeOf(context);
    _shift = 0;
    if (widget.placement == GlassMenuPlacement.centred) {
      _target = Alignment.center;
      _follower = Alignment.topCenter;
      // An opener near a side would push the menu off screen.
      const half = MenuMetrics.width / 2;
      const margin = MenuMetrics.screenMargin;
      if (screen.width >= MenuMetrics.width + 2 * margin) {
        final x = centre.dx.clamp(margin + half, screen.width - margin - half);
        _shift = x - centre.dx;
      }
    } else {
      final below = centre.dy < screen.height * 0.6;
      final x = centre.dx > screen.width / 2 ? 1.0 : -1.0;
      // The menu opens over the button, from the button's own corner.
      _target = _follower = Alignment(x, below ? -1 : 1);
    }
    _highlighted.value = null;
    setState(_portal.show);
    if (_reduceMotion) {
      _open.value = 1;
    } else {
      _open.value = 0;
      _open.animateWith(SpringSimulation(MenuMetrics.open, 0, 1, 0));
    }
  }

  Future<void> _hide() async {
    if (!_portal.isShowing || _closing) return;
    _closing = true;
    _highlighted.value = null;
    if (!_reduceMotion) {
      await _open.animateTo(0, duration: MenuMetrics.close);
    }
    _closing = false;
    if (mounted) setState(_portal.hide);
  }

  Future<void> _choose(GlassMenuItem item) async {
    await _hide();
    if (mounted) item.onSelected?.call();
  }

  bool get isOpen => _portal.isShowing && !_closing;
  void close() => _hide();

  @override
  Widget build(BuildContext context) => CompositedTransformTarget(
    link: _link,
    child: OverlayPortal(
      controller: _portal,
      // The menu follows its anchor through a CompositedTransformFollower
      // and paints above the route's shared glass layer. Its local shader
      // layer below travels with the follower; native batching stays out.
      overlayChildBuilder: (context) => GlassLayerOptOut(child: _menu(context)),
      child: _portal.isShowing
          ? SizedBox.fromSize(size: _openerSize)
          : widget.builder(context, _show),
    ),
  );

  Widget _menu(BuildContext context) => Stack(
    children: [
      // Tapping outside closes the menu without reaching the page. For
      // assistive tech it is a labelled dismiss target, as a modal
      // barrier is.
      Positioned.fill(
        child: Semantics(
          label: cupertinoL10n(context).modalBarrierDismissLabel,
          onTap: _hide,
          onDismiss: _hide,
          child: GestureDetector(
            excludeFromSemantics: true,
            behavior: HitTestBehavior.opaque,
            onTap: _hide,
            child: const ColoredBox(color: GlassColors.transparent),
          ),
        ),
      ),
      // Positioned, so the follower is the menu's size.
      Positioned(
        left: 0,
        top: 0,
        child: CompositedTransformFollower(
          link: _link,
          targetAnchor: _target,
          followerAnchor: _follower,
          offset: widget.placement == GlassMenuPlacement.centred
              ? Offset(_shift, -MenuMetrics.pickerOffset)
              : Offset.zero,
          child: AnimatedBuilder(
            animation: _open,
            builder: (context, child) {
              final t = _open.value.clamp(0.0, 1.0);
              if (t == 1) return child!;
              final clarity = const Interval(
                .24,
                .98,
                curve: Curves.easeIn,
              ).transform(t);
              return Opacity(
                opacity: (t * 3).clamp(0.0, 1.0),
                child: ClipPath(
                  clipper: _Reveal(t, _follower),
                  child: ImageFiltered(
                    imageFilter: ImageFilter.blur(
                      sigmaX: 4 * (1 - clarity),
                      sigmaY: 4 * (1 - clarity),
                    ),
                    child: child,
                  ),
                ),
              );
            },
            child: GlassLayerScope(
              child: GlassMenuPanel(
                key: _panel,
                items: widget.items,
                mode: widget.mode,
                onChoose: _choose,
                highlighted: _highlighted,
              ),
            ),
          ),
        ),
      ),
    ],
  );
}

class _Reveal extends CustomClipper<Path> {
  const _Reveal(this.t, this.origin);
  final double t;
  final Alignment origin;
  @override
  Path getClip(Size size) {
    final extent = Size.lerp(const Size.square(30), size, t)!;
    final rect = origin.inscribe(extent, Offset.zero & size);
    final radius =
        extent.shortestSide * .5 +
        (MenuMetrics.cornerRadius - extent.shortestSide * .5) *
            Curves.easeInCubic.transform(t);
    return Path()
      ..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(radius)));
  }

  @override
  bool shouldReclip(_Reveal old) => old.t != t || old.origin != origin;
}
