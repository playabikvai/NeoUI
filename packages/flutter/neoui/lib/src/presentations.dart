// Package internals pinned to adaptive_liquid_glass 0.8.0. Reuse its panel,
// geometry and springs without capturing the entire screen for each frame.
// ignore_for_file: implementation_imports
import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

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
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x24000000),
                        blurRadius: 18,
                        offset: Offset(0, 6),
                      ),
                    ],
                    borderRadius: BorderRadius.circular(36),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: Theme.of(sheet).brightness == Brightness.dark
                              ? const [Color(0xad353539), Color(0xbc19191b)]
                              : const [Color(0xcdfafafd), Color(0xddf0f0f5)],
                        ),
                        borderRadius: BorderRadius.circular(36),
                        border: Border.all(
                          color: const Color(0x38ffffff),
                          width: .7,
                        ),
                      ),
                      child: Material(
                        type: MaterialType.transparency,
                        child: CupertinoTheme(
                          data: CupertinoThemeData(
                            brightness: Theme.of(sheet).brightness,
                            textTheme: CupertinoTextThemeData(
                              textStyle: Theme.of(sheet).textTheme.bodyLarge!
                                  .copyWith(
                                    color: Theme.of(sheet)
                                        .colorScheme
                                        .onSurface,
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
  LocalHistoryEntry? entry;
  void open() {
    if (entry != null || controller.isOpen) return;
    final route = ModalRoute.of(context);
    controller.open();
    if (route == null || !controller.isOpen) return;
    entry = LocalHistoryEntry(
      impliesAppBarDismissal: false,
      onRemove: () {
        entry = null;
        if (mounted && controller.isOpen) controller.close();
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
      placement: glass.GlassMenuPlacement.centred,
      items: [
        for (final e in widget.items.entries)
          glass.GlassMenuItem(
            label: e.value,
            checked: e.key == widget.value,
            onSelected: enabled ? () => widget.onChanged?.call(e.key) : null,
          ),
      ],
      builder: (context, _) {
        // The opener remounts after selection or outside dismissal.
        if (entry != null && !controller.isOpen) {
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
            onTap: enabled ? open : null,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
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
                  const SizedBox(width: 5),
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
