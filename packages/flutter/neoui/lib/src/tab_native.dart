import 'package:cupertino_native_better/cupertino_native_better.dart' as cn;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform;
import 'package:material_ui/material_ui.dart';

import 'style.dart';
import 'tabs.dart';

/// A tab bar drawn by the platform where it has one: on iOS and macOS the
/// system's own tab bar (UIKit's `UITabBar`, through
/// cupertino_native_better), everywhere else [NeoTabBar], NeoUI's Liquid
/// Glass bar, with the same items and callbacks.
///
/// ```dart
/// NeoTabBarNative(
///   items: const [
///     NeoTabItem(label: 'Home', icon: CupertinoIcons.house),
///     NeoTabItem(label: 'Search', icon: CupertinoIcons.search),
///   ],
///   selectedIndex: index,
///   onSelected: (i) => setState(() => index = i),
/// )
/// ```
///
/// The system bar takes two to five items; its symbols are the items'
/// [IconData] glyphs and its labels use the [NeoTheme]'s font family.
/// Selection and badge changes animate as the platform animates them.
/// With a [routeObserver] it steps aside over pushed pages and modals.
class NeoTabBarNative extends StatelessWidget {
  const NeoTabBarNative({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    this.selectedColor,
    this.routeObserver,
    this.forceFallback = false,
  });

  final List<NeoTabItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  /// The selected tab's tint: the [NeoTheme]'s accent by default.
  final Color? selectedColor;
  final NeoTabBarRouteObserver? routeObserver;

  /// Draws [NeoTabBar] even where a system bar exists.
  final bool forceFallback;

  /// Whether this platform draws the system's tab bar.
  static bool get isNative =>
      defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.macOS;

  @override
  Widget build(BuildContext context) {
    final bool native =
        !forceFallback && isNative && items.length >= 2 && items.length <= 5;
    if (!native) {
      return NeoTabBar(
        items: items,
        selectedIndex: selectedIndex,
        onSelected: onSelected,
        selectedColor: selectedColor,
        routeObserver: routeObserver,
      );
    }
    final NeoThemeData theme = NeoTheme.of(context);
    final Widget bar = cn.CNTabBar(
      items: [
        for (final (i, item) in items.indexed)
          cn.CNTabBarItem(
            label: item.showLabel ? item.labelAt(i) : null,
            semanticLabel: item.labelAt(i),
            customIcon: item.icon ?? NeoTabItem.defaultIcon,
            activeCustomIcon: item.selectedIcon,
            badge: item.badge,
          ),
      ],
      currentIndex: selectedIndex,
      onTap: onSelected,
      tint: selectedColor ?? theme.colors.accent,
      labelFontFamily: theme.fonts.family,
    );
    // The system bar hides itself over pushed pages and modals: the
    // observer reports the routes to it.
    return bar;
  }
}
