import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

/// An icon that stays sharp when the glass under it stretches it unevenly
/// (wider than tall, or the other way), as the search circle does under a
/// finger.
///
/// A font glyph stretched that way is drawn small and then pulled, so its
/// edges turn to steps. This one draws the glyph once at four times the
/// screen's resolution, in white, and tints it while painting: stretched
/// up to that much it stays smooth, and a color change or a fade costs
/// nothing (no redraw of the glyph). Its color and size come from the
/// [IconTheme], as an [Icon]'s do.
class NeoCrispIcon extends LeafRenderObjectWidget {
  const NeoCrispIcon(this.icon, {super.key});

  final IconData icon;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderCrispIcon(
    icon,
    IconTheme.of(context),
    MediaQuery.maybeDevicePixelRatioOf(context) ?? 1,
    Directionality.maybeOf(context) ?? TextDirection.ltr,
  );

  @override
  void updateRenderObject(BuildContext context, _RenderCrispIcon render) {
    render
      ..icon = icon
      ..theme = IconTheme.of(context)
      ..ratio = MediaQuery.maybeDevicePixelRatioOf(context) ?? 1
      ..direction = Directionality.maybeOf(context) ?? TextDirection.ltr;
  }
}

class _RenderCrispIcon extends RenderBox {
  _RenderCrispIcon(this._icon, this._theme, this._ratio, this._direction);

  // How many times finer than the screen the glyph is drawn.
  static const double _oversample = 4;

  // Glyphs already drawn, shared by every icon showing the same one.
  static final Map<(int, String?, String?, int, bool), ui.Image> _cache =
      <(int, String?, String?, int, bool), ui.Image>{};

  IconData _icon;
  set icon(IconData value) {
    if (value == _icon) return;
    _icon = value;
    markNeedsPaint();
  }

  IconThemeData _theme;
  set theme(IconThemeData value) {
    if (value == _theme) return;
    final bool resized = value.size != _theme.size;
    _theme = value;
    resized ? markNeedsLayout() : markNeedsPaint();
  }

  double _ratio;
  set ratio(double value) {
    if (value == _ratio) return;
    _ratio = value;
    markNeedsPaint();
  }

  TextDirection _direction;
  set direction(TextDirection value) {
    if (value == _direction) return;
    _direction = value;
    markNeedsPaint();
  }

  double get _size => _theme.size ?? 24;

  @override
  void performLayout() {
    size = constraints.constrain(Size.square(_size));
  }

  ui.Image _glyph(int pixels, bool flip) {
    final key = (
      _icon.codePoint,
      _icon.fontFamily,
      _icon.fontPackage,
      pixels,
      flip,
    );
    return _cache[key] ??= () {
      final painter = TextPainter(
        textDirection: TextDirection.ltr,
        text: TextSpan(
          text: String.fromCharCode(_icon.codePoint),
          style: TextStyle(
            inherit: false,
            color: const Color(0xFFFFFFFF),
            fontSize: pixels.toDouble(),
            fontFamily: _icon.fontFamily,
            package: _icon.fontPackage,
            fontFamilyFallback: _icon.fontFamilyFallback,
            height: 1,
            leadingDistribution: TextLeadingDistribution.even,
          ),
        ),
      )..layout();
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      if (flip) {
        canvas
          ..translate(pixels.toDouble(), 0)
          ..scale(-1, 1);
      }
      painter.paint(
        canvas,
        Offset((pixels - painter.width) / 2, (pixels - painter.height) / 2),
      );
      painter.dispose();
      return recorder.endRecording().toImageSync(pixels, pixels);
    }();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final Color color = _theme.color ?? const Color(0xFF000000);
    final double opacity = (_theme.opacity ?? 1) * color.a;
    if (opacity <= 0) return;
    final int pixels = math.max(1, (_size * _ratio * _oversample).ceil());
    final bool flip =
        _icon.matchTextDirection && _direction == TextDirection.rtl;
    final ui.Image image = _glyph(pixels, flip);
    final Rect dst = Alignment.center.inscribe(
      Size.square(_size),
      offset & size,
    );
    context.canvas.drawImageRect(
      image,
      Offset.zero & Size(pixels.toDouble(), pixels.toDouble()),
      dst,
      Paint()
        ..filterQuality = FilterQuality.medium
        ..isAntiAlias = true
        ..colorFilter = ColorFilter.mode(
          color.withValues(alpha: opacity),
          BlendMode.srcIn,
        ),
    );
  }
}
