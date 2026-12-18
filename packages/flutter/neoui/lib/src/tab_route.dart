import 'package:cupertino_native_better/cupertino_native_better.dart' as cn;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform, ValueListenable;
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import 'accessibility.dart';

/// Watches a navigator so a tab bar above it can step out of the way:
/// [hidden] turns true while a page is pushed over the navigator's first
/// page (with [hideOnPush]) or a dialog, sheet or other popup is open (with
/// [hideOnModal]), and false once they are popped.
///
/// ```dart
/// final tabRoutes = NeoTabBarRouteObserver();
/// MaterialApp(
///   navigatorObservers: [tabRoutes],
///   builder: (context, child) => Stack(children: [
///     child!,
///     Align(alignment: Alignment.bottomCenter,
///         child: NeoTabBar(routeObserver: tabRoutes, ...)),
///   ]),
/// )
/// ```
///
/// [NeoTabBar] and [NeoTabBarNative] given it slide down off the screen
/// (glass and all, never faded) as the page comes in, and back up as it
/// goes. On iOS and macOS it also reports the routes to the native tab
/// bar, which hides itself over modals as UIKit's does.
class NeoTabBarRouteObserver extends NavigatorObserver {
  NeoTabBarRouteObserver({this.hideOnPush = true, this.hideOnModal = true});

  final bool hideOnPush;
  final bool hideOnModal;

  final List<Route<dynamic>> _routes = <Route<dynamic>>[];
  final ValueNotifier<bool> _hidden = ValueNotifier<bool>(false);
  late final NavigatorObserver? _native =
      defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.macOS
      ? cn.CNTabBarRouteObserver()
      : null;

  /// Whether a tab bar above the navigator should be out of the way.
  ValueListenable<bool> get hidden => _hidden;

  /// [bar], sliding away while [observer] says so.
  static Widget hideWith(NeoTabBarRouteObserver observer, Widget bar) =>
      _RouteHide(hidden: observer.hidden, child: bar);

  void _update() {
    int pages = 0;
    bool modal = false;
    for (final Route<dynamic> r in _routes) {
      if (r is PageRoute) {
        pages++;
      } else if (r is PopupRoute) {
        modal = true;
      }
    }
    final bool next = (hideOnPush && pages > 1) || (hideOnModal && modal);
    if (next == _hidden.value) return;
    // Navigators report pushes while they build; listeners rebuild after.
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) => _update());
    } else {
      _hidden.value = next;
    }
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _routes.add(route);
    _update();
    _native?.didPush(route, previousRoute);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _routes.remove(route);
    _update();
    _native?.didPop(route, previousRoute);
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _routes.remove(route);
    _update();
    _native?.didRemove(route, previousRoute);
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    final int at = oldRoute == null ? -1 : _routes.indexOf(oldRoute);
    if (at >= 0 && newRoute != null) {
      _routes[at] = newRoute;
    } else {
      if (oldRoute != null) _routes.remove(oldRoute);
      if (newRoute != null) _routes.add(newRoute);
    }
    _update();
    _native?.didReplace(newRoute: newRoute, oldRoute: oldRoute);
  }
}

class _RouteHide extends StatefulWidget {
  const _RouteHide({required this.hidden, required this.child});
  final ValueListenable<bool> hidden;
  final Widget child;
  @override
  State<_RouteHide> createState() => _RouteHideState();
}

class _RouteHideState extends State<_RouteHide>
    with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController(
    vsync: this,
    value: widget.hidden.value ? 1 : 0,
  );

  @override
  void initState() {
    super.initState();
    widget.hidden.addListener(_changed);
  }

  @override
  void didUpdateWidget(_RouteHide old) {
    super.didUpdateWidget(old);
    if (old.hidden != widget.hidden) {
      old.hidden.removeListener(_changed);
      widget.hidden.addListener(_changed);
      _changed();
    }
  }

  void _changed() {
    final bool hide = widget.hidden.value;
    _t.animateTo(
      hide ? 1 : 0,
      duration: NeoAccessibility.of(context)
          .motion(Duration(milliseconds: hide ? 300 : 380)),
      curve: hide ? Curves.easeInCubic : Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    widget.hidden.removeListener(_changed);
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double below = MediaQuery.paddingOf(context).bottom + 24;
    return AnimatedBuilder(
      animation: _t,
      child: widget.child,
      builder: (context, child) {
        final double t = _t.value;
        // Moved as a whole by its height plus the space under it.
        return IgnorePointer(
          ignoring: t > 0,
          child: ExcludeSemantics(
            excluding: t == 1,
            child: _SlideDown(amount: t, extra: below, child: child!),
          ),
        );
      },
    );
  }
}

/// Moves [child] down by [amount] of its own height plus [extra].
class _SlideDown extends SingleChildRenderObjectWidget {
  const _SlideDown({
    required this.amount,
    required this.extra,
    required super.child,
  });
  final double amount;
  final double extra;
  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderSlideDown(amount, extra);
  @override
  void updateRenderObject(BuildContext context, _RenderSlideDown r) => r
    ..amount = amount
    ..extra = extra;
}

class _RenderSlideDown extends RenderProxyBox {
  _RenderSlideDown(this._amount, this._extra);
  double _amount;
  double _extra;
  set amount(double v) {
    if (v == _amount) return;
    _amount = v;
    markNeedsPaint();
  }

  set extra(double v) {
    if (v == _extra) return;
    _extra = v;
    markNeedsPaint();
  }

  Offset get _offset => Offset(0, (size.height + _extra) * _amount);

  @override
  void paint(PaintingContext context, Offset offset) =>
      super.paint(context, offset + _offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      result.addWithPaintOffset(
        offset: _offset,
        position: position,
        hitTest: (r, p) => super.hitTestChildren(r, position: p),
      );

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) =>
      transform.translateByDouble(_offset.dx, _offset.dy, 0, 1);
}
