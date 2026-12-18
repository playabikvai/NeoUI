import 'package:adaptive_liquid_glass/adaptive_liquid_glass.dart' as glass;
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart'
    show ColorScheme, Colors, Theme, ThemeData;

/// NeoUI's typefaces. Leave a family out and the app's own font is used.
/// The values are plain family names, so the same choice carries over to
/// other platforms.
@immutable
class NeoFonts {
  const NeoFonts({this.family, this.fallback, this.rounded});

  /// Text in controls: labels, titles, values.
  final String? family;

  /// Tried in order when [family] lacks a character (Persian, Arabic...).
  final List<String>? fallback;

  /// Rounded figures, such as a stepper's count.
  final String? rounded;

  /// [style] in NeoUI's family; a family already set on [style] wins.
  TextStyle apply(TextStyle style) => style.copyWith(
    fontFamily: style.fontFamily ?? family,
    fontFamilyFallback: style.fontFamilyFallback ?? fallback,
  );

  /// These fonts, with any family [other] sets taking its place.
  NeoFonts merge(NeoFonts? other) => other == null
      ? this
      : NeoFonts(
          family: other.family ?? family,
          fallback: other.fallback ?? fallback,
          rounded: other.rounded ?? rounded,
        );
}

/// NeoUI's colors. Anything left null takes the component's own default,
/// which follows light and dark mode.
@immutable
class NeoColors {
  const NeoColors({this.accent, this.secondary, this.glass, this.badge});

  /// Selected and active parts: a selected tab, a switch that is on.
  final Color? accent;

  /// Unselected and inactive parts.
  final Color? secondary;

  /// A tint laid over glass surfaces.
  final Color? glass;

  /// Badges.
  final Color? badge;

  /// iOS's system blue, NeoUI's accent when none is set.
  static const Color systemBlue = Color(0xff007aff);

  /// iOS's system blue in dark mode.
  static const Color systemBlueDark = Color(0xff0a84ff);

  /// [accent], or iOS's system blue for [brightness] when it is unset.
  Color accentFor(Brightness brightness) =>
      accent ?? (brightness == Brightness.dark ? systemBlueDark : systemBlue);

  NeoColors merge(NeoColors? other) => other == null
      ? this
      : NeoColors(
          accent: other.accent ?? accent,
          secondary: other.secondary ?? secondary,
          glass: other.glass ?? glass,
          badge: other.badge ?? badge,
        );
}

/// What a [NeoTheme] gives the components below it.
@immutable
class NeoThemeData {
  const NeoThemeData({
    this.glassEnabled = true,
    this.colors = const NeoColors(),
    this.fonts = const NeoFonts(),
  });
  final bool glassEnabled;
  final NeoColors colors;
  final NeoFonts fonts;
}

/// Place above the surfaces and controls that share a rendering preference,
/// colors and fonts. A NeoTheme inside another keeps the outer one's
/// rendering preference, colors and fonts except those it sets.
///
/// The defaults are NeoUI's own look, so the components need no styling:
///
/// ```dart
/// MaterialApp(
///   theme: NeoTheme.appTheme(Brightness.light),
///   darkTheme: NeoTheme.appTheme(Brightness.dark),
///   builder: (context, child) => NeoTheme(child: child!),
/// )
/// ```
class NeoTheme extends StatelessWidget {
  const NeoTheme({
    super.key,
    required this.child,
    this.glassEnabled,
    this.colors,
    this.fonts,
  });
  final Widget child;

  /// Whether the components below draw Liquid Glass. Null keeps the outer
  /// theme's choice (glass, when there is none).
  final bool? glassEnabled;
  final NeoColors? colors;
  final NeoFonts? fonts;

  /// The nearest theme's values, or NeoUI's defaults when there is none.
  static NeoThemeData of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_NeoScope>()?.data ??
      const NeoThemeData();

  /// The app theme NeoUI's components are designed on: iOS's system blue,
  /// grouped background and surfaces, in [fonts] when given. Pass it to
  /// `MaterialApp.theme` and `darkTheme`; change any of it with `copyWith`.
  static ThemeData appTheme(
    Brightness brightness, {
    NeoFonts fonts = const NeoFonts(),
    NeoColors colors = const NeoColors(),
  }) {
    final dark = brightness == Brightness.dark;
    return ThemeData(
      fontFamily: fonts.family,
      fontFamilyFallback: fonts.fallback,
      colorScheme: ColorScheme.fromSeed(
        seedColor: colors.accent ?? NeoColors.systemBlue,
        brightness: brightness,
        primary: colors.accentFor(brightness),
        surface: dark ? const Color(0xff1c1c1e) : Colors.white,
        onSurface: dark ? Colors.white : Colors.black,
      ),
      scaffoldBackgroundColor: dark
          ? const Color(0xff000000)
          : const Color(0xfff2f2f7),
    );
  }

  @override
  Widget build(BuildContext context) {
    final outer = of(context);
    final enabled = glassEnabled ?? outer.glassEnabled;
    final Widget scope = _NeoScope(
      data: NeoThemeData(
        glassEnabled: enabled,
        colors: outer.colors.merge(colors),
        fonts: outer.fonts.merge(fonts),
      ),
      child: glass.LiquidGlassTheme(
        data: glass.LiquidGlassThemeData(
          supportLiquidGlassOnAndroid: enabled,
          defaultMode: enabled
              ? glass.GlassRenderMode.auto
              : glass.GlassRenderMode.material,
        ),
        child: child,
      ),
    );
    // The glass reads light or dark from the platform's brightness; below
    // a NeoTheme it follows the app theme instead, so that an app shown
    // dark on a phone set to light (or light on one set to dark) gets
    // dark (or light) glass, menus, alerts and pickers.
    // Only the outermost NeoTheme does it, so that the many nested ones
    // (each switch and slider has one) don't rebuild with every change of
    // the MediaQuery, such as the keyboard's inset as it slides.
    if (context.getInheritedWidgetOfExactType<_NeoScope>() != null) {
      return scope;
    }
    final MediaQueryData? media = MediaQuery.maybeOf(context);
    if (media == null ||
        context.findAncestorWidgetOfExactType<Theme>() == null) {
      return scope;
    }
    // Always wrapped (even when they agree), so that a change of theme
    // never changes the tree's shape and remounts the app below.
    return MediaQuery(
      data: media.copyWith(platformBrightness: Theme.of(context).brightness),
      child: scope,
    );
  }
}

class _NeoScope extends InheritedWidget {
  const _NeoScope({required this.data, required super.child});
  final NeoThemeData data;
  @override
  bool updateShouldNotify(_NeoScope old) =>
      old.data.glassEnabled != data.glassEnabled ||
      !identical(old.data.colors, data.colors) ||
      !identical(old.data.fonts, data.fonts);
}
