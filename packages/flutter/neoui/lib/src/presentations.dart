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

import 'dart:ui' show ImageFilter, lerpDouble;
import 'dart:math' as math;

import 'package:adaptive_liquid_glass/src/menu/glass_menu_row.dart';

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
  bool active = false;

  Future<void> open() async {
    if (active) return;
    final box = context.findRenderObject()! as RenderBox;
    final nav = Navigator.of(context);
    final origin = box.localToGlobal(
      box.size.centerRight(Offset.zero),
      ancestor: nav.overlay!.context.findRenderObject(),
    );
    final themes = InheritedTheme.capture(from: context, to: nav.context);
    final reduce = MediaQuery.disableAnimationsOf(context);
    final items = widget.items;
    final selected = widget.value;
    final route = RawDialogRoute<T>(
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: Colors.transparent,
      transitionDuration: reduce
          ? Duration.zero
          : const Duration(milliseconds: 330),
      transitionBuilder: (_, animation, _, child) => child,
      pageBuilder: (ctx, animation, _) => themes.wrap(
        _RepeatMenu(
          origin: origin,
          count: items.length,
          animation: animation,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              vertical: MenuMetrics.verticalPadding,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final e in items.entries)
                  GlassMenuRow(
                    item: glass.GlassMenuItem(
                      label: e.value,
                      checked: e.key == selected,
                      onSelected: () => Navigator.pop(ctx, e.key),
                    ),
                    choices: true,
                    icons: false,
                    onTap: () {
                      if (ModalRoute.of(ctx)!.isCurrent)
                        Navigator.pop(ctx, e.key);
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    setState(() => active = true);
    final result = await nav.push(route);
    await route.completed;
    if (!mounted) return;
    setState(() => active = false);
    if (result != null) widget.onChanged?.call(result);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onChanged != null;
    final scheme = Theme.of(context).colorScheme;
    final color = enabled
        ? scheme.primary
        : scheme.onSurface.withValues(alpha: .4);
    return AnimatedOpacity(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 85),
      opacity: active ? 0 : 1,
      child: Semantics(
        button: true,
        enabled: enabled,
        label: widget.semanticLabel,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: enabled ? open : null,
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
      ),
    );
  }
}

// Keep the rows at their final layout size. Only the lens changes geometry.
class _RepeatMenu extends StatelessWidget {
  const _RepeatMenu({
    required this.origin,
    required this.count,
    required this.animation,
    required this.child,
  });
  final Offset origin;
  final int count;
  final Animation<double> animation;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final padding = MediaQuery.paddingOf(context);
    final scale = MediaQuery.textScalerOf(context).scale(17) / 17;
    return LayoutBuilder(
      builder: (context, bounds) {
        const margin = MenuMetrics.screenMargin;
        final area = Rect.fromLTRB(
          padding.left + margin,
          padding.top + 8,
          bounds.maxWidth - padding.right - margin,
          bounds.maxHeight - padding.bottom - 8,
        );
        final w = math.min(MenuMetrics.width, area.width);
        final h = math.min(
          area.height,
          MenuMetrics.verticalPadding * 2 +
              count * MenuMetrics.rowHeight * math.max(1.0, scale),
        );
        final start = origin - const Offset(7, 0);
        final x = (origin.dx - w).clamp(
          area.left,
          math.max(area.left, area.right - w),
        );
        final y =
            (start.dy + h - 20 <= area.bottom
                    ? start.dy - 20
                    : start.dy + 20 - h)
                .clamp(area.top, math.max(area.top, area.bottom - h));
        final target = Offset(x + w / 2, y + h / 2);
        return AnimatedBuilder(
          animation: animation,
          child: RepaintBoundary(child: child),
          builder: (_, rows) {
            final t = animation.value;
            final width = lerpDouble(
              38,
              w,
              const Interval(0, .93, curve: Curves.easeOutCubic).transform(t),
            )!;
            final height = lerpDouble(
              38,
              h,
              const Interval(.08, 1, curve: Curves.easeInOutCubic).transform(t),
            )!;
            final center = Offset(
              lerpDouble(
                start.dx,
                target.dx,
                const Interval(0, .93, curve: Curves.easeOutCubic).transform(t),
              )!,
              lerpDouble(start.dy, target.dy, Curves.easeInOut.transform(t))!,
            );
            final r = lerpDouble(
              math.min(width, height) / 2,
              MenuMetrics.cornerRadius,
              const Interval(.36, 1, curve: Curves.easeOut).transform(t),
            )!;
            final clarity = const Interval(
              .28,
              .86,
              curve: Curves.easeInOut,
            ).transform(t);
            final blur = 3.2 * (1 - clarity);
            return Stack(
              children: [
                Positioned.fromRect(
                  rect: Rect.fromCenter(
                    center: center,
                    width: width,
                    height: height,
                  ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(r),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x24000000),
                          blurRadius: 16,
                          offset: Offset(0, 6),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      key: const ValueKey("repeat-lens"),
                      borderRadius: BorderRadius.circular(r),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: dark
                                ? const Color(0xd92c2c2e)
                                : const Color(0xd9fafafa),
                            border: Border.all(
                              color: const Color(0x38ffffff),
                              width: .7,
                            ),
                            borderRadius: BorderRadius.circular(r),
                          ),
                          child: OverflowBox(
                            minWidth: w,
                            maxWidth: w,
                            minHeight: h,
                            maxHeight: h,
                            child: IgnorePointer(
                              ignoring: t < .85,
                              child: Opacity(
                                opacity: clarity,
                                child: ImageFiltered(
                                  enabled: blur > .05,
                                  imageFilter: ImageFilter.blur(
                                    sigmaX: blur,
                                    sigmaY: blur,
                                  ),
                                  child: rows,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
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
