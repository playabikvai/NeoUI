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

class NeoButton extends StatelessWidget {
  const NeoButton({super.key, required this.label, required this.onPressed})
    : _icon = null;
  const NeoButton.icon({
    super.key,
    required IconData icon,
    required this.label,
    required this.onPressed,
  }) : _icon = icon;

  final String label;
  final IconData? _icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => _icon == null
      ? cn.CNButton(
          label: label,
          enabled: onPressed != null,
          onPressed: onPressed,
        )
      : cn.CNButton.icon(
          customIcon: _icon,
          semanticLabel: label,
          enabled: onPressed != null,
          onPressed: onPressed,
        );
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
