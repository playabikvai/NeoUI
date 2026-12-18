import 'package:liquidum/liquidum.dart' as liquid;
import 'package:material_ui/material_ui.dart';

import 'accessibility.dart' show neoFontScope;

import '../neoui.dart' show NeoButtonSize;
import 'style.dart';

/// A row of a NeoUI menu ([NeoContextMenu], [NeoPopupMenuButton],
/// [NeoToolbar] items): plain values, so the same description carries over
/// to any platform.
///
/// ```dart
/// const NeoMenuItem(label: 'Copy', icon: NeoIcon(NeoIcons.copy))
/// NeoMenuItem.divider()
/// NeoMenuItem.submenu(label: 'Sort by', items: [...])
/// ```
@immutable
class NeoMenuItem {
  /// A row labeled [label] that calls [onPressed] when chosen.
  const NeoMenuItem({
    required String this.label,
    this.icon,
    this.onPressed,
    this.destructive = false,
    this.checked = false,
  }) : items = null,
       divider = false;

  /// A line between groups of rows.
  const NeoMenuItem.divider()
    : label = null,
      icon = null,
      onPressed = null,
      destructive = false,
      checked = false,
      items = null,
      divider = true;

  /// A row that opens [items] in a menu of their own, with a chevron.
  const NeoMenuItem.submenu({
    required String this.label,
    this.icon,
    required List<NeoMenuItem> this.items,
  }) : onPressed = null,
       destructive = false,
       checked = false,
       divider = false;

  /// The row's text; null for a divider.
  final String? label;

  /// Any widget before the label, such as `NeoIcon(NeoIcons.copy)` or an
  /// [Icon]. It is drawn 21pt square and gets the row's color (red when
  /// [destructive], faint when disabled) as its [IconTheme], so leave its
  /// own color unset to follow the row.
  final Widget? icon;

  /// Called when the row is chosen, as the menu closes; null disables it.
  final VoidCallback? onPressed;

  /// Drawn in red: something that deletes or can't be undone.
  final bool destructive;

  /// Shows a checkmark before the row.
  final bool checked;

  /// A submenu's rows.
  final List<NeoMenuItem>? items;

  /// Whether this is a [NeoMenuItem.divider].
  final bool divider;
}

/// [items] as Liquidum's menu rows.
List<liquid.GlassMenuItem> neoMenuItems(List<NeoMenuItem> items) => [
  for (final i in items) _glassItem(i),
];

liquid.GlassMenuItem _glassItem(NeoMenuItem i) {
  if (i.divider) return const liquid.GlassMenuItem.divider();
  final sub = i.items;
  if (sub != null) {
    return liquid.GlassMenuItem.submenu(
      label: i.label!,
      iconView: i.icon,
      items: neoMenuItems(sub),
    );
  }
  return liquid.GlassMenuItem(
    label: i.label!,
    iconView: i.icon,
    onPressed: i.onPressed,
    destructive: i.destructive,
    checked: i.checked,
  );
}

/// NeoUI's context menu, built as Liquidum's (UIKit's on iOS 26): while a
/// finger rests on [child] it slowly grows; after 0.8s it lifts over the
/// dimmed screen with a soft shadow and a glass menu of [items] grows out
/// of it, on the side with more room. The finger can slide onto a row and
/// lift to choose it; a tap outside closes the menu and [child] settles
/// back. A shorter touch is [child]'s own: its taps work as before.
///
/// ```dart
/// NeoContextMenu(
///   items: [
///     NeoMenuItem(label: 'Copy', icon: NeoIcon(NeoIcons.copy), onPressed: copy),
///     NeoMenuItem.divider(),
///     NeoMenuItem(label: 'Delete', destructive: true, onPressed: delete),
///   ],
///   child: photoCard,
/// )
/// ```
class NeoContextMenu extends StatelessWidget {
  const NeoContextMenu({super.key, required this.items, required this.child});

  /// The menu's rows. With none, [child] has no menu.
  final List<NeoMenuItem> items;

  /// What a long press lifts.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // The menu draws its rows in the inherited family: the theme's fonts.
    // What it lifts keeps the text style it had.
    final TextStyle outer = DefaultTextStyle.of(context).style;
    return neoFontScope(
      context,
      liquid.GlassContextMenu(
        items: neoMenuItems(items),
        child: DefaultTextStyle(style: outer, child: child),
      ),
    );
  }
}

/// The glass of a [NeoPopupMenuButton].
enum NeoPopupMenuStyle {
  /// Regular glass, as UIKit's `glass()` button.
  glass,

  /// Clear glass, as UIKit's `clearGlass()`.
  clearGlass,

  /// Glass filled with the accent under a white label, as UIKit's
  /// `prominentGlass()`.
  prominentGlass,
}

/// A glass button whose primary action is a menu, built as Liquidum's
/// (UIKit's buttons with `showsMenuAsPrimaryAction` on iOS 26): touching it
/// grows a glass menu of [items] out of the button with a liquid morph, and
/// it morphs back once a row is chosen or the screen is tapped elsewhere.
/// A finger can slide from the button onto a row and lift to choose it.
///
/// ```dart
/// NeoPopupMenuButton(
///   label: 'Sort',
///   items: [
///     NeoMenuItem(label: 'Name', checked: true, onPressed: byName),
///     NeoMenuItem(label: 'Date', onPressed: byDate),
///   ],
/// )
/// ```
///
/// Its label is drawn vibrantly from the glass, so its [icon] is an
/// [IconData] glyph (a [NeoMenuItem]'s icon can be any widget).
class NeoPopupMenuButton extends StatelessWidget {
  const NeoPopupMenuButton({
    super.key,
    required String this.label,
    this.icon,
    required this.items,
    this.style = NeoPopupMenuStyle.glass,
    this.size = NeoButtonSize.regular,
    this.tint,
    this.enabled = true,
  }) : semanticLabel = null;

  /// A round button showing only [icon]; [semanticLabel] names it for
  /// screen readers.
  const NeoPopupMenuButton.icon({
    super.key,
    required IconData this.icon,
    required String this.semanticLabel,
    required this.items,
    this.style = NeoPopupMenuStyle.glass,
    this.size = NeoButtonSize.regular,
    this.tint,
    this.enabled = true,
  }) : label = null;

  final String? label;
  final IconData? icon;

  /// What screen readers call an icon-only button.
  final String? semanticLabel;

  /// The menu's rows, read each time it opens.
  final List<NeoMenuItem> items;
  final NeoPopupMenuStyle style;

  /// [NeoButtonSize.extraLarge] is drawn as large.
  final NeoButtonSize size;

  /// The fill of a [NeoPopupMenuStyle.prominentGlass] button: [NeoColors]'
  /// accent, else the system blue.
  final Color? tint;

  /// A disabled button stays glass, with a faint label, and opens nothing.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = NeoTheme.of(context);
    return neoFontScope(context, _button(context, theme));
  }

  Widget _button(BuildContext context, NeoThemeData theme) {
    return liquid.GlassGroup(
      brightness: Theme.of(context).brightness,
      child: liquid.GlassButton(
        label: label,
        icon: icon,
        semanticLabel: semanticLabel,
        menu: enabled ? neoMenuItems(items) : null,
        prominent: style == NeoPopupMenuStyle.prominentGlass,
        style: style == NeoPopupMenuStyle.clearGlass
            ? liquid.GlassStyle.clear
            : liquid.GlassStyle.regular,
        tint: tint ?? theme.colors.accent,
        size: switch (size) {
          NeoButtonSize.mini => liquid.GlassButtonSize.mini,
          NeoButtonSize.small => liquid.GlassButtonSize.small,
          NeoButtonSize.regular => liquid.GlassButtonSize.medium,
          _ => liquid.GlassButtonSize.large,
        },
      ),
    );
  }
}

/// Shows NeoUI's popover, built as Liquidum's (UIKit's popover on iOS 26):
/// a glass panel beside the widget [context] belongs to, its arrow pointing
/// at it, holding what [builder] makes. It grows out of its arrow as it
/// fades in, with no dim; a tap outside dismisses it. Completes with the
/// value it is popped with (`Navigator.pop(context, value)`), or null.
///
/// [size] is the content's size; by default the content sizes itself.
/// Pass a context inside the button it points at (a [Builder] gives one).
Future<T?> showNeoPopover<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  Size? size,
}) {
  final fonts = NeoTheme.of(context).fonts;
  return liquid.showGlassPopover<T>(
    context: context,
    size: size,
    builder: (c) => DefaultTextStyle.merge(
      style: fonts.apply(const TextStyle()),
      child: Builder(builder: builder),
    ),
  );
}

/// [showNeoPopover] by its component name: `NeoPopover.show(...)`.
abstract final class NeoPopover {
  static Future<T?> show<T>({
    required BuildContext context,
    required WidgetBuilder builder,
    Size? size,
  }) => showNeoPopover<T>(context: context, builder: builder, size: size);
}
