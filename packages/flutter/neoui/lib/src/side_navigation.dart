import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'accessibility.dart';
import 'neo_surface.dart';
import 'style.dart';
import 'tabs.dart';

/// The rows of a [NeoSidebar] or the stops of a [NeoTabRail], with a
/// selection highlight that slides from one to the next.
class _SelectionColumn extends StatefulWidget {
  const _SelectionColumn({
    required this.count,
    required this.selectedIndex,
    required this.extent,
    required this.radius,
    required this.highlight,
    required this.inset,
    required this.builder,
  });

  final int count;
  final int selectedIndex;

  /// Each row's height.
  final double extent;
  final double radius;
  final Color highlight;
  final EdgeInsets inset;
  final Widget Function(int index) builder;

  @override
  State<_SelectionColumn> createState() => _SelectionColumnState();
}

class _SelectionColumnState extends State<_SelectionColumn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _at = AnimationController.unbounded(
    vsync: this,
    value: widget.selectedIndex.toDouble(),
  );

  @override
  void didUpdateWidget(_SelectionColumn old) {
    super.didUpdateWidget(old);
    if (widget.selectedIndex != old.selectedIndex) {
      _at.animateTo(
        widget.selectedIndex.toDouble(),
        duration: NeoAccessibility.of(context)
            .motion(const Duration(milliseconds: 380)),
        curve: Curves.easeOutBack,
      );
    }
  }

  @override
  void dispose() {
    _at.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Widget rows = Column(
      mainAxisSize: MainAxisSize.min,
      // Every row as wide as the bar, so the highlight spans it.
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (int i = 0; i < widget.count; i++)
          SizedBox(height: widget.extent, child: widget.builder(i)),
      ],
    );
    return Stack(
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: _HighlightPainter(
              at: _at,
              count: widget.count,
              extent: widget.extent,
              radius: widget.radius,
              color: widget.highlight,
              inset: widget.inset,
            ),
          ),
        ),
        rows,
      ],
    );
  }
}

class _HighlightPainter extends CustomPainter {
  _HighlightPainter({
    required this.at,
    required this.count,
    required this.extent,
    required this.radius,
    required this.color,
    required this.inset,
  }) : super(repaint: at);

  final Animation<double> at;
  final int count;
  final double extent;
  final double radius;
  final Color color;
  final EdgeInsets inset;

  @override
  void paint(Canvas canvas, Size size) {
    if (count == 0 || at.value < -0.5 || at.value > count - .5) return;
    final double top = at.value * extent;
    canvas.drawRRect(
      RRect.fromLTRBR(
        inset.left,
        top + inset.top,
        size.width - inset.right,
        top + extent - inset.bottom,
        Radius.circular(radius),
      ),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_HighlightPainter old) =>
      old.count != count ||
      old.extent != extent ||
      old.radius != radius ||
      old.color != color ||
      old.inset != inset;
}

/// A tappable, focusable row that reports itself as a selected or
/// unselected tab.
class _Stop extends StatelessWidget {
  const _Stop({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.child,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: label,
    excludeSemantics: true,
    child: FocusableActionDetector(
      actions: {
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) {
            onTap();
            return null;
          },
        ),
      },
      mouseCursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: child,
      ),
    ),
  );
}

/// A one-line label whose color eases to each new value.
class _TintedText extends StatelessWidget {
  const _TintedText(this.text, {required this.color, required this.style});
  final String text;
  final Color color;
  final TextStyle style;
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<Color?>(
    tween: ColorTween(end: color),
    duration: NeoAccessibility.of(context)
        .motion(const Duration(milliseconds: 220)),
    builder: (context, c, _) => Text(
      text,
      maxLines: 1,
      textAlign: TextAlign.center,
      overflow: TextOverflow.ellipsis,
      style: style.copyWith(color: c),
    ),
  );
}

/// An icon whose color eases to each new value.
class _TintedIcon extends StatelessWidget {
  const _TintedIcon({required this.icon, required this.color, this.size = 22});
  final IconData icon;
  final Color color;
  final double size;
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<Color?>(
    tween: ColorTween(end: color),
    duration: NeoAccessibility.of(context)
        .motion(const Duration(milliseconds: 220)),
    builder: (context, c, _) => AnimatedSwitcher(
      duration: NeoAccessibility.of(context)
          .motion(const Duration(milliseconds: 180)),
      child: Icon(icon, key: ValueKey(icon), color: c, size: size),
    ),
  );
}

Color _highlight(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
    ? const Color(0x24FFFFFF)
    : const Color(0x14000000);

/// A vertical rail of tabs on glass for wide screens, as iPadOS's and
/// visionOS's tab rails: [items]' symbols (and, with [showLabels], their
/// labels) stacked in a capsule of glass, the selected one on a highlight
/// that slides to the next selection.
///
/// ```dart
/// NeoTabRail(
///   items: const [
///     NeoTabItem(label: 'Home', icon: CupertinoIcons.house),
///     NeoTabItem(label: 'Search', icon: CupertinoIcons.search),
///   ],
///   selectedIndex: index,
///   onSelected: (i) => setState(() => index = i),
/// )
/// ```
class NeoTabRail extends StatelessWidget {
  const NeoTabRail({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    this.showLabels = false,
    this.leading,
    this.trailing,
    this.selectedColor,
    this.unselectedColor,
  });

  final List<NeoTabItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  /// Labels under the symbols; otherwise screen readers still read them.
  final bool showLabels;

  /// Above and below the tabs, on the same glass (such as a profile
  /// picture or an add button).
  final Widget? leading;
  final Widget? trailing;

  /// Instead of the [NeoTheme]'s accent and secondary colors.
  final Color? selectedColor;
  final Color? unselectedColor;

  @override
  Widget build(BuildContext context) {
    final NeoThemeData theme = NeoTheme.of(context);
    final Color on = selectedColor ?? neoAccent(context);
    final Color off =
        unselectedColor ??
        theme.colors.secondary ??
        neoLabel(context).withValues(alpha: .62);
    // iPadOS's rail: a capsule of glass, each stop a rounded highlight
    // concentric with it, 6pt in, that fits the symbol and its label.
    final double width = showLabels ? 76 : 60;
    final double extent = showLabels ? 60 : 52;
    const double inset = 6;
    return NeoGlassSurface(
      radius: width / 2,
      child: SizedBox(
        width: width,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: inset),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (leading != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4, bottom: 6),
                  child: leading,
                ),
              _SelectionColumn(
                count: items.length,
                selectedIndex: selectedIndex,
                extent: extent,
                radius: showLabels ? 20 : (width - 2 * inset) / 2,
                highlight: _highlight(context),
                inset: const EdgeInsets.symmetric(
                  horizontal: inset,
                  vertical: 2,
                ),
                builder: (i) {
                  final NeoTabItem item = items[i];
                  final bool selected = i == selectedIndex;
                  final Color color = selected
                      ? (item.selectedColor ?? on)
                      : (item.unselectedColor ?? off);
                  return _Stop(
                    label: item.labelAt(i),
                    selected: selected,
                    onTap: () => onSelected(i),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _Badged(
                          badge: item.badge,
                          color: item.badgeColor ?? theme.colors.badge,
                          child: _TintedIcon(
                            icon:
                                (selected ? item.selectedIcon : null) ??
                                item.icon ??
                                NeoTabItem.defaultIcon,
                            color: color,
                          ),
                        ),
                        if (showLabels) ...[
                          const SizedBox(height: 4),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: inset + 4,
                            ),
                            child: _TintedText(
                              item.labelAt(i),
                              color: color,
                              // The theme's font, as the sidebar's rows (UIKit's
                              // tab labels: 11pt medium).
                              style: theme.fonts.apply(
                                const TextStyle(
                                  fontSize: 11,
                                  height: 1.2,
                                  letterSpacing: .06,
                                  fontWeight: FontWeight.w500,
                                  decoration: TextDecoration.none,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),
              if (trailing != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6, bottom: 4),
                  child: trailing,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Badged extends StatelessWidget {
  const _Badged({
    required this.badge,
    required this.color,
    required this.child,
  });
  final String? badge;
  final Color? color;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    if (badge == null) return child;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        child,
        PositionedDirectional(
          end: -9,
          top: -5,
          child: Container(
            constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
            padding: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              color: color ?? const Color(0xFFFF3B30),
              borderRadius: BorderRadius.circular(8),
            ),
            alignment: Alignment.center,
            child: Text(
              badge!,
              style: const TextStyle(
                fontSize: 11,
                height: 1,
                fontWeight: FontWeight.w600,
                color: Color(0xFFFFFFFF),
                decoration: TextDecoration.none,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// A sidebar of glass for wide screens, as iPadOS 26's: an optional
/// [title], then a row per item (its symbol in the accent color, its label
/// and its badge as a trailing count), the selected row on a highlight
/// that slides to the next selection. Place it at the leading edge, inset
/// from the screen's edges, beside the content.
///
/// ```dart
/// Row(children: [
///   Padding(
///     padding: const EdgeInsets.all(8),
///     child: NeoSidebar(
///       title: 'Mail',
///       items: const [
///         NeoTabItem(label: 'Inbox', icon: CupertinoIcons.tray, badge: '3'),
///         NeoTabItem(label: 'Sent', icon: CupertinoIcons.paperplane),
///       ],
///       selectedIndex: index,
///       onSelected: (i) => setState(() => index = i),
///     ),
///   ),
///   Expanded(child: pages[index]),
/// ])
/// ```
class NeoSidebar extends StatelessWidget {
  const NeoSidebar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    this.title,
    this.header,
    this.footer,
    this.width = 280,
    this.selectedColor,
  });

  final List<NeoTabItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  /// A large title above the rows.
  final String? title;

  /// Above the rows (under the title) and below them, on the same glass.
  final Widget? header;
  final Widget? footer;
  final double width;

  /// The symbols' color: the [NeoTheme]'s accent by default.
  final Color? selectedColor;

  @override
  Widget build(BuildContext context) {
    final NeoThemeData theme = NeoTheme.of(context);
    final Color label = neoLabel(context);
    final Color accent = selectedColor ?? neoAccent(context);
    return NeoGlassSurface(
      radius: 26,
      child: SizedBox(
        width: width,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 14, 10, 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (title != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 4, 10, 10),
                  child: Text(
                    title!,
                    style: theme.fonts.apply(
                      TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        letterSpacing: .36,
                        color: label,
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ),
                ),
              ?header,
              _SelectionColumn(
                count: items.length,
                selectedIndex: selectedIndex,
                extent: 46,
                radius: 23,
                highlight: _highlight(context),
                inset: const EdgeInsets.symmetric(vertical: 1),
                builder: (i) {
                  final NeoTabItem item = items[i];
                  final bool selected = i == selectedIndex;
                  return _Stop(
                    label: item.labelAt(i),
                    selected: selected,
                    onTap: () => onSelected(i),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 28,
                            child: _TintedIcon(
                              icon:
                                  (selected ? item.selectedIcon : null) ??
                                  item.icon ??
                                  NeoTabItem.defaultIcon,
                              color: item.selectedColor ?? accent,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              item.labelAt(i),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.fonts.apply(
                                TextStyle(
                                  fontSize: 17,
                                  letterSpacing: -.43,
                                  fontWeight: FontWeight.w400,
                                  color: label,
                                  decoration: TextDecoration.none,
                                ),
                              ),
                            ),
                          ),
                          if (item.badge != null)
                            Text(
                              item.badge!,
                              style: theme.fonts.apply(
                                TextStyle(
                                  fontSize: 15,
                                  color: label.withValues(alpha: .5),
                                  decoration: TextDecoration.none,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              ?footer,
            ],
          ),
        ),
      ),
    );
  }
}
