// Package internals pinned to adaptive_liquid_glass 0.8.0. Reuse its panel,
// geometry and springs without capturing the entire screen for each frame.
// ignore_for_file: implementation_imports
import 'package:adaptive_liquid_glass/src/color_picker/color_picker_metrics.dart';
import 'package:adaptive_liquid_glass/src/picker/picker_metrics.dart';
import 'package:adaptive_liquid_glass/src/sheet/glass_sheet_route.dart';
import 'package:adaptive_liquid_glass/src/layer/glass_layer.dart';

import 'package:flutter/physics.dart' show SpringSimulation;
import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoTheme, CupertinoThemeData, CupertinoTextThemeData;
import 'package:material_ui/material_ui.dart';
import 'package:adaptive_liquid_glass/src/menu/menu_metrics.dart';
import 'package:adaptive_liquid_glass/src/color_picker/color_swatch_dot.dart';

import 'color_panel.dart';

import 'package:liquidum/src/glass.dart' as liquid;
import 'package:liquidum/src/shader_program.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:adaptive_liquid_glass/adaptive_liquid_glass.dart' as glass;

import 'package:adaptive_liquid_glass/src/color_picker/eyedropper.dart';
import 'package:adaptive_liquid_glass/adaptive_liquid_glass.dart'
    show GlassRenderMode;

class ColorControl extends StatelessWidget {
  const ColorControl({
    super.key,
    required this.label,
    required this.value,
    required this.supportsOpacity,
    required this.onChanged,
  });
  final String label;
  final Color value;
  final bool supportsOpacity;
  final ValueChanged<Color>? onChanged;

  Future<void> _show(BuildContext context) async {
    var current = value;
    var published = value;
    while (context.mounted) {
      ModalRoute<dynamic>? sheetRoute;
      final safeBottom = MediaQuery.viewPaddingOf(context).bottom;
      final navigator = Navigator.of(context);
      final sample = await navigator.push(
        _ColorRoute(
          themes: InheritedTheme.capture(from: context, to: navigator.context),
          barrierLabel: MaterialLocalizations.of(context)
              .modalBarrierDismissLabel,
          detents: [
            glass.GlassSheetDetent.contentHeight(
              ColorPickerMetrics.sheetHeight +
                  GlassColorPickerPanel.extraHeight +
                  safeBottom -
                  (supportsOpacity ? 0 : ColorPickerMetrics.opacityBlock),
            ),
          ],

          builder: (sheet) {
            sheetRoute = ModalRoute.of(sheet);
            return RepaintBoundary(
              child: Material(
                type: MaterialType.transparency,
                child: CupertinoTheme(
                  data: CupertinoThemeData(
                    brightness: Theme.of(sheet).brightness,
                    textTheme: CupertinoTextThemeData(
                      textStyle: Theme.of(sheet).textTheme.bodyLarge!.copyWith(
                        color: Theme.of(sheet).colorScheme.onSurface,
                      ),
                    ),
                  ),
                  child: Padding(
                    padding: EdgeInsets.only(bottom: safeBottom),
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 386),
                        child: GlassColorPickerPanel(
                          value: current,
                          supportsOpacity: supportsOpacity,
                          title: Text(label),
                          mode: GlassRenderMode.shader,
                          onChanged: (c) {
                            current = c;
                          },
                          onClose: () => Navigator.pop(sheet),
                          onEyedropper: () => Navigator.pop(sheet, true),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      );
      // Keep the obscured gallery stationary during continuous colour edits.
      if (context.mounted && current != published) {
        published = current;
        onChanged?.call(current);
      }
      if (sample != true) return;
      await sheetRoute?.completed;
      if (!context.mounted) return;
      final picked = await pickColorFromApp(context);
      if (picked != null && context.mounted) {
        current = picked.withValues(alpha: supportsOpacity ? current.a : 1);
        published = current;
        onChanged?.call(current);
      }
    }
  }

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: onChanged != null,
    value: value.toARGB32().toRadixString(16).padLeft(8, '0'),
    child: _WellPress(
      onTap: onChanged == null ? null : () => _show(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Expanded(child: Text(label)),
            TweenAnimationBuilder<Color?>(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 190),
              tween: ColorTween(
                end: supportsOpacity ? value : value.withValues(alpha: 1),
              ),
              builder: (_, c, _) => ColorSwatchDot(color: c!),
            ),
          ],
        ),
      ),
    ),
  );
}

class _WellPress extends StatefulWidget {
  const _WellPress({required this.onTap, required this.child});
  final VoidCallback? onTap;
  final Widget child;
  @override
  State<_WellPress> createState() => _WellPressState();
}

class _WellPressState extends State<_WellPress>
    with SingleTickerProviderStateMixin {
  late final press = AnimationController.unbounded(vsync: this, value: 1);
  void animate(double target) {
    if (widget.onTap == null || MediaQuery.disableAnimationsOf(context)) return;
    press.animateWith(
      SpringSimulation(
        MenuMetrics.open,
        press.value,
        target,
        press.velocity,
        snapToEnd: true,
      ),
    );
  }

  @override
  void dispose() {
    press.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: widget.onTap,
    onTapDown: (_) => animate(.97),
    onTapCancel: () => animate(1),
    onTapUp: (_) => animate(1),
    child: ScaleTransition(scale: press, child: widget.child),
  );
}

class PackagePicker<T extends Object> extends StatefulWidget {
  const PackagePicker({
    super.key,
    required this.items,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
  });
  final Map<T, String> items;
  final T value;
  final ValueChanged<T>? onChanged;
  final String? semanticLabel;
  @override
  State<PackagePicker<T>> createState() => _PackagePickerState<T>();
}

class _PackagePickerState<T extends Object> extends State<PackagePicker<T>> {
  @override
  void initState() {
    super.initState();
    // Warm the shared programs before the first menu gesture.
    if (ShaderProgram.filtersSupported) ShaderProgram('glass.frag').load();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onChanged != null;
    final scheme = Theme.of(context).colorScheme;
    final color = enabled
        ? scheme.primary
        : scheme.onSurface.withValues(alpha: .4);
    final label = Semantics(
      button: true,
      enabled: enabled,
      label: widget.semanticLabel,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: PickerMetrics.verticalPadding,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedSwitcher(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 180),
              child: Text(
                widget.items[widget.value]!,
                key: ValueKey(widget.value),
                style: TextStyle(fontSize: 17, color: color),
              ),
            ),
            const SizedBox(width: PickerMetrics.chevronGap),
            Icon(
              CupertinoIcons.chevron_up_chevron_down,
              size: 13,
              color: color,
            ),
          ],
        ),
      ),
    );
    if (!enabled) return label;
    return liquid.GlassMenuAnchor(
      brightness: Theme.of(context).brightness,
      items: () => [
        for (final e in widget.items.entries)
          liquid.GlassMenuItem(
            label: e.value,
            checked: e.key == widget.value,
            onPressed: () {
              if (mounted && widget.items.containsKey(e.key))
                widget.onChanged?.call(e.key);
            },
          ),
      ],
      sourceContent: ExcludeSemantics(
        child: FittedBox(fit: BoxFit.scaleDown, child: label),
      ),
      child: label,
    );
  }
}

// Keep a single frosted rendering path through opening, editing and dismissal.
class _ColorRoute extends GlassSheetRoute<bool> {
  _ColorRoute({
    required this.themes,
    required super.builder,
    required super.detents,
    required super.barrierLabel,
  }) : super(
         initialDetent: 0,
         showGrabber: false,
         isDismissible: true,
         mode: GlassRenderMode.shader,
       );
  final CapturedThemes themes;
  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    final page = super.buildPage(context, animation, secondaryAnimation);
    return themes.wrap(
      Builder(
        builder: (context) {
          final theme = glass.LiquidGlassTheme.of(context);
          return GlassLayerOptOut(
            child: glass.LiquidGlassTheme(
              data: theme.copyWith(androidShaderBudget: 0),
              child: page,
            ),
          );
        },
      ),
    );
  }
}
