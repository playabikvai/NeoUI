// Part of NeoUI's glass engine, adapted from Liquidum 1.1.0
// (https://github.com/mohamedalsamrai/liquidum).
// Copyright (c) 2026 Mohammed AL-Samarraie. MIT License; see
// LICENSES/Liquidum-MIT.txt at the repository root.

import 'package:flutter/widgets.dart';

import 'tab_bar.dart';

/// A tab in a [GlassTabBar]: its icon, label and badge, and colors of its
/// own where they should differ from the bar's ([GlassTabBar.selectedColor]
/// and the others).
@immutable
class GlassTabItem {
  /// A tab showing [icon] (and [selectedIcon] while selected) over its
  /// [label].
  const GlassTabItem({
    required this.icon,
    this.selectedIcon,
    required this.label,
    this.showLabel = true,
    this.badge,
    this.badgeColor,
    this.selectedColor,
    this.unselectedColor,
    this.tintIcon = true,
    this.id,
  });

  /// Drawn centered 24pt below the top of the bar, as UIKit centers a tab's
  /// symbol: an [Icon], an SVG, an image, any widget. The bar uses it as UIKit
  /// uses a template image, for its shape only, and colors it itself. For an
  /// icon that should keep its own colors, turn off [tintIcon].
  final Widget icon;

  /// The icon while the tab is selected (for example, a filled variant), as
  /// `UITabBarItem.selectedImage`. Defaults to [icon].
  final Widget? selectedIcon;

  /// Shown under the icon, and read by screen readers.
  final String label;
  final bool showLabel;

  /// A badge at the icon's top trailing corner, as `UITabBarItem.badgeValue`:
  /// a count or a short word. None when null.
  final String? badge;

  /// This tab's badge color, instead of [GlassTabBar.badgeColor].
  final Color? badgeColor;

  /// This tab's [GlassTabBar.selectedColor].
  final Color? selectedColor;

  /// This tab's [GlassTabBar.unselectedColor].
  final Color? unselectedColor;

  /// Whether the bar colors the icon. Turn it off for icons with colors of
  /// their own, such as a profile photo: they are drawn as they are, as
  /// UIKit draws images in their original rendering mode.
  final bool tintIcon;

  /// What tells this tab apart from the others, such as its label or a
  /// route (NeoUI). The bar keys the tab's icon and label by it, so a tab
  /// keeps its own icon state however the list is reordered, reversed or
  /// grown. Without it, a tab is told apart by its label.
  final Object? id;
}
