import 'package:adaptive_liquid_glass/adaptive_liquid_glass.dart' as glass;
import 'package:flutter/widgets.dart';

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
/// colors and fonts. A NeoTheme inside another keeps the outer one's colors
/// and fonts except those it sets.
class NeoTheme extends StatelessWidget {
  const NeoTheme({
    super.key,
    required this.child,
    this.glassEnabled = true,
    this.colors,
    this.fonts,
  });
  final Widget child;
  final bool glassEnabled;
  final NeoColors? colors;
  final NeoFonts? fonts;

  /// The nearest theme's values, or NeoUI's defaults when there is none.
  static NeoThemeData of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_NeoScope>()?.data ??
      const NeoThemeData();

  @override
  Widget build(BuildContext context) {
    final outer = of(context);
    return _NeoScope(
      data: NeoThemeData(
        glassEnabled: glassEnabled,
        colors: outer.colors.merge(colors),
        fonts: outer.fonts.merge(fonts),
      ),
      child: glass.LiquidGlassTheme(
        data: glass.LiquidGlassThemeData(
          supportLiquidGlassOnAndroid: glassEnabled,
          defaultMode: glassEnabled
              ? glass.GlassRenderMode.auto
              : glass.GlassRenderMode.material,
        ),
        child: child,
      ),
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
