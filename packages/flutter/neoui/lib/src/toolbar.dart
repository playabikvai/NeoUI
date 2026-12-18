import 'package:liquidum/liquidum.dart' as liquid;
import 'package:material_ui/material_ui.dart';

import 'accessibility.dart' show neoFontScope;

import 'menus.dart';

/// An item in a [NeoToolbar]'s bars, as UIKit's `UIBarButtonItem`: an
/// [icon] or a [label] on the bar's glass.
///
/// Icons side by side share one capsule of glass; a label or a [prominent]
/// item gets one of its own; [NeoBarItem.space] splits groups (in the
/// bottom toolbar it is a flexible space). The bars draw their items
/// vibrantly from the glass, so [icon] is an [IconData] glyph.
@immutable
class NeoBarItem {
  const NeoBarItem({
    this.icon,
    this.label,
    this.onPressed,
    this.menu,
    this.prominent = false,
    this.tint,
    this.semanticLabel,
  }) : assert(icon != null || label != null, 'An icon or a label.'),
       space = false;

  /// Splits groups of items; in the bottom toolbar, a flexible space.
  const NeoBarItem.space()
    : icon = null,
      label = null,
      onPressed = null,
      menu = null,
      prominent = false,
      tint = null,
      semanticLabel = null,
      space = true;

  final IconData? icon;

  /// Shown when there is no [icon]; otherwise the icon's spoken name.
  final String? label;

  /// Called when tapped; null (with no [menu]) disables the item.
  final VoidCallback? onPressed;

  /// A menu the item opens when touched (instead of [onPressed]), grown out
  /// of its glass.
  final List<NeoMenuItem>? menu;

  /// Glass of its own filled with [tint] (the system blue by default),
  /// under a white icon or label.
  final bool prominent;
  final Color? tint;

  /// The spoken name of an icon without a [label].
  final String? semanticLabel;

  /// Whether this is a [NeoBarItem.space].
  final bool space;
}

List<liquid.GlassBarItem> _bar(List<NeoBarItem> items) => [
  for (final i in items)
    i.space
        ? const liquid.GlassBarItem.space()
        : liquid.GlassBarItem(
            icon: i.icon,
            label: i.label,
            onPressed: i.onPressed,
            menu: i.menu == null ? null : neoMenuItems(i.menu!),
            prominent: i.prominent,
            tint: i.tint,
            semanticLabel: i.semanticLabel,
          ),
];

/// A page with iOS 26's glass bars, built as Liquidum's `GlassPage`: a
/// navigation bar at the top (a [title], a back button when [onBack] is
/// set, [leading] and [actions] items) and a toolbar of [items] at the
/// bottom, over [child], which scrolls under both with the scroll-edge
/// effect softening it.
///
/// ```dart
/// NeoToolbar(
///   title: 'Notes',
///   onBack: () => Navigator.pop(context),
///   actions: [NeoBarItem(icon: Icons.more_horiz, semanticLabel: 'More',
///       menu: [NeoMenuItem(label: 'Share', onPressed: share)])],
///   items: [
///     NeoBarItem(icon: Icons.delete_outline, semanticLabel: 'Delete', onPressed: delete),
///     NeoBarItem.space(),
///     NeoBarItem(label: 'Done', prominent: true, onPressed: done),
///   ],
///   child: ListView(children: rows),
/// )
/// ```
///
/// [child] gets the bars' heights as its [MediaQueryData.padding], so a
/// [ListView] starts below the navigation bar and ends above the toolbar.
/// A [largeTitle] scrolls away with the content into the bar. Items that
/// change between builds morph on the glass; the bars are never rebuilt
/// from scratch.
class NeoToolbar extends StatelessWidget {
  const NeoToolbar({
    super.key,
    this.title,
    this.largeTitle = false,
    this.onBack,
    this.leading = const [],
    this.actions = const [],
    this.items = const [],
    this.backgroundColor,
    required this.child,
  });

  final String? title;
  final bool largeTitle;

  /// Shows the back button and calls this when it is tapped.
  final VoidCallback? onBack;
  final List<NeoBarItem> leading;
  final List<NeoBarItem> actions;

  /// The bottom toolbar's items.
  final List<NeoBarItem> items;

  /// Painted behind [child]: the theme's background by default.
  final Color? backgroundColor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // The bars draw their title and items in the inherited family (the
    // theme's fonts); the page's content keeps its own text style.
    final TextStyle outer = DefaultTextStyle.of(context).style;
    return neoFontScope(
      context,
      liquid.GlassPage(
        title: title,
        largeTitle: largeTitle,
        onBack: onBack,
        leading: _bar(leading),
        actions: _bar(actions),
        toolbar: _bar(items),
        backgroundColor: backgroundColor,
        child: DefaultTextStyle(style: outer, child: child),
      ),
    );
  }
}
