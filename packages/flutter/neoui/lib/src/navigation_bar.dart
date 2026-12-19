import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'accessibility.dart';
import 'style.dart';
import '../neoui.dart' show NeoButton, NeoButtonSize;

/// A page's navigation bar, as UIKit's (iOS 26): a centered [title], a back
/// button of glass at the leading end (a chevron that follows the text
/// direction) and [actions] at the trailing end. Put it in a [Scaffold]'s
/// `appBar` in place of Material's `AppBar`.
///
/// ```dart
/// Scaffold(
///   appBar: const NeoNavigationBar(title: 'Settings'),
///   body: ListView(children: rows),
/// )
/// ```
///
/// The bar takes the page's own background, so it never changes color.
/// When the content scrolls under it, a hairline eases in along its bottom
/// edge (and out again at the top), as UIKit's scroll-edge appearance; its
/// height never changes, so nothing under it moves. The back button shows
/// when the page can be popped (or [onBack] is set) and calls [onBack], or
/// pops the page.
class NeoNavigationBar extends StatefulWidget implements PreferredSizeWidget {
  const NeoNavigationBar({
    super.key,
    this.title,
    this.onBack,
    this.automaticallyImplyBack = true,
    this.backLabel,
    this.actions = const [],
    this.backgroundColor,
  });

  /// UIKit's navigation bar height under the status bar.
  static const double height = 54;

  final String? title;

  /// Called when the back button is tapped; otherwise it pops the page.
  final VoidCallback? onBack;

  /// Shows the back button when the page can be popped, even without
  /// [onBack].
  final bool automaticallyImplyBack;

  /// The back button's spoken name; the localized "Back" by default.
  final String? backLabel;

  /// At the trailing end, such as [NeoButton]s.
  final List<Widget> actions;

  /// The page's background by default (the app theme's scaffold color).
  final Color? backgroundColor;

  @override
  Size get preferredSize => const Size.fromHeight(height);

  @override
  State<NeoNavigationBar> createState() => _NeoNavigationBarState();
}

class _NeoNavigationBarState extends State<NeoNavigationBar> {
  ScrollNotificationObserverState? _observer;
  bool _under = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _observer?.removeListener(_scrolled);
    _observer = ScrollNotificationObserver.maybeOf(context);
    _observer?.addListener(_scrolled);
  }

  @override
  void dispose() {
    _observer?.removeListener(_scrolled);
    super.dispose();
  }

  void _scrolled(ScrollNotification n) {
    // The page's own scroll view: the first one down, scrolling vertically.
    if (n is! ScrollUpdateNotification || n.depth != 0) return;
    final ScrollMetrics m = n.metrics;
    final bool under = switch (m.axisDirection) {
      AxisDirection.down => m.extentBefore > 0,
      AxisDirection.up => m.extentAfter > 0,
      _ => _under,
    };
    if (under != _under && mounted) setState(() => _under = under);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final NeoThemeData neo = NeoTheme.of(context);
    final bool dark = theme.brightness == Brightness.dark;
    final Color background =
        widget.backgroundColor ?? theme.scaffoldBackgroundColor;
    final Color label = neoLabel(context);
    final ModalRoute<Object?>? route = ModalRoute.of(context);
    final bool back =
        widget.onBack != null ||
        (widget.automaticallyImplyBack &&
            (route?.impliesAppBarDismissal ?? false));
    final String backLabel =
        widget.backLabel ?? MaterialLocalizations.of(context).backButtonTooltip;
    // UIKit's bar text stops growing at its extra extra large size.
    final TextScaler scaler = MediaQuery.textScalerOf(context)
        .clamp(maxScaleFactor: 1.35);

    final Widget? leading = back
        ? Padding(
            padding: const EdgeInsetsDirectional.only(start: 16),
            child: NeoButton.icon(
              icon: Icons.arrow_back_ios_new_rounded,
              label: backLabel,
              size: NeoButtonSize.large,
              onPressed:
                  widget.onBack ?? () => Navigator.of(context).maybePop(),
            ),
          )
        : null;
    final Widget? title = widget.title == null
        ? null
        : Semantics(
            header: true,
            child: Text(
              widget.title!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textScaler: scaler,
              style: neo.fonts.apply(
                TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -.43,
                  color: label,
                  decoration: TextDecoration.none,
                ),
              ),
            ),
          );
    final Widget? trailing = widget.actions.isEmpty
        ? null
        : Padding(
            padding: const EdgeInsetsDirectional.only(end: 16),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final (i, a) in widget.actions.indexed) ...[
                  if (i > 0) const SizedBox(width: 12),
                  a,
                ],
              ],
            ),
          );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: (dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
          .copyWith(statusBarColor: const Color(0x00000000)),
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: _under ? 1 : 0),
          duration: NeoAccessibility.of(context)
              .motion(const Duration(milliseconds: 220)),
          curve: Curves.easeInOut,
          builder: (context, under, child) => CustomPaint(
            foregroundPainter: _Hairline(
              color: label.withValues(alpha: (dark ? .18 : .14) * under),
              width: 1 / MediaQuery.devicePixelRatioOf(context),
            ),
            child: child,
          ),
          child: ColoredBox(
            color: background,
            child: SafeArea(
              bottom: false,
              child: SizedBox(
                height: NeoNavigationBar.height,
                child: NavigationToolbar(
                  leading: leading,
                  middle: title,
                  trailing: trailing,
                  middleSpacing: 12,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Hairline extends CustomPainter {
  const _Hairline({required this.color, required this.width});
  final Color color;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    if (color.a == 0) return;
    canvas.drawRect(
      Rect.fromLTWH(0, size.height - width, size.width, width),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_Hairline old) => old.color != color || old.width != width;
}
