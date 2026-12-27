import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'engine/liquidum.dart' as liquid;
import 'package:material_ui/material_ui.dart';

export 'tab_route.dart' show NeoTabBarRouteObserver;

import 'crisp_icon.dart';
import 'tab_route.dart';
import 'style.dart';

/// One tab of a [NeoTabBar]: plain values only (a label, symbols, a badge
/// and optional colors), so the same description carries over to any
/// platform. Anything left out takes NeoUI's default.
@immutable
class NeoTabItem {
  const NeoTabItem({
    this.label,
    this.icon,
    this.selectedIcon,
    this.badge,
    this.showLabel = true,
    this.id,
    this.selectedColor,
    this.unselectedColor,
    this.badgeColor,
  });

  /// Shown under the symbol and read by screen readers. Defaults to
  /// "Tab 1", "Tab 2" and so on.
  final String? label;

  /// The tab's symbol. Defaults to [NeoTabItem.defaultIcon]; a bar's
  /// [NeoTabBar.search] circle defaults to a magnifying glass.
  final IconData? icon;

  /// The symbol while selected, such as a filled variant. Defaults to [icon].
  final IconData? selectedIcon;

  /// A count or short word at the symbol's corner. None when null.
  final String? badge;
  final bool showLabel;

  /// What tells this tab apart from the others (a label, a route), so it
  /// keeps its own symbol however the list is reordered. Defaults to the
  /// label.
  final String? id;

  /// This tab's colors, instead of the bar's or the [NeoTheme]'s.
  final Color? selectedColor;
  final Color? unselectedColor;
  final Color? badgeColor;

  static const IconData defaultIcon = CupertinoIcons.circle;

  String labelAt(int index) => label ?? 'Tab ${index + 1}';

  liquid.GlassTabItem build(int index, {bool circle = false}) {
    final String name = labelAt(index);
    // Keyed by the symbol, so a changed symbol crossfades in place. The
    // circle's glass stretches under a finger and its symbol with it, so
    // there a symbol is drawn to stay sharp stretched: the magnifying glass
    // as lines, any other from a finer copy of its glyph.
    Widget symbol(IconData shown) => circle
        ? NeoCrispIcon(shown, key: ValueKey(shown))
        : Icon(shown, key: ValueKey(shown));
    return liquid.GlassTabItem(
      id: id ?? name,
      label: name,
      showLabel: showLabel,
      icon: icon != null
          ? symbol(icon!)
          : circle
          ? const liquid.BarGlyph.search(key: ValueKey('magnifier'))
          : symbol(defaultIcon),
      selectedIcon: selectedIcon == null ? null : symbol(selectedIcon!),
      badge: badge,
      badgeColor: badgeColor,
      selectedColor: selectedColor,
      unselectedColor: unselectedColor,
    );
  }
}

/// The values a tab bar takes from [NeoTheme] unless given its own.
class _BarDefaults {
  _BarDefaults(BuildContext context, TextStyle? labelStyle)
    : theme = NeoTheme.of(context),
      brightness = Theme.of(context).brightness,
      label = NeoTheme.of(context).fonts
          .apply(const TextStyle(fontSize: 12, height: 1))
          .merge(labelStyle);
  final NeoThemeData theme;
  final Brightness brightness;
  final TextStyle label;
}

/// NeoUI's tab bar: the floating Liquid Glass bar of the gallery, with its
/// look and motion built in. Give it tabs; colors, fonts and glass follow
/// the nearest [NeoTheme] unless set here.
///
/// ```dart
/// NeoTabBar(
///   items: const [
///     NeoTabItem(label: 'Home', icon: CupertinoIcons.house),
///     NeoTabItem(label: 'Search', icon: CupertinoIcons.search),
///   ],
///   selectedIndex: index,
///   onSelected: (i) => setState(() => index = i),
/// )
/// ```
class NeoTabBar extends StatelessWidget {
  const NeoTabBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    this.onReselected,
    this.search,
    this.accessory,
    this.minimized = false,
    this.onExpand,
    this.selectedColor,
    this.unselectedColor,
    this.badgeColor,
    this.glassColor,
    this.labelStyle,
    this.brightness,
    this.reduceTransparency,
    this.searchController,
    this.searchFocusNode,
    this.searchPlaceholder = 'Search',
    this.onSearchChanged,
    this.onSearchSubmitted,
    this.routeObserver,
  });

  final List<NeoTabItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final ValueChanged<int>? onReselected;

  /// Slides the bar away while this observer's navigator shows a page
  /// pushed over its first one (or a dialog or sheet), and back when they
  /// are popped. For a bar placed above that navigator.
  final NeoTabBarRouteObserver? routeObserver;

  /// A separate glass circle at the trailing end, such as search or an
  /// action. It is selected with index [items].length.
  final NeoTabItem? search;
  final Widget? accessory;
  final bool minimized;
  final VoidCallback? onExpand;

  /// Override the [NeoTheme]'s colors for this bar.
  final Color? selectedColor;
  final Color? unselectedColor;
  final Color? badgeColor;
  final Color? glassColor;

  /// Merged over NeoUI's label style (12pt, NeoFonts).
  final TextStyle? labelStyle;

  /// Defaults to the app theme's brightness.
  final Brightness? brightness;

  /// Defaults to the [NeoTheme]: frosted when its glass is turned off.
  final bool? reduceTransparency;
  final TextEditingController? searchController;
  final FocusNode? searchFocusNode;
  final String searchPlaceholder;
  final ValueChanged<String>? onSearchChanged;
  final ValueChanged<String>? onSearchSubmitted;

  @override
  Widget build(BuildContext context) {
    final d = _BarDefaults(context, labelStyle);
    final colors = d.theme.colors;
    final Widget bar = liquid.GlassTabBar(
      items: [for (final (i, item) in items.indexed) item.build(i)],
      selectedIndex: selectedIndex,
      onSelected: onSelected,
      onReselected: onReselected,
      search: search?.build(items.length, circle: true),
      accessory: accessory,
      minimized: minimized,
      onExpand: onExpand,
      selectedColor: selectedColor ?? colors.accent,
      unselectedColor: unselectedColor ?? colors.secondary,
      badgeColor: badgeColor ?? colors.badge,
      glassColor: glassColor ?? colors.glass,
      labelStyle: d.label,
      brightness: brightness ?? d.brightness,
      adaptive: false,
      reduceTransparency: reduceTransparency ?? !d.theme.glassEnabled,
      searchController: searchController,
      searchFocusNode: searchFocusNode,
      searchPlaceholder: searchPlaceholder,
      onSearchChanged: onSearchChanged,
      onSearchSubmitted: onSearchSubmitted,
    );
    return routeObserver == null
        ? bar
        : NeoTabBarRouteObserver.hideWith(routeObserver!, bar);
  }
}

/// A tab of a [NeoTabScaffold], with its own page and navigation stack.
typedef NeoTab = liquid.GlassTab;
typedef NeoTabController = liquid.GlassTabController;

/// Tabs with their pages and independent navigation stacks, over a
/// [NeoTabBar]-styled bar that can shrink while a page scrolls.
class NeoTabScaffold extends StatelessWidget {
  const NeoTabScaffold({
    super.key,
    required this.tabs,
    this.controller,
    this.initialIndex = 0,
    this.onTabChanged,
    this.restartOnSelection = false,
    this.minimizeOnScroll = false,
    this.barBuilder,
    this.barMargin,
    this.accessory,
    this.backgroundColor,
    this.selectedColor,
    this.unselectedColor,
    this.badgeColor,
    this.glassColor,
    this.labelStyle,
    this.brightness,
    this.reduceTransparency,
  });

  final List<NeoTab> tabs;
  final NeoTabController? controller;
  final int initialIndex;
  final ValueChanged<int>? onTabChanged;
  final bool restartOnSelection;
  final bool minimizeOnScroll;
  final Widget Function(Widget bar)? barBuilder;
  final EdgeInsetsGeometry? barMargin;
  final Widget? accessory;

  /// Behind the pages; the app theme's scaffold background when null.
  final Color? backgroundColor;
  final Color? selectedColor;
  final Color? unselectedColor;
  final Color? badgeColor;
  final Color? glassColor;
  final TextStyle? labelStyle;
  final Brightness? brightness;
  final bool? reduceTransparency;

  @override
  Widget build(BuildContext context) {
    final d = _BarDefaults(context, labelStyle);
    final colors = d.theme.colors;
    return liquid.GlassTabScaffold(
      tabs: tabs,
      controller: controller,
      initialIndex: initialIndex,
      onTabChanged: onTabChanged,
      restartOnSelection: restartOnSelection,
      minimizeOnScroll: minimizeOnScroll,
      barBuilder: barBuilder,
      barMargin: barMargin,
      accessory: accessory,
      backgroundColor:
          backgroundColor ?? Theme.of(context).scaffoldBackgroundColor,
      selectedColor: selectedColor ?? colors.accent,
      unselectedColor: unselectedColor ?? colors.secondary,
      badgeColor: badgeColor ?? colors.badge,
      glassColor: glassColor ?? colors.glass,
      labelStyle: d.label,
      brightness: brightness ?? d.brightness,
      adaptive: false,
      reduceTransparency: reduceTransparency ?? !d.theme.glassEnabled,
    );
  }
}
