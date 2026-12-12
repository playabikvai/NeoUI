import 'src/button_motion.dart';

import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform;

import 'src/segments.dart';
import "src/glass_toggle.dart";
import "src/glass_slider.dart";

import 'package:cupertino_native_better/cupertino_native_better.dart' as cn;
// CN uses Flutter's original Material types for its Android controls.
// ignore: deprecated_member_use
import 'package:flutter/material.dart' as legacy;
import 'package:adaptive_liquid_glass/adaptive_liquid_glass.dart' as glass;
import 'package:material_ui/material_ui.dart';

/// Call before runApp to warm the Android glass shaders.
abstract final class NeoCore {
  static Future<void> initialize() async {
    WidgetsFlutterBinding.ensureInitialized();
    await glass.AdaptiveLiquidGlass.initialize(
      supportLiquidGlassOnAndroid: true,
    );
  }
}

/// Place above the surfaces and controls that share a rendering preference.
/// The host MaterialApp owns color, typography and brightness.
class NeoTheme extends StatelessWidget {
  const NeoTheme({super.key, required this.child, this.glassEnabled = true});
  final Widget child;
  final bool glassEnabled;

  @override
  Widget build(BuildContext context) => glass.LiquidGlassTheme(
    data: glass.LiquidGlassThemeData(
      supportLiquidGlassOnAndroid: glassEnabled,
      defaultMode: glassEnabled
          ? glass.GlassRenderMode.auto
          : glass.GlassRenderMode.material,
    ),
    child: child,
  );
}

class NeoGlassContainer extends StatelessWidget {
  const NeoGlassContainer({
    super.key,
    required this.child,
    this.radius = 20,
    this.padding = EdgeInsets.zero,
  }) : assert(radius >= 0);
  final Widget child;
  final double radius;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => glass.LiquidGlass(
    shape: glass.GlassShape.rect(radius),
    padding: padding,
    child: child,
  );
}

class NeoGlassCard extends StatelessWidget {
  const NeoGlassCard({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => NeoGlassContainer(
    radius: 28,
    padding: const EdgeInsets.all(24),
    child: child,
  );
}

enum NeoButtonStyle {
  plain,
  gray,
  tinted,
  bordered,
  borderedProminent,
  filled,
  glass,
  prominentGlass,
  clearGlass,
}

enum NeoButtonSize { mini, small, regular, large, extraLarge }

class NeoButton extends StatelessWidget {
  const NeoButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.style = NeoButtonStyle.glass,
    this.size = NeoButtonSize.regular,
    this.tint,
    this.foregroundColor,
  }) : _only = false;
  const NeoButton.icon({
    super.key,
    required IconData this.icon,
    required this.label,
    required this.onPressed,
    this.style = NeoButtonStyle.glass,
    this.size = NeoButtonSize.regular,
    this.tint,
    this.foregroundColor,
  }) : _only = true;

  final String label;
  final IconData? icon;
  final bool _only;
  final VoidCallback? onPressed;
  final NeoButtonStyle style;
  final NeoButtonSize size;
  final Color? tint, foregroundColor;

  @override
  Widget build(BuildContext context) {
    return ButtonMotion(
      label: label,
      activate: onPressed,
      child: _surface(context),
    );
  }

  Widget _surface(BuildContext context) {
    final enabled = onPressed != null;
    final accent = tint ?? Theme.of(context).colorScheme.primary;
    final height = const [28.0, 32.0, 38.0, 46.0, 54.0][size.index];
    final native =
        defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS;
    if (native) {
      final config = cn.CNButtonConfig(
        style: cn.CNButtonStyle.values.byName(style.name),
        shrinkWrap: true,
        minHeight: height,
        labelColor: foregroundColor,
      );
      return _only
          ? cn.CNButton.icon(
              config: config,
              customIcon: icon,
              semanticLabel: label,
              enabled: enabled,
              tint: tint,
              onPressed: onPressed,
            )
          : cn.CNButton(
              config: config,
              label: label,
              customIcon: icon,
              enabled: enabled,
              tint: tint,
              onPressed: onPressed,
            );
    }
    if (_glass(context) && style == NeoButtonStyle.clearGlass) {
      return Semantics(
        button: true,
        enabled: enabled,
        label: label,
        excludeSemantics: true,
        onTap: onPressed,
        child: Opacity(
          opacity: enabled ? 1 : .45,
          child: glass.LiquidGlass(
            glass: glass.Glass.clear,
            onPressed: onPressed,
            child: Container(
              height: height,
              width: _only ? height : null,
              padding: EdgeInsets.symmetric(
                horizontal: _only ? 0 : height * .4,
              ),
              alignment: _only ? Alignment.center : null,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null)
                    Icon(
                      icon,
                      size: height * .5,
                      color: foregroundColor ?? tint,
                    ),
                  if (!_only && icon != null) const SizedBox(width: 7),
                  if (!_only)
                    Text(
                      label,
                      style: TextStyle(
                        color: foregroundColor ?? tint,
                        fontSize: height * .41,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
    }
    final kind = switch (style) {
      NeoButtonStyle.plain => glass.GlassButtonStyle.plain,
      NeoButtonStyle.gray ||
      NeoButtonStyle.tinted ||
      NeoButtonStyle.bordered => glass.GlassButtonStyle.bordered,
      NeoButtonStyle.filled || NeoButtonStyle.borderedProminent =>
        glass.GlassButtonStyle.borderedProminent,
      NeoButtonStyle.prominentGlass => glass.GlassButtonStyle.glassProminent,
      _ => glass.GlassButtonStyle.glass,
    };
    final color = style == NeoButtonStyle.gray ? null : accent;
    final fg =
        foregroundColor ??
        (style == NeoButtonStyle.gray
            ? Theme.of(context).colorScheme.onSurface
            : style == NeoButtonStyle.plain
            ? tint
            : null);
    final scale = glass.GlassControlSize.values.byName(size.name);
    final button = icon == null
        ? glass.GlassButton(
            onPressed: onPressed,
            style: kind,
            tint: color,
            foregroundColor: fg,
            size: scale,
            child: Text(label),
          )
        : glass.GlassButton.icon(
            icon: icon!,
            label: _only ? null : Text(label),
            semanticLabel: _only ? label : null,
            onPressed: onPressed,
            style: kind,
            tint: color,
            foregroundColor: fg,
            size: scale,
          );
    if (style == NeoButtonStyle.bordered ||
        style == NeoButtonStyle.borderedProminent) {
      return DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: ShapeDecoration(
          shape: StadiumBorder(
            side: BorderSide(
              width: 1,
              color: accent.withValues(alpha: enabled ? .6 : .2),
            ),
          ),
        ),
        child: button,
      );
    }
    return button;
  }
}

/// Adjacent glass buttons blend within the group's spacing threshold.
class NeoGlassButtonGroup extends StatelessWidget {
  const NeoGlassButtonGroup({
    super.key,
    required this.children,
    this.spacing = 12,
    this.gap = 4,
  }) : assert(spacing >= 0 && gap >= 0);
  final List<NeoButton> children;
  final double spacing, gap;
  @override
  Widget build(BuildContext context) {
    final row = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: gap,
      children: children,
    );
    return _glass(context)
        ? glass.GlassGroup(spacing: spacing, child: row)
        : row;
  }
}

bool _glass(BuildContext context) =>
    glass.LiquidGlassTheme.of(context).supportLiquidGlassOnAndroid;

// The legacy controls cannot see material_ui's Material or Theme.
Widget _bridge(BuildContext context, Widget child) => legacy.Theme(
  data: legacy.ThemeData(
    brightness: Theme.of(context).brightness,
    colorSchemeSeed: Theme.of(context).colorScheme.primary,
  ),
  child: legacy.Material(type: legacy.MaterialType.transparency, child: child),
);

class NeoSwitch extends StatelessWidget {
  const NeoSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.onSettled,
    this.semanticLabel,
  });
  final ValueChanged<bool>? onSettled;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => _glass(context)
      ? Semantics(
          label: semanticLabel,
          child: GlassToggle(
            onSettled: onSettled,
            value: value,
            onChanged: onChanged,
          ),
        )
      : _bridge(
          context,
          cn.CNSwitch(
            value: value,
            semanticLabel: semanticLabel,
            enabled: onChanged != null,
            onChanged: (v) => onChanged?.call(v),
          ),
        );
}

class NeoSlider extends StatelessWidget {
  const NeoSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.semanticLabel,
  }) : assert(min < max),
       assert(value >= min && value <= max);
  final double value;
  final double min;
  final double max;
  final String? semanticLabel;
  final ValueChanged<double>? onChanged;

  @override
  Widget build(BuildContext context) => _glass(context)
      ? Semantics(
          label: semanticLabel,
          child: GlassSlider(
            tint: const Color(0xffffbf00),
            min: min,
            max: max,
            value: value,
            onChanged: onChanged,
          ),
        )
      : _bridge(
          context,
          cn.CNSlider(
            min: min,
            max: max,
            value: value,
            semanticLabel: semanticLabel,
            enabled: onChanged != null,
            onChanged: (v) => onChanged?.call(v),
          ),
        );
}

class NeoSegmentedControl extends StatelessWidget {
  const NeoSegmentedControl({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onChanged,
  });
  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    assert(
      labels.length >= 2 && selectedIndex >= 0 && selectedIndex < labels.length,
    );
    if (_glass(context)) {
      return GlassSegmentedControl<int>(
        segments: [
          for (var i = 0; i < labels.length; i++)
            glass.GlassSegment(value: i, label: Text(labels[i])),
        ],
        selected: selectedIndex,
        onChanged: onChanged,
      );
    }
    return _bridge(
      context,
      cn.CNSegmentedControl(
        labels: labels,
        selectedIndex: selectedIndex,
        onValueChanged: onChanged,
      ),
    );
  }
}
