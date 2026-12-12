// Package internals pinned to adaptive_liquid_glass 0.8.0. Reuse its panel,
// geometry and springs without capturing the entire screen for each frame.
// ignore_for_file: implementation_imports
import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/physics.dart' show SpringSimulation;
import 'package:cupertino_ui/cupertino_ui.dart'
    show
        CupertinoIcons,
        CupertinoTheme,
        CupertinoThemeData,
        CupertinoTextThemeData;
import 'package:material_ui/material_ui.dart';
import 'package:adaptive_liquid_glass/src/menu/menu_metrics.dart';
import 'package:adaptive_liquid_glass/src/color_picker/color_swatch_dot.dart';
import 'package:adaptive_liquid_glass/src/color_picker/glass_color_picker_panel.dart';
import 'package:adaptive_liquid_glass/src/color_picker/eyedropper.dart';
import 'package:adaptive_liquid_glass/adaptive_liquid_glass.dart'
    show GlassRenderMode;

final _spring = SpringSimulation(MenuMetrics.open, 0, 1, 0);
double _progress(double t) => t == 1 ? 1 : _spring.x(.42 * t);
const _open = Duration(milliseconds: 420);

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
      final route = PageRouteBuilder<bool>(
        opaque: false,
        barrierDismissible: true,
        barrierLabel: 'Dismiss',
        barrierColor: Colors.black26,
        transitionDuration: _open,
        reverseTransitionDuration: const Duration(milliseconds: 240),
        pageBuilder: (sheet, _, _) => SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              10,
              8,
              10,
              8 + MediaQuery.viewInsetsOf(sheet).bottom,
            ),
            child: Align(
              alignment: Alignment.bottomCenter,
              child: RepaintBoundary(
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 440),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: Theme.of(sheet).brightness == Brightness.dark
                          ? const [Color(0xfa303033), Color(0xfc222225)]
                          : const [Color(0xfafafafd), Color(0xfcf0f0f5)],
                    ),
                    border: Border.all(
                      color: const Color(0x40ffffff),
                      width: .7,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x24000000),
                        blurRadius: 18,
                        offset: Offset(0, 6),
                      ),
                    ],
                    borderRadius: BorderRadius.circular(32),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Material(
                    type: MaterialType.transparency,
                    child: CupertinoTheme(
                      data: CupertinoThemeData(
                        brightness: Theme.of(sheet).brightness,
                        textTheme: CupertinoTextThemeData(
                          textStyle: Theme.of(sheet).textTheme.bodyLarge!
                              .copyWith(
                                fontFamily: 'Roboto',
                                color: Theme.of(sheet).colorScheme.onSurface,
                              ),
                        ),
                      ),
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
          ),
        ),
        transitionsBuilder: (_, a, _, child) {
          final p = _progress(a.value);
          final squash = math.sin(math.pi * p);
          return FractionalTranslation(
            translation: Offset(0, 1 - p),
            child: Transform.scale(
              alignment: Alignment.bottomCenter,
              scaleX: .88 + .12 * p + .035 * squash,
              scaleY: .78 + .22 * p - .04 * squash,
              child: child,
            ),
          );
        },
      );
      final sample = await Navigator.push(context, route);
      if (sample != true) return;
      await route.completed;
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
            ColorSwatchDot(
              color: supportsOpacity ? value : value.withValues(alpha: 1),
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

class AnchorMenu<T extends Object> extends StatefulWidget {
  const AnchorMenu({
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
  State<AnchorMenu<T>> createState() => _AnchorMenuState<T>();
}

class _AnchorMenuState<T extends Object> extends State<AnchorMenu<T>> {
  bool showing = false;
  Future<void> _show() async {
    if (showing) return;
    final nav = Navigator.of(context);
    final box = context.findRenderObject()! as RenderBox;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final origin = box.localToGlobal(
      Offset(rtl ? 18 : box.size.width - 18, box.size.height / 2),
      ancestor: nav.overlay!.context.findRenderObject(),
    );
    final items = widget.items;
    final selected = widget.value;
    final row = math.max(
      MenuMetrics.rowHeight,
      MediaQuery.textScalerOf(context).scale(17) + 18,
    );
    final route = PageRouteBuilder<T>(
      opaque: false,
      barrierDismissible: true,
      barrierLabel: 'Dismiss',
      transitionDuration: _open,
      reverseTransitionDuration: const Duration(milliseconds: 240),
      pageBuilder: (sheet, _, _) => RepaintBoundary(
        child: Material(
          type: MaterialType.transparency,
          child: ListView(
            primary: false,
            padding: const EdgeInsets.symmetric(
              vertical: MenuMetrics.verticalPadding,
            ),
            itemExtent: row,
            children: [
              for (final e in items.entries)
                Semantics(
                  button: true,
                  selected: e.key == selected,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => Navigator.pop(sheet, e.key),
                    child: Row(
                      children: [
                        SizedBox(
                          width: MenuMetrics.checkLabelStart,
                          child: e.key == selected
                              ? const Icon(
                                  CupertinoIcons.check_mark,
                                  size: MenuMetrics.checkSize,
                                )
                              : null,
                        ),
                        Expanded(
                          child: Text(
                            e.value,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: MenuMetrics.fontSize,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
      transitionsBuilder: (sheet, a, _, child) {
        final screen = MediaQuery.sizeOf(sheet);
        final inset = MediaQuery.paddingOf(sheet);
        const margin = MenuMetrics.screenMargin;
        final w = math.min(MenuMetrics.width, screen.width - 2 * margin);
        final h = math.min(
          items.length * row + MenuMetrics.verticalPadding * 2,
          screen.height - inset.vertical - 2 * margin,
        );
        final x = (origin.dx - (rtl ? 18 : w - 18)).clamp(
          margin,
          screen.width - w - margin,
        );
        final y = (origin.dy - 18).clamp(
          inset.top + margin,
          math.max(
            inset.top + margin,
            screen.height - inset.bottom - h - margin,
          ),
        );
        final t = a.value;
        final p = _progress(const Interval(.07, 1).transform(t));
        final bulge = math.sin(p * math.pi);
        final rise = math.sin(math.pi * t);
        final alpha = const Interval(
          .17,
          .64,
          curve: Curves.easeOut,
        ).transform(t);
        final target = Rect.fromLTWH(x, y.toDouble(), w, h);
        final centre = Offset.lerp(origin, target.center, p)!;
        final rect = Rect.fromCenter(
          center: centre,
          width: 36 + (w - 36) * p - 10 * bulge,
          height: 36 + (h - 36) * p + 8 * bulge,
        );
        final radius = math.min(
          rect.shortestSide / 2,
          18 + (MenuMetrics.cornerRadius - 18) * p + 23 * rise,
        );
        final scheme = Theme.of(sheet).colorScheme;
        return Stack(
          children: [
            Positioned.fromRect(
              rect: rect,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color.lerp(
                        scheme.surface,
                        scheme.onSurface,
                        .045,
                      )!.withValues(alpha: .88),
                      scheme.surface.withValues(alpha: .92),
                    ],
                  ),
                  border: Border.all(
                    width: .65,
                    color: const Color(0x38ffffff),
                  ),
                  borderRadius: BorderRadius.circular(radius),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x24000000),
                      blurRadius: 18,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Positioned.fill(
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 7, sigmaY: 7),
                        child: const SizedBox.expand(),
                      ),
                    ),
                    if (t < .12)
                      Opacity(
                        opacity: 1 - t / .12,
                        child: const Icon(CupertinoIcons.ellipsis, size: 18),
                      ),
                    if (alpha > 0)
                      IgnorePointer(
                        ignoring: alpha < .8,
                        child: OverflowBox(
                          minWidth: w,
                          maxWidth: w,
                          minHeight: h,
                          maxHeight: h,
                          alignment: rtl
                              ? Alignment.topLeft
                              : Alignment.topRight,
                          child: Transform.scale(
                            scale: .94 + .06 * p,
                            alignment: rtl
                                ? Alignment.topLeft
                                : Alignment.topRight,
                            child: SizedBox(
                              width: w,
                              height: h,
                              child: Opacity(
                                opacity: alpha,
                                child: ImageFiltered(
                                  enabled: alpha < 1,
                                  imageFilter: ImageFilter.blur(
                                    sigmaX: 4 * (1 - alpha),
                                    sigmaY: 4 * (1 - alpha),
                                  ),
                                  child: child,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
    setState(() => showing = true);
    final result = await nav.push(route);
    if (mounted && result != null && result != selected)
      widget.onChanged?.call(result);
    await route.completed;
    if (mounted) setState(() => showing = false);
  }

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: widget.semanticLabel,
    enabled: widget.onChanged != null,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onChanged == null ? null : _show,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            widget.items[widget.value]!,
            style: TextStyle(color: Theme.of(context).colorScheme.primary),
          ),
          const SizedBox(width: 8),
          Opacity(
            opacity: showing ? 0 : 1,
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Theme.of(context).colorScheme.onSurface
                    .withValues(alpha: .08),
              ),
              child: const Icon(CupertinoIcons.ellipsis, size: 18),
            ),
          ),
        ],
      ),
    ),
  );
}
