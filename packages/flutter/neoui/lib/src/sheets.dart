import 'engine/liquidum.dart' as liquid;

import 'package:material_ui/material_ui.dart';

import 'accessibility.dart' show neoContentScope;
import 'style.dart';

/// A height a NeoUI sheet rests at, as UIKit's sheet detents.
@immutable
class NeoSheetDetent {
  /// [height] points above the bottom safe area (no taller than [large]).
  const NeoSheetDetent.height(double this.height) : _large = null;

  const NeoSheetDetent._(bool this._large) : height = null;

  /// About half the screen: 0.56 of [large], as UIKit's medium detent.
  static const NeoSheetDetent medium = NeoSheetDetent._(false);

  /// The whole screen below the status bar.
  static const NeoSheetDetent large = NeoSheetDetent._(true);

  /// The height of a [NeoSheetDetent.height] detent.
  final double? height;
  final bool? _large;

  liquid.GlassSheetDetent get _glass => switch (_large) {
    true => liquid.GlassSheetDetent.large,
    false => liquid.GlassSheetDetent.medium,
    null => liquid.GlassSheetDetent.height(height!),
  };

  @override
  bool operator ==(Object other) =>
      other is NeoSheetDetent &&
      other.height == height &&
      other._large == _large;

  @override
  int get hashCode => Object.hash(height, _large);
}

const List<NeoSheetDetent> _detents = [
  NeoSheetDetent.medium,
  NeoSheetDetent.large,
];

/// Shows NeoUI's bottom sheet, built as Liquidum's (UIKit's sheet on iOS
/// 26): it rises over a dimmed screen to the smallest of [detents]. Below
/// the large detent it is a panel of glass held 8pt off the screen's sides
/// and bottom; dragged toward the large detent it grows to the screen's
/// width and turns opaque. Drag it between its detents, or down (or tap the
/// dimmed screen) to dismiss it; `Navigator.pop(context, value)` closes it
/// with a value. [builder] runs once: the sheet's motion doesn't rebuild it.
///
/// [showGrabber] adds UIKit's grabber at the top. [brightness] picks light
/// or dark glass; the app's theme brightness by default.
///
/// ```dart
/// await showNeoBottomSheet(
///   context: context,
///   builder: (context) => const Center(child: Text('Hello')),
/// );
/// ```
Future<T?> showNeoBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  List<NeoSheetDetent> detents = _detents,
  bool showGrabber = false,
  Brightness? brightness,
}) {
  assert(detents.isNotEmpty, 'A sheet needs a detent.');
  final Brightness shade = brightness ?? Theme.of(context).brightness;
  return liquid.showGlassSheet<T>(
    context: context,
    brightness: shade,
    detents: [for (final d in detents) d._glass],
    builder: (c) {
      final Widget content = neoContentScope(
        c,
        Builder(builder: builder),
        brightness: shade,
      );
      if (!showGrabber) return content;
      return Stack(
        children: [
          Positioned.fill(child: content),
          const Positioned(
            top: 5,
            left: 0,
            right: 0,
            child: Center(child: NeoSheetGrabber()),
          ),
        ],
      );
    },
  );
}

/// UIKit's sheet grabber: a 36 by 5pt capsule.
class NeoSheetGrabber extends StatelessWidget {
  const NeoSheetGrabber({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    return Semantics(
      label: 'Sheet grabber',
      child: Container(
        width: 36,
        height: 5,
        decoration: BoxDecoration(
          color: dark ? const Color(0x66EBEBF5) : const Color(0x4D3C3C43),
          borderRadius: BorderRadius.circular(2.5),
        ),
      ),
    );
  }
}

/// [showNeoBottomSheet] by its component name: `NeoBottomSheet.show(...)`.
abstract final class NeoBottomSheet {
  static Future<T?> show<T>({
    required BuildContext context,
    required WidgetBuilder builder,
    List<NeoSheetDetent> detents = _detents,
    bool showGrabber = false,
    Brightness? brightness,
  }) => showNeoBottomSheet<T>(
    context: context,
    builder: builder,
    detents: detents,
    showGrabber: showGrabber,
    brightness: brightness,
  );
}

/// A row of a [NeoNativeSheet]'s list.
@immutable
class NeoSheetRow {
  const NeoSheetRow({
    required this.title,
    this.subtitle,
    this.icon,
    this.onTap,
    this.checked = false,
    this.destructive = false,
    this.dismissOnTap = true,
  });

  final String title;
  final String? subtitle;

  /// Any widget before the title, such as `NeoIcon(NeoIcons.gear)`; it gets
  /// the accent (red when [destructive]) as its [IconTheme].
  final Widget? icon;

  /// Called when the row is tapped; null shows it as plain text.
  final VoidCallback? onTap;

  /// Shows a checkmark at the row's end.
  final bool checked;

  /// Drawn in red.
  final bool destructive;

  /// Whether a tap also closes the sheet, completing it with this row.
  final bool dismissOnTap;
}

/// A text button in a [NeoNativeSheet]'s title bar.
@immutable
class NeoSheetButton {
  const NeoSheetButton({
    required this.label,
    this.onPressed,
    this.bold = false,
    this.dismiss = true,
  });

  final String label;
  final VoidCallback? onPressed;

  /// Semibold, as UIKit's Done.
  final bool bold;

  /// Whether pressing it also closes the sheet.
  final bool dismiss;
}

/// A ready-made sheet in UIKit's layout: a [title] bar with [leading] and
/// [trailing] text buttons and an inset list of [rows], on Liquidum's glass
/// sheet (see [showNeoBottomSheet] for its motion). Completes with the row
/// that closed it, or null.
///
/// ```dart
/// final row = await NeoNativeSheet.show(
///   context: context,
///   title: 'Options',
///   trailing: const [NeoSheetButton(label: 'Done', bold: true)],
///   rows: [
///     NeoSheetRow(title: 'Wi-Fi', icon: const NeoIcon(NeoIcons.wifi), onTap: wifi),
///   ],
/// );
/// ```
abstract final class NeoNativeSheet {
  static Future<NeoSheetRow?> show({
    required BuildContext context,
    String? title,
    List<NeoSheetRow> rows = const [],
    List<NeoSheetButton> leading = const [],
    List<NeoSheetButton> trailing = const [],
    String? footer,
    List<NeoSheetDetent> detents = _detents,
    bool showGrabber = true,
    Brightness? brightness,
  }) {
    final accent =
        NeoTheme.of(context).colors.accent ?? const Color(0xFF0088FF);
    return showNeoBottomSheet<NeoSheetRow>(
      context: context,
      detents: detents,
      showGrabber: showGrabber,
      brightness: brightness,
      builder: (c) => _NativeSheetBody(
        title: title,
        rows: rows,
        leading: leading,
        trailing: trailing,
        footer: footer,
        accent: accent,
      ),
    );
  }
}

class _NativeSheetBody extends StatelessWidget {
  const _NativeSheetBody({
    required this.title,
    required this.rows,
    required this.leading,
    required this.trailing,
    required this.footer,
    required this.accent,
  });

  final String? title;
  final List<NeoSheetRow> rows;
  final List<NeoSheetButton> leading, trailing;
  final String? footer;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final dark = MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    final label = dark ? Colors.white : Colors.black;
    final secondary = dark ? const Color(0x99EBEBF5) : const Color(0x993C3C43);
    final group = dark ? const Color(0x1FFFFFFF) : const Color(0x8CFFFFFF);
    final red = dark ? const Color(0xFFFF4245) : const Color(0xFFFF383C);
    Widget button(NeoSheetButton b) => Semantics(
      button: true,
      label: b.label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          b.onPressed?.call();
          if (b.dismiss) Navigator.of(context).maybePop();
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
          child: Text(
            b.label,
            style: TextStyle(
              fontSize: 17,
              color: accent,
              fontWeight: b.bold ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 64,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: NavigationToolbar(
              leading: Row(
                mainAxisSize: MainAxisSize.min,
                children: [for (final b in leading) button(b)],
              ),
              middle: title == null
                  ? null
                  : Semantics(
                      header: true,
                      child: Text(
                        title!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: label,
                        ),
                      ),
                    ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [for (final b in trailing) button(b)],
              ),
            ),
          ),
        ),
        Expanded(
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              16,
              8,
              16,
              16 + MediaQuery.paddingOf(context).bottom,
            ),
            children: [
              if (rows.isNotEmpty)
                ClipRRect(
                  borderRadius: BorderRadius.circular(26),
                  child: ColoredBox(
                    color: group,
                    child: Column(
                      children: [
                        for (var i = 0; i < rows.length; i++)
                          _NativeRow(
                            row: rows[i],
                            last: i == rows.length - 1,
                            label: rows[i].destructive ? red : label,
                            secondary: secondary,
                            tint: rows[i].destructive ? red : accent,
                            dark: dark,
                          ),
                      ],
                    ),
                  ),
                ),
              if (footer != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: Text(
                    footer!,
                    style: TextStyle(fontSize: 13, color: secondary),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _NativeRow extends StatefulWidget {
  const _NativeRow({
    required this.row,
    required this.last,
    required this.label,
    required this.secondary,
    required this.tint,
    required this.dark,
  });
  final NeoSheetRow row;
  final bool last;
  final Color label, secondary, tint;
  final bool dark;

  @override
  State<_NativeRow> createState() => _NativeRowState();
}

class _NativeRowState extends State<_NativeRow> {
  bool _down = false;

  void _press(bool down) {
    if (_down != down) setState(() => _down = down);
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.row;
    final enabled = r.onTap != null;
    final motion = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : Duration(milliseconds: _down ? 60 : 260);
    return Semantics(
      button: enabled,
      selected: r.checked,
      label: r.subtitle == null ? r.title : '${r.title}, ${r.subtitle}',
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: enabled ? (_) => _press(true) : null,
        onTapCancel: () => _press(false),
        onTapUp: enabled ? (_) => _press(false) : null,
        onTap: enabled
            ? () {
                r.onTap!();
                if (r.dismissOnTap) Navigator.of(context).maybePop(r);
              }
            : null,
        child: AnimatedContainer(
          duration: motion,
          color: _down
              ? (widget.dark
                    ? const Color(0x24FFFFFF)
                    : const Color(0x14000000))
              : const Color(0x00000000),
          constraints: const BoxConstraints(minHeight: 52),
          padding: const EdgeInsets.only(left: 16),
          child: Row(
            children: [
              if (r.icon != null) ...[
                IconTheme(
                  data: IconThemeData(color: widget.tint, size: 20),
                  child: SizedBox.square(
                    dimension: 28,
                    child: Center(child: r.icon),
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    border: widget.last
                        ? null
                        : Border(
                            bottom: BorderSide(
                              width: .5,
                              color: widget.secondary.withValues(alpha: .3),
                            ),
                          ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(0, 11, 16, 11),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                r.title,
                                style: TextStyle(
                                  fontSize: 17,
                                  color: widget.label,
                                ),
                              ),
                              if (r.subtitle != null)
                                Text(
                                  r.subtitle!,
                                  style: TextStyle(
                                    fontSize: 15,
                                    color: widget.secondary,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        AnimatedOpacity(
                          opacity: r.checked ? 1 : 0,
                          duration: motion,
                          child: Icon(
                            Icons.check,
                            size: 20,
                            color: widget.tint,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
