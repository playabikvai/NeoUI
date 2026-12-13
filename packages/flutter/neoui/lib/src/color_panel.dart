// Adapted from adaptive_liquid_glass 0.8.0 (MIT, see LICENSE.adaptive_liquid_glass).
// Share NeoUI's segment motion and use a sheet-specific header.
// ignore_for_file: implementation_imports
import 'dart:async';
import 'dart:math' as math;

import 'package:adaptive_liquid_glass/src/color_picker/spectrum_model.dart';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart'
    show FilteringTextInputFormatter, LengthLimitingTextInputFormatter;

import 'package:liquidum/liquidum.dart' as liquid;

import 'package:adaptive_liquid_glass/src/core/glass_colors.dart';

import 'package:adaptive_liquid_glass/src/core/ios_text.dart';
import 'package:adaptive_liquid_glass/src/color_picker/checkerboard_painter.dart';
import 'package:adaptive_liquid_glass/src/color_picker/color_channel_slider.dart';
import 'package:adaptive_liquid_glass/src/color_picker/color_hex.dart';
import 'package:adaptive_liquid_glass/src/color_picker/color_picker_metrics.dart';
import 'package:adaptive_liquid_glass/src/color_picker/color_swatch_grid.dart';
import 'package:adaptive_liquid_glass/src/color_picker/color_value_field.dart';
import 'package:adaptive_liquid_glass/src/color_picker/saved_colors.dart';
import 'package:adaptive_liquid_glass/src/color_picker/saved_colors_row.dart';
import 'package:adaptive_liquid_glass/src/color_picker/spectrum_map.dart';

/// The pages of [GlassColorPickerPanel], as UIColorPickerViewController's
/// segmented control.
enum _Page { grid, spectrum, sliders }

/// The content of `GlassColorPicker`'s sheet, laid out as iOS 26.4's
/// UIColorPickerViewController (measured): a title with a close button,
/// a segmented control paging Grid, Spectrum and Sliders (red, green,
/// blue and the hex code), an opacity slider with its percentage, and the
/// current colour under a separator. Every change calls [onChanged] at
/// once.
///
/// ```dart
/// GlassColorPickerPanel(
///   value: colour,
///   onChanged: (c) => setState(() => colour = c),
///   title: const Text('Accent'),
///   onClose: () => Navigator.pop(context),
/// )
/// ```
///
/// The panel keeps its own colour while open and follows a new [value]
/// from its parent. The current colour sits beside the saved colours and
/// a "+" that saves it; [onEyedropper] adds UIKit's eyedropper.
class GlassColorPickerPanel extends StatefulWidget {
  static const _headerHeight = 78.0;
  static const extraHeight = _headerHeight - ColorPickerMetrics.segmentTop + 10;

  /// Creates the panel.
  const GlassColorPickerPanel({
    super.key,
    required this.value,
    required this.onChanged,
    this.supportsOpacity = true,

    this.title,
    this.onClose,
    this.closeLabel = 'Close',
    this.gridLabel = 'Grid',
    this.spectrumLabel = 'Spectrum',
    this.slidersLabel = 'Sliders',
    this.hueLabel = 'Hue',
    this.redLabel = 'Red',
    this.greenLabel = 'Green',
    this.blueLabel = 'Blue',
    this.opacityLabel = 'Opacity',
    this.hexLabel = 'sRGB Hex Color #',
    this.savedColors,
    this.onSavedColorsChanged,
    this.savedColorLabel = 'Saved colour',
    this.addColorLabel = 'Add to saved colours',
    this.deleteColorLabel = 'Delete',
    this.onEyedropper,
    this.eyedropperLabel = 'Eyedropper',
  });

  /// The colour shown.
  final Color value;

  /// Called with every change.
  final ValueChanged<Color> onChanged;

  /// Whether the opacity slider is shown; off, the colour is opaque.
  final bool supportsOpacity;

  /// The title centred at the top, usually a [Text]; none when null.
  final Widget? title;

  /// Called by the close button at the top end; no button when null.
  final VoidCallback? onClose;

  /// The close button's screen-reader label.
  final String closeLabel;

  /// The preset grid's segment.
  final String gridLabel;

  /// The spectrum's segment and the square's screen-reader label.
  final String spectrumLabel;

  /// The sliders' segment.
  final String slidersLabel;

  /// The word for hue in the spectrum's screen-reader value.
  final String hueLabel;

  /// The red slider's caption (shown upper case).
  final String redLabel;

  /// The green slider's caption (shown upper case).
  final String greenLabel;

  /// The blue slider's caption (shown upper case).
  final String blueLabel;

  /// The opacity slider's caption (shown upper case).
  final String opacityLabel;

  /// The hex field's label.
  final String hexLabel;

  /// The saved colours beside the current one. Null shares one list between
  /// every picker, saved across launches on iOS and Android. Other platforms
  /// keep it in memory. A fresh installation starts with UIKit's defaults.
  final List<Color>? savedColors;

  /// Called with the new list when the "+" saves the current colour or a
  /// context menu's Delete removes one; with [savedColors], store it and pass it back
  /// to keep the change.
  final ValueChanged<List<Color>>? onSavedColorsChanged;

  /// A saved colour's screen-reader label, before its hex code.
  final String savedColorLabel;

  /// The "+" button's screen-reader label.
  final String addColorLabel;

  /// The saved colours' context-menu item that deletes one.
  final String deleteColorLabel;

  /// Called by the eyedropper at the top start; no eyedropper when null.
  /// `GlassColorPicker` hides its sheet and runs `pickColorFromApp`.
  final VoidCallback? onEyedropper;

  /// The eyedropper's screen-reader label.
  final String eyedropperLabel;

  @override
  State<GlassColorPickerPanel> createState() => _GlassColorPickerPanelState();
}

class _GlassColorPickerPanelState extends State<GlassColorPickerPanel> {
  late HSVColor _hsv = HSVColor.fromColor(widget.value.withValues(alpha: 1));
  late double _alpha = widget.supportsOpacity ? widget.value.a : 1;
  _Page _page = _Page.grid;

  /// The last colour given to [GlassColorPickerPanel.onChanged].
  late Color _emitted = widget.value;

  /// The app's saved colours as last changed here; null uses
  /// [SavedColors.shared].
  late List<Color>? _saved = widget.savedColors;

  Duration get _motion => MediaQuery.disableAnimationsOf(context)
      ? Duration.zero
      : const Duration(milliseconds: 190);
  Color get _color => _hsv.toColor().withValues(alpha: _alpha);

  Color get _opaque => _hsv.toColor();

  // Alpha changes do not affect the 120 preset cells or their selection.
  ColorSwatchGrid? _grid;
  Widget get _presets {
    final selected = _opaque;
    if (_grid?.selected != selected) {
      _grid = ColorSwatchGrid(selected: selected, onSelected: _setOpaque);
    }
    return RepaintBoundary(child: _grid);
  }

  @override
  void initState() {
    super.initState();
    if (_saved == null) unawaited(SavedColors.ensureLoaded());
  }

  @override
  void didUpdateWidget(GlassColorPickerPanel old) {
    super.didUpdateWidget(old);
    if (widget.value != old.value && widget.value != _emitted) {
      _hsv = HSVColor.fromColor(widget.value.withValues(alpha: 1));
      _alpha = widget.supportsOpacity ? widget.value.a : 1;
      _emitted = widget.value;
    }
    if (widget.savedColors != old.savedColors) {
      _saved = widget.savedColors;
      if (_saved == null) unawaited(SavedColors.ensureLoaded());
    }
  }

  void _editSaved(List<Color> Function(List<Color>) update) {
    if (_saved != null) {
      final next = update(_saved!);
      setState(() => _saved = next);
      widget.onSavedColorsChanged?.call(next);
    } else {
      unawaited(
        SavedColors.edit(update).then((next) {
          if (mounted) widget.onSavedColorsChanged?.call(next);
        }),
      );
    }
  }

  // Fit five presets and the add control even at compact phone widths.
  // Extra saved colours keep the package's horizontal scrolling.
  Widget _savedRow(List<Color> saved) => LayoutBuilder(
    builder: (_, bounds) {
      const preferred =
          ColorPickerMetrics.savedPitch * 5 + ColorPickerMetrics.savedSwatch;
      final width = math.max(bounds.maxWidth, preferred);
      return FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.topStart,
        child: SizedBox(
          width: width,
          child: SavedColorsRow(
            colors: saved,
            savedLabel: widget.savedColorLabel,
            addLabel: widget.addColorLabel,
            deleteLabel: widget.deleteColorLabel,
            onPick: (c) => _set(
              hsv: HSVColor.fromColor(c.withValues(alpha: 1)),
              alpha: widget.supportsOpacity ? c.a : null,
            ),
            onAdd: () {
              final color = _color;
              _editSaved((colors) => [...colors, color]);
            },
            onRemove: (i) {
              final color = saved[i];
              _editSaved((colors) {
                // The storage read or another picker may have changed the row since
                // its context menu opened. Remove that colour, never an unrelated index.
                final index = colors.indexOf(color);
                final next = [...colors];
                if (index >= 0) next.removeAt(index);
                return next;
              });
            },
          ),
        ),
      );
    },
  );

  void _set({HSVColor? hsv, double? alpha}) {
    if ((hsv == null || hsv == _hsv) && (alpha == null || alpha == _alpha))
      return;
    setState(() {
      if (hsv != null) _hsv = hsv;
      if (alpha != null) _alpha = alpha;
    });
    _emitted = _color;
    widget.onChanged(_emitted);
  }

  void _setOpaque(Color c) => _set(hsv: HSVColor.fromColor(c));

  void _hexChanged(String text) {
    final parsed = parseHexColor(text);
    if (parsed == null) return;
    _set(
      hsv: HSVColor.fromColor(parsed.withValues(alpha: 1)),
      alpha: widget.supportsOpacity ? parsed.a : null,
    );
  }

  String get _hex =>
      formatHexColor(_color, withAlpha: widget.supportsOpacity).substring(1);

  TextStyle _style(
    BuildContext context,
    double size,
    CupertinoDynamicColor color, {
    FontWeight weight = FontWeight.w400,
  }) => IOSText.inFontOf(
    IOSText.style(
      size,
      weight: weight,
      color: CupertinoDynamicColor.resolve(color, context),
    ),
    DefaultTextStyle.of(context).style,
  );

  Widget _caption(BuildContext context, String text) => SizedBox(
    // The row below is the field's height; the slider sits 1 pt into it.
    height:
        ColorPickerMetrics.captionSlot -
        (ColorPickerMetrics.fieldHeight - ColorPickerMetrics.trackHeight) / 2,
    child: Align(
      alignment: AlignmentDirectional.topStart,
      child: Text(
        text.toUpperCase(),
        maxLines: 1,
        style: _style(
          context,
          ColorPickerMetrics.captionSize,
          GlassColors.secondaryLabel,
          weight: FontWeight.w600,
        ),
      ),
    ),
  );

  /// A slider with its value field after it.
  Widget _sliderRow(Widget slider, Widget field) => SizedBox(
    height: ColorPickerMetrics.fieldHeight,
    child: Row(
      children: [
        Expanded(child: slider),
        const SizedBox(width: ColorPickerMetrics.fieldGap),
        field,
      ],
    ),
  );

  @override
  // No bottom safe area: UIKit's swatch sits over the home indicator's
  // band, 14.67 pt above the floating sheet's bottom edge (measured).
  Widget build(BuildContext context) => MediaQuery.removePadding(
    context: context,
    removeBottom: true,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _header(context),
        SizedBox(
          height: ColorPickerMetrics.pageTop - ColorPickerMetrics.segmentTop,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: ColorPickerMetrics.padding,
            ),
            child: Align(
              alignment: Alignment.topCenter,
              child: SizedBox(
                width: double.infinity,
                child: liquid.GlassSegmentedControl<_Page>(
                  groupValue: _page,
                  onValueChanged: (p) {
                    if (p != _page) setState(() => _page = p);
                  },
                  children: {
                    _Page.grid: Text(widget.gridLabel),
                    _Page.spectrum: Text(widget.spectrumLabel),
                    _Page.sliders: Text(widget.slidersLabel),
                  },
                ),
              ),
            ),
          ),
        ),
        Flexible(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 9),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(26),
                color:
                    MediaQuery.platformBrightnessOf(context) == Brightness.dark
                    ? const Color(0x12ffffff)
                    : const Color(0x37ffffff),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(top: 7),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // The grid sits 1 pt further out than the rest, as UIKit's.
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: ColorPickerMetrics.gridInset - 9,
                      ),
                      // At least the measured page; a wider sheet's grid (UIKit's
                      // cell aspect) is taller, and every page takes its size.
                      child: LayoutBuilder(
                        builder: (_, bounds) {
                          final gridHeight =
                              bounds.maxWidth /
                              ColorPickerMetrics.gridColumns *
                              ColorPickerMetrics.gridRows /
                              ColorPickerMetrics.gridCellAspect;
                          return ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: math.max(
                                gridHeight,
                                ColorPickerMetrics.pageHeight,
                              ),
                            ),
                            child: AnimatedSwitcher(
                              duration: _motion,
                              layoutBuilder: (current, old) => Stack(
                                alignment: Alignment.center,
                                children: [
                                  for (final child in old)
                                    IgnorePointer(child: child),
                                  ?current,
                                ],
                              ),
                              child: KeyedSubtree(
                                key: ValueKey(_page),
                                child: switch (_page) {
                                  _Page.grid => _presets,
                                  _Page.spectrum => _inset(_spectrum()),
                                  _Page.sliders => _inset(_sliders(context)),
                                },
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: ColorPickerMetrics.padding - 9,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (widget.supportsOpacity) ...[
                            const SizedBox(
                              height: ColorPickerMetrics.opacityGap,
                            ),
                            _caption(context, widget.opacityLabel),
                            _sliderRow(
                              _animatedChannel(
                                (shown) => ColorChannelSlider(
                                  value: shown.a,
                                  checkerboard: true,
                                  colors: [
                                    shown.withValues(alpha: 0),
                                    shown.withValues(alpha: 1),
                                  ],
                                  thumbColor: shown,
                                  semanticLabel: widget.opacityLabel,
                                  onChanged: (a) => _set(alpha: a),
                                ),
                              ),
                              ColorValueField(
                                text: '${(_alpha * 100).round()}%',
                                width: ColorPickerMetrics.fieldWidth,
                                semanticLabel: widget.opacityLabel,
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(
                                    RegExp('[0-9%]'),
                                  ),
                                  LengthLimitingTextInputFormatter(4),
                                ],
                                onChanged: (t) {
                                  final v = int.tryParse(t.replaceAll('%', ''));
                                  if (v != null)
                                    _set(alpha: v.clamp(0, 100) / 100);
                                },
                              ),
                            ),
                          ],
                          const SizedBox(
                            height: ColorPickerMetrics.separatorGap,
                          ),
                          Container(
                            height: 1 / 3,
                            color: CupertinoDynamicColor.resolve(
                              GlassColors.colorPickerSeparator,
                              context,
                            ),
                          ),
                          const SizedBox(height: ColorPickerMetrics.swatchGap),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ExcludeSemantics(
                                child: ClipRRect(
                                  key: const ValueKey('current-colour'),
                                  borderRadius: BorderRadius.circular(
                                    ColorPickerMetrics.swatchRadius,
                                  ),
                                  child: CustomPaint(
                                    painter: const CheckerboardPainter(),
                                    child: SizedBox.square(
                                      dimension: ColorPickerMetrics.swatch,
                                      child: AnimatedContainer(
                                        duration: _motion,
                                        color: _color,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(
                                width: ColorPickerMetrics.savedStart,
                              ),
                              Expanded(
                                child: _saved != null
                                    ? _savedRow(_saved!)
                                    : ValueListenableBuilder<List<Color>>(
                                        valueListenable: SavedColors.shared,
                                        builder: (context, saved, _) =>
                                            _savedRow(saved),
                                      ),
                              ),
                            ],
                          ),
                          const SizedBox(
                            height: ColorPickerMetrics.bottomPadding,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );

  /// A page other than the grid, at the sheet's own inset.
  Widget _inset(Widget page) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: ColorPickerMetrics.padding - ColorPickerMetrics.gridInset,
    ),
    child: page,
  );

  Widget _header(BuildContext context) {
    final ink = CupertinoDynamicColor.resolve(GlassColors.label, context);
    Widget action(IconData icon, String label, VoidCallback? tap) =>
        SizedBox.square(
          dimension: 42,
          child: liquid.GlassButton(
            icon: icon,
            semanticLabel: label,
            onPressed: tap,
            size: liquid.GlassButtonSize.large,
          ),
        );
    return liquid.GlassGroup(
      brightness: MediaQuery.platformBrightnessOf(context),
      child: SizedBox(
        height: GlassColorPickerPanel._headerHeight,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(15, 14, 15, 22),
          child: Row(
            children: [
              if (widget.onClose != null)
                action(CupertinoIcons.xmark, widget.closeLabel, widget.onClose),
              Expanded(
                child: Center(
                  child: DefaultTextStyle.merge(
                    style: TextStyle(
                      color: ink,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                    child: widget.title ?? const SizedBox.shrink(),
                  ),
                ),
              ),
              if (widget.onEyedropper != null)
                action(
                  CupertinoIcons.eyedropper,
                  widget.eyedropperLabel,
                  widget.onEyedropper,
                ),
            ],
          ),
        ),
      ),
    );
  }

  // A tap interpolates to its target. Continuous drags already supply
  // intermediate positions and should not restart a 190 ms tween per sample.
  bool _dragging = false;
  Widget _trackPointer(Widget child) => Listener(
    onPointerMove: (_) => _dragging = true,
    onPointerUp: (_) => _dragging = false,
    onPointerCancel: (_) => _dragging = false,
    child: RepaintBoundary(child: child),
  );

  Widget _animatedChannel(Widget Function(Color) builder) => _trackPointer(
    TweenAnimationBuilder<Color?>(
      duration: _dragging ? Duration.zero : _motion,
      curve: Curves.easeOutCubic,
      tween: ColorTween(end: _color),
      builder: (_, shown, _) => builder(shown!),
    ),
  );

  Widget _spectrum() => _trackPointer(
    TweenAnimationBuilder<Offset>(
      duration: _dragging ? Duration.zero : _motion,
      curve: Curves.easeOutCubic,
      tween: Tween(end: spectrumPositionOf(_hsv)),
      builder: (_, pos, _) => SpectrumMap(
        color: spectrumColorAt(pos.dx, pos.dy),
        onChanged: (c) => _set(hsv: c),
        semanticLabel: widget.spectrumLabel,
        hueLabel: widget.hueLabel,
      ),
    ),
  );

  Widget _channel(
    BuildContext context,
    String label,
    int value,
    Color Function(int v) at,
    double Function(Color) channel,
    Color Function(Color, double) gradient,
  ) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _caption(context, label),
      _sliderRow(
        _animatedChannel(
          (shown) => ColorChannelSlider(
            value: channel(shown),
            colors: [gradient(shown, 0), gradient(shown, 1)],
            thumbColor: shown.withValues(alpha: 1),
            semanticLabel: label,
            semanticValue: (v) => '${(v * 255).round()}',
            onChanged: (v) => _setOpaque(at((v * 255).round())),
          ),
        ),
        ColorValueField(
          text: '$value',
          width: ColorPickerMetrics.fieldWidth,
          semanticLabel: label,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(3),
          ],
          onChanged: (t) {
            final v = int.tryParse(t);
            if (v != null) _setOpaque(at(v.clamp(0, 255)));
          },
        ),
      ),
    ],
  );

  Widget _sliders(BuildContext context) {
    final c = _opaque;
    final r = (c.r * 255).round();
    final g = (c.g * 255).round();
    final b = (c.b * 255).round();
    const pitchGap =
        ColorPickerMetrics.channelPitch -
        ColorPickerMetrics.captionSlot -
        (ColorPickerMetrics.fieldHeight + ColorPickerMetrics.trackHeight) / 2;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: ColorPickerMetrics.channelTop),
        _channel(
          context,
          widget.redLabel,
          r,
          (v) => Color.fromARGB(255, v, g, b),
          (c) => c.r,
          (c, v) => c.withValues(red: v, alpha: 1),
        ),
        const SizedBox(height: pitchGap),
        _channel(
          context,
          widget.greenLabel,
          g,
          (v) => Color.fromARGB(255, r, v, b),
          (c) => c.g,
          (c, v) => c.withValues(green: v, alpha: 1),
        ),
        const SizedBox(height: pitchGap),
        _channel(
          context,
          widget.blueLabel,
          b,
          (v) => Color.fromARGB(255, r, g, v),
          (c) => c.b,
          (c, v) => c.withValues(blue: v, alpha: 1),
        ),
        const SizedBox(
          height:
              ColorPickerMetrics.hexTop -
              ColorPickerMetrics.channelTop -
              3 * ColorPickerMetrics.channelPitch +
              pitchGap,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Flexible(
              child: Text(
                widget.hexLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _style(
                  context,
                  ColorPickerMetrics.fieldTextSize,
                  GlassColors.colorPickerHexLabel,
                ),
              ),
            ),
            const SizedBox(width: ColorPickerMetrics.fieldGap),
            ColorValueField(
              text: _hex,
              width: ColorPickerMetrics.hexFieldWidth,
              semanticLabel: widget.hexLabel,
              keyboardType: TextInputType.text,
              textCapitalization: TextCapitalization.characters,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp('[#0-9a-fA-F]')),
                LengthLimitingTextInputFormatter(9),
              ],
              onChanged: _hexChanged,
            ),
          ],
        ),
      ],
    );
  }
}
