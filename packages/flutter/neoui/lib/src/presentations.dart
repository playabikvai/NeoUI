// Package internals pinned to adaptive_liquid_glass 0.8.0. Reuse its panel,
// geometry and springs without capturing the entire screen for each frame.
// ignore_for_file: implementation_imports
import 'package:adaptive_liquid_glass/src/color_picker/color_picker_metrics.dart';
import 'package:adaptive_liquid_glass/src/picker/picker_metrics.dart';

import 'package:flutter/physics.dart' show SpringSimulation;
import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoTheme, CupertinoThemeData, CupertinoTextThemeData;
import 'package:material_ui/material_ui.dart';
import 'package:adaptive_liquid_glass/src/menu/menu_metrics.dart';
import 'package:adaptive_liquid_glass/src/color_picker/color_swatch_dot.dart';

import 'color_panel.dart';

import 'dart:ui' as ui;

import 'package:flutter/rendering.dart'
    show PaintingContext, PaintingContextCallback;
import 'package:adaptive_liquid_glass/src/degraded/degraded_look.dart';
import 'package:adaptive_liquid_glass/src/core/glass_constants.dart';
import 'package:adaptive_liquid_glass/src/core/shape_border.dart';

import 'package:adaptive_liquid_glass/adaptive_liquid_glass.dart' as ag;
import 'package:adaptive_liquid_glass/src/layer/glass_layer.dart';
import 'package:adaptive_liquid_glass/src/sheet/sheet_metrics.dart';

import 'package:liquidum/src/glass.dart' as liquid;

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;

import 'package:adaptive_liquid_glass/src/color_picker/eyedropper.dart';

class ColorControl extends StatelessWidget {
  const ColorControl({
    super.key,
    required this.label,
    required this.value,
    required this.supportsOpacity,
    this.onPanelVisibility,
    required this.onChanged,
  });
  final String label;
  final Color value;
  final bool supportsOpacity;
  final ValueChanged<bool>? onPanelVisibility;
  final ValueChanged<Color>? onChanged;

  Future<void> _show(BuildContext context) async {
    var current = value;
    var published = value;
    while (context.mounted) {
      ModalRoute<dynamic>? sheetRoute;
      final safeBottom = MediaQuery.viewPaddingOf(context).bottom;
      final frost = context
          .findAncestorStateOfType<_ColorBackdropState>()
          ?.painter;
      final look = DegradedLook.of(
        ag.Glass.regular,
        GlassConstants.standard,
        Theme.of(context).brightness,
      );
      final border = sizeIndependentBorder(
        ag.GlassShape.rect(SheetMetrics.cornerRadius),
      );
      frost?.open(look.blurSigma);
      onPanelVisibility?.call(true);
      bool? sample;
      try {
        sample = await liquid.showGlassSheet<bool>(
          floatingGlass: true,
          // Liquidum moves the panel. Only its stationary material uses
          // the dev.19 adaptive sheet surface (insets are already applied).
          onSurfaceRect: frost?.move,
          floatingSurface: frost != null
              ? DecoratedBox(
                  decoration: ShapeDecoration(
                    shape: border.copyWith(side: look.rim),
                    color: look.fill,
                  ),
                )
              : GlassLayerOptOut(
                  child: ag.LiquidGlassTheme(
                    data: ag.LiquidGlassTheme.of(context)
                        .copyWith(androidShaderBudget: 0),
                    child: ag.GlassGroup(
                      mode: ag.GlassRenderMode.shader,
                      child: ag.LiquidGlass(
                        mode: ag.GlassRenderMode.shader,
                        shape: ag.GlassShape.rect(SheetMetrics.cornerRadius),
                        child: const SizedBox.expand(),
                      ),
                    ),
                  ),
                ),
          context: context,
          brightness: Theme.of(context).brightness,
          detents: [
            liquid.GlassSheetDetent.height(
              ColorPickerMetrics.sheetHeight +
                  GlassColorPickerPanel.extraHeight -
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
        );
        await sheetRoute?.completed;
      } finally {
        frost?.close();
        if (context.mounted) onPanelVisibility?.call(false);
      }
      // Keep the obscured gallery stationary during continuous colour edits.
      if (context.mounted && current != published) {
        published = current;
        onChanged?.call(current);
      }
      if (sample != true) return;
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
    liquid.Glass.precache();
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
      plainSource: true,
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
      sourceContent: const SizedBox.shrink(),
      child: label,
    );
  }
}

/// Wrap a full-screen, static picker host to share one blur across sheet frames.
class NeoColorBackdrop extends StatefulWidget {
  const NeoColorBackdrop({super.key, required this.child});
  final Widget child;
  @override
  State<NeoColorBackdrop> createState() => _ColorBackdropState();
}

class _ColorBackdropState extends State<NeoColorBackdrop> {
  final painter = _FrozenFrost();
  @override
  Widget build(BuildContext context) => SnapshotWidget(
    autoresize: true,
    controller: painter.controller,
    mode: SnapshotMode.permissive,
    painter: painter,
    child: widget.child,
  );
  @override
  void dispose() {
    painter.dispose();
    super.dispose();
  }
}

class _FrozenFrost extends SnapshotPainter {
  final controller = SnapshotController();
  Rect rect = Rect.zero;
  ui.Image? blurred, source;
  double sigma = 0;
  bool disposed = false;
  void open(double blur) {
    sigma = blur;
    controller.allowSnapshotting = true;
  }

  void move(Rect area) {
    if (disposed || area == rect) return;
    rect = area;
    notifyListeners();
  }

  void close() {
    if (disposed) return;
    controller.allowSnapshotting = false;
    blurred?.dispose();
    blurred = null;
    source = null;
    rect = Rect.zero;
  }

  @override
  void dispose() {
    close();
    disposed = true;
    controller.dispose();
    super.dispose();
  }

  @override
  bool shouldRepaint(covariant _FrozenFrost oldPainter) => this != oldPainter;
  @override
  void paint(
    PaintingContext context,
    Offset offset,
    Size size,
    PaintingContextCallback painter,
  ) => painter(context, offset);
  @override
  void paintSnapshot(
    PaintingContext context,
    Offset offset,
    Size size,
    ui.Image image,
    Size sourceSize,
    double pixelRatio,
  ) {
    final canvas = context.canvas;
    final full = Offset.zero & sourceSize;
    final dst = offset & size;
    canvas.drawImageRect(image, full, dst, Paint());
    if (rect.isEmpty || !rect.overlaps(Offset.zero & size)) return;
    // Low-frequency frost only needs half a sample per logical point.
    if (!identical(image, source)) {
      blurred?.dispose();
      final recorder = ui.PictureRecorder();
      final target = Offset.zero & (size * .5);
      Canvas(recorder).drawImageRect(
        image,
        full,
        target,
        Paint()
          ..filterQuality = FilterQuality.medium
          ..imageFilter = ui.ImageFilter.blur(
            sigmaX: sigma * .5,
            sigmaY: sigma * .5,
            tileMode: TileMode.clamp,
          ),
      );
      final picture = recorder.endRecording();
      blurred = picture.toImageSync(target.width.ceil(), target.height.ceil());
      picture.dispose();
      source = image;
    }
    final area = rect.shift(offset);
    final radius = SheetMetrics.cornerRadius * area.width / size.width;
    canvas.save();
    canvas.clipRSuperellipse(
      RSuperellipse.fromRectAndRadius(area, Radius.circular(radius)),
    );
    canvas.drawImageRect(
      blurred!,
      Offset.zero & (size * .5),
      dst,
      Paint()..filterQuality = FilterQuality.low,
    );
    canvas.restore();
  }
}
