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

import 'package:adaptive_liquid_glass/src/menu/glass_menu_anchor.dart';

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
                            if (context.mounted) onChanged?.call(c);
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
      if (sample != true) return;
      await sheetRoute?.completed;
      if (!context.mounted) return;
      final picked = await pickColorFromApp(context);
      if (picked != null && context.mounted) {
        current = picked.withValues(alpha: supportsOpacity ? current.a : 1);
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

// The package picker uses this anchor internally, but does not expose its
// controller. Attach it here so Android Back closes only the overlay.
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
  final controller = glass.GlassMenuController();
  bool get isOpen => controller.isOpen;
  LocalHistoryEntry? entry;
  void open(VoidCallback showMenu) {
    if (entry != null || isOpen) return;
    final route = ModalRoute.of(context);
    showMenu();
    if (route == null || !isOpen) return;
    entry = LocalHistoryEntry(
      impliesAppBarDismissal: false,
      onRemove: () {
        entry = null;
        if (mounted && isOpen) controller.close();
      },
    );
    route.addLocalHistoryEntry(entry!);
  }

  @override
  void dispose() {
    final previous = entry;
    if (previous != null)
      WidgetsBinding.instance.addPostFrameCallback((_) {
        previous.remove();
      });
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onChanged != null;
    final scheme = Theme.of(context).colorScheme;
    final color = enabled
        ? scheme.primary
        : scheme.onSurface.withValues(alpha: .4);
    return GlassMenuAnchor(
      controller: controller,
      mode: GlassRenderMode.shader,
      placement: glass.GlassMenuPlacement.corner,
      items: [
        for (final e in widget.items.entries)
          glass.GlassMenuItem(
            label: e.value,
            checked: e.key == widget.value,
            onSelected: enabled ? () => widget.onChanged?.call(e.key) : null,
          ),
      ],
      builder: (context, showMenu) {
        // The opener remounts after selection or outside dismissal.
        if (entry != null && !isOpen) {
          final previous = entry;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && previous == entry) previous?.remove();
          });
        }
        return Semantics(
          button: true,
          enabled: enabled,
          label: widget.semanticLabel,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: enabled ? () => open(showMenu) : null,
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
          ),
        );
      },
    );
  }
}

// Keep the package's slide, drag, dismissal and settled glass. On Android
// use its frosted renderer during the slide, avoiding a full-screen
// Impeller shader pass per frame. Keep the picker subtree mounted.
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
          final moving = theme.copyWith(androidShaderBudget: 0);
          return GlassLayerOptOut(
            child: AnimatedBuilder(
              animation: animation,
              child: page,
              builder: (_, child) => glass.LiquidGlassTheme(
                data: animation.isCompleted ? theme : moving,
                child: child!,
              ),
            ),
          );
        },
      ),
    );
  }
}
