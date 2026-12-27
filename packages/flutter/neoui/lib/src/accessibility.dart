import 'package:material_ui/material_ui.dart';

import 'style.dart';

/// The accessibility settings NeoUI components follow, as
/// [NeoAccessibility.of] reads them: the system's (through [MediaQuery])
/// unless a [NeoAccessibility] above sets its own.
@immutable
class NeoAccessibilityData {
  const NeoAccessibilityData({
    this.reduceMotion = false,
    this.reduceTransparency = false,
    this.boldText = false,
    this.highContrast = false,
    this.textScaler = TextScaler.noScaling,
  });

  /// Motion is cut to what is needed: state changes crossfade or happen at
  /// once instead of sliding, springing or stretching.
  final bool reduceMotion;

  /// Glass is drawn as a plain frosted, nearly opaque surface.
  final bool reduceTransparency;

  /// Labels are drawn heavier.
  final bool boldText;

  /// Lines and secondary colors are drawn stronger.
  final bool highContrast;

  /// How much larger text is drawn ("larger text").
  final TextScaler textScaler;

  /// [duration], or nothing at all when [reduceMotion] is on.
  Duration motion(Duration duration) => reduceMotion ? Duration.zero : duration;
}

/// Accessibility settings for the NeoUI components below it: reduced
/// motion, reduced transparency, bold text, higher contrast and larger
/// text. Anything left null follows the system.
///
/// ```dart
/// NeoAccessibility(
///   reduceMotion: true,       // every Neo animation is cut short
///   reduceTransparency: true, // glass becomes a frosted surface
///   child: app,
/// )
/// ```
///
/// The settings are written into the [MediaQuery] below (so Flutter's own
/// widgets follow them too: `disableAnimations`, `boldText`,
/// `highContrast` and `textScaler`), and reduced transparency turns the
/// [NeoTheme]'s glass off, keeping its colors and fonts.
class NeoAccessibility extends StatelessWidget {
  const NeoAccessibility({
    super.key,
    this.reduceMotion,
    this.reduceTransparency,
    this.boldText,
    this.highContrast,
    this.textScale,
    required this.child,
  }) : assert(textScale == null || textScale > 0);

  final bool? reduceMotion;
  final bool? reduceTransparency;
  final bool? boldText;
  final bool? highContrast;

  /// A text scale factor (1.0 is the default size), instead of the
  /// system's.
  final double? textScale;
  final Widget child;

  /// The settings NeoUI components below [context] follow.
  static NeoAccessibilityData of(BuildContext context) {
    final MediaQueryData? media = MediaQuery.maybeOf(context);
    final _NeoAccessibilityScope? scope = context
        .dependOnInheritedWidgetOfExactType<_NeoAccessibilityScope>();
    return NeoAccessibilityData(
      reduceMotion: media?.disableAnimations ?? false,
      reduceTransparency:
          (scope?.reduceTransparency ?? false) ||
          !NeoTheme.of(context).glassEnabled,
      boldText: media?.boldText ?? false,
      highContrast: media?.highContrast ?? false,
      textScaler: media?.textScaler ?? TextScaler.noScaling,
    );
  }

  @override
  Widget build(BuildContext context) {
    final MediaQueryData media =
        MediaQuery.maybeOf(context) ?? const MediaQueryData();
    final bool reduce =
        reduceTransparency ??
        context
            .dependOnInheritedWidgetOfExactType<_NeoAccessibilityScope>()
            ?.reduceTransparency ??
        false;
    Widget result = _NeoAccessibilityScope(
      reduceTransparency: reduce,
      child: child,
    );
    if (reduce) {
      final theme = NeoTheme.of(context);
      if (theme.glassEnabled) {
        result = NeoTheme(glassEnabled: false, child: result);
      }
    }
    return MediaQuery(
      data: media.copyWith(
        disableAnimations: reduceMotion ?? media.disableAnimations,
        boldText: boldText ?? media.boldText,
        highContrast: highContrast ?? media.highContrast,
        textScaler: textScale == null
            ? media.textScaler
            : TextScaler.linear(textScale!),
      ),
      child: result,
    );
  }
}

class _NeoAccessibilityScope extends InheritedWidget {
  const _NeoAccessibilityScope({
    required this.reduceTransparency,
    required super.child,
  });
  final bool reduceTransparency;
  @override
  bool updateShouldNotify(_NeoAccessibilityScope old) =>
      old.reduceTransparency != reduceTransparency;
}

/// [child] with the [NeoTheme]'s fonts as its default text style, for
/// Liquidum surfaces that draw their labels in the inherited family.
/// Nothing is added when the theme sets no family.
Widget neoFontScope(BuildContext context, Widget child) {
  final NeoFonts fonts = NeoTheme.of(context).fonts;
  if (fonts.family == null && fonts.fallback == null) return child;
  return DefaultTextStyle.merge(
    style: TextStyle(
      fontFamily: fonts.family,
      fontFamilyFallback: fonts.fallback,
    ),
    child: child,
  );
}

/// [child] with a whole default text style: the theme's body text in the
/// label color for [brightness] (the theme's by default), undecorated and in
/// the [NeoTheme]'s fonts. For content NeoUI shows in its own routes and
/// overlays (sheets, popovers), where no Material gives one and Flutter's
/// fallback (large, red, underlined) would show instead.
Widget neoContentScope(
  BuildContext context,
  Widget child, {
  Brightness? brightness,
}) {
  final ThemeData theme = Theme.of(context);
  final bool dark = (brightness ?? theme.brightness) == Brightness.dark;
  final Color label = dark ? const Color(0xFFFFFFFF) : const Color(0xFF000000);
  final TextStyle body = (theme.textTheme.bodyLarge ?? const TextStyle())
      .copyWith(color: label, decoration: TextDecoration.none);
  return IconTheme.merge(
    data: IconThemeData(color: label),
    child: DefaultTextStyle(
      style: NeoTheme.of(context).fonts.apply(body),
      child: child,
    ),
  );
}

/// Label color on NeoUI's glass: black in light mode, white in dark.
Color neoLabel(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
    ? const Color(0xFFFFFFFF)
    : const Color(0xFF000000);

/// The system blue, or the [NeoTheme]'s accent.
Color neoAccent(BuildContext context) =>
    NeoTheme.of(context).colors.accent ??
    (Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF0A84FF)
        : const Color(0xFF007AFF));

/// UIKit's `systemFill`: tracks and unfilled parts.
Color neoFill(BuildContext context) {
  final bool dark = Theme.of(context).brightness == Brightness.dark;
  final bool strong = MediaQuery.maybeHighContrastOf(context) ?? false;
  return Color.fromRGBO(120, 120, 128, (dark ? .36 : .2) * (strong ? 1.6 : 1));
}

/// The frosted surface glass falls back to under reduced transparency.
Color neoFrosted(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
    ? const Color(0xF2252528)
    : const Color(0xF5F7F7F9);
