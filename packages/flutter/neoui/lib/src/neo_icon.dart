import 'dart:convert' show base64;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

part 'neo_icons.g.dart';

/// The drawing style of a [NeoIconData].
enum NeoIconStyle {
  /// Filled shapes.
  solid,

  /// Outlined shapes.
  regular,
}

/// One vector icon from [NeoIcons]: its name, style and outline.
@immutable
final class NeoIconData {
  const NeoIconData._(
    this.name,
    this.style,
    this.width,
    this.height,
    this._data,
  );

  /// The icon's name, such as `house` or `arrow-right`.
  final String name;

  /// Solid or regular.
  final NeoIconStyle style;

  /// The size of the grid the outline is drawn on.
  final int width, height;

  final String _data;

  static final Map<NeoIconData, ui.Path> _paths = <NeoIconData, ui.Path>{};

  /// The outline on its [width] by [height] grid, built once and shared.
  ui.Path get path => _paths[this] ??= _decode(_data);

  static ui.Path _decode(String data) {
    final bytes = base64.decode(data);
    final view = ByteData.sublistView(bytes);
    final path = ui.Path();
    var i = 0;
    double v() {
      final value = view.getInt16(i, Endian.little) / 10;
      i += 2;
      return value;
    }

    while (i < bytes.length) {
      switch (bytes[i++]) {
        case 0:
          path.moveTo(v(), v());
        case 1:
          path.lineTo(v(), v());
        case 2:
          path.cubicTo(v(), v(), v(), v(), v(), v());
        default:
          path.close();
      }
    }
    return path;
  }

  @override
  String toString() => 'NeoIconData($name, ${style.name})';
}

/// A vector icon from [NeoIcons], sharp at any size.
///
/// The icon fills a [size] by [size] square, centered, as an [Icon] does.
/// Its color and size come from the [IconTheme] when not given. A change
/// of color or size moves smoothly, and a new icon fades in over the old.
class NeoIcon extends StatelessWidget {
  const NeoIcon(
    this.icon, {
    super.key,
    this.size,
    this.color,
    this.semanticLabel,
    this.matchTextDirection = false,
    this.duration = const Duration(milliseconds: 200),
    this.curve = Curves.easeOut,
  });

  final NeoIconData icon;

  /// Side of the square; the [IconTheme]'s size, else 24.
  final double? size;

  /// The [IconTheme]'s color when null.
  final Color? color;

  /// Read by screen readers; the icon is silent without one.
  final String? semanticLabel;

  /// Mirror the icon in right-to-left text.
  final bool matchTextDirection;

  /// How long a change of [icon], [color] or [size] takes.
  final Duration duration;
  final Curve curve;

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    final base = color ?? theme.color ?? const Color(0xff000000);
    final opacity = theme.opacity ?? 1;
    final painted = _AnimatedNeoIcon(
      icon: icon,
      size: size ?? theme.size ?? 24,
      color: opacity == 1
          ? base
          : base.withValues(alpha: base.a * opacity.clamp(0.0, 1.0)),
      mirror:
          matchTextDirection &&
          Directionality.maybeOf(context) == TextDirection.rtl,
      duration: MediaQuery.maybeDisableAnimationsOf(context) == true
          ? Duration.zero
          : duration,
      curve: curve,
    );
    return semanticLabel == null
        ? ExcludeSemantics(child: painted)
        : Semantics(label: semanticLabel, child: painted);
  }
}

class _AnimatedNeoIcon extends StatefulWidget {
  const _AnimatedNeoIcon({
    required this.icon,
    required this.size,
    required this.color,
    required this.mirror,
    required this.duration,
    required this.curve,
  });
  final NeoIconData icon;
  final double size;
  final Color color;
  final bool mirror;
  final Duration duration;
  final Curve curve;

  @override
  State<_AnimatedNeoIcon> createState() => _AnimatedNeoIconState();
}

// The controller and its ticker are made on the first change only, so a
// grid of resting icons holds none.
class _AnimatedNeoIconState extends State<_AnimatedNeoIcon>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  NeoIconData? _from;
  late double _size0 = widget.size;
  late Color _color0 = widget.color;

  double get _t => _controller == null
      ? 1
      : widget.curve.transform(_controller!.value.clamp(0.0, 1.0));

  @override
  void didUpdateWidget(_AnimatedNeoIcon old) {
    super.didUpdateWidget(old);
    if (old.icon == widget.icon &&
        old.size == widget.size &&
        old.color == widget.color) {
      return;
    }
    // Start from what is on screen now, so an interrupted change never
    // jumps.
    final t = _t;
    _size0 = ui.lerpDouble(_size0, old.size, t)!;
    _color0 = Color.lerp(_color0, old.color, t)!;
    if (old.icon != widget.icon) _from = t < .5 ? _from ?? old.icon : old.icon;
    if (widget.duration == Duration.zero) {
      _controller?.value = 1;
      _from = null;
      _size0 = widget.size;
      _color0 = widget.color;
      return;
    }
    final c = _controller ??= AnimationController(vsync: this)
      ..addListener(() => setState(() {}))
      ..addStatusListener((s) {
        if (s == AnimationStatus.completed) _from = null;
      });
    c
      ..duration = widget.duration
      ..forward(from: 0);
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = _t;
    return _NeoIconBox(
      icon: widget.icon,
      from: t < 1 ? _from : null,
      fade: t,
      size: ui.lerpDouble(_size0, widget.size, t)!,
      color: Color.lerp(_color0, widget.color, t)!,
      mirror: widget.mirror,
    );
  }
}

class _NeoIconBox extends LeafRenderObjectWidget {
  const _NeoIconBox({
    required this.icon,
    required this.from,
    required this.fade,
    required this.size,
    required this.color,
    required this.mirror,
  });
  final NeoIconData icon;
  final NeoIconData? from;
  final double fade, size;
  final Color color;
  final bool mirror;

  @override
  _RenderNeoIcon createRenderObject(BuildContext context) =>
      _RenderNeoIcon(icon, from, fade, size, color, mirror);

  @override
  void updateRenderObject(BuildContext context, _RenderNeoIcon render) {
    render
      ..icon = icon
      ..from = from
      ..fade = fade
      ..side = size
      ..color = color
      ..mirror = mirror;
  }
}

class _RenderNeoIcon extends RenderBox {
  _RenderNeoIcon(
    this._icon,
    this._from,
    this._fade,
    this._side,
    this._color,
    this._mirror,
  );

  NeoIconData _icon;
  set icon(NeoIconData v) {
    if (v == _icon) return;
    _icon = v;
    markNeedsPaint();
  }

  NeoIconData? _from;
  set from(NeoIconData? v) {
    if (v == _from) return;
    _from = v;
    markNeedsPaint();
  }

  double _fade;
  set fade(double v) {
    if (v == _fade) return;
    _fade = v;
    if (_from != null) markNeedsPaint();
  }

  double _side;
  set side(double v) {
    if (v == _side) return;
    _side = v;
    markNeedsLayout();
  }

  Color _color;
  set color(Color v) {
    if (v == _color) return;
    _color = v;
    markNeedsPaint();
  }

  bool _mirror;
  set mirror(bool v) {
    if (v == _mirror) return;
    _mirror = v;
    markNeedsPaint();
  }

  final Paint _paint = Paint()..isAntiAlias = true;

  // Not sized by parent: a new side must lay out again under the same
  // constraints.
  @override
  void performLayout() => size = computeDryLayout(constraints);

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      constraints.constrain(Size.square(_side));

  @override
  double computeMinIntrinsicWidth(double height) => _side;
  @override
  double computeMaxIntrinsicWidth(double height) => _side;
  @override
  double computeMinIntrinsicHeight(double width) => _side;
  @override
  double computeMaxIntrinsicHeight(double width) => _side;

  @override
  bool hitTestSelf(Offset position) => true;

  void _draw(Canvas canvas, Offset offset, NeoIconData icon, double alpha) {
    if (alpha <= 0) return;
    final grid = icon.width > icon.height ? icon.width : icon.height;
    final scale = _side / grid;
    canvas
      ..save()
      ..translate(
        offset.dx + (size.width - icon.width * scale) / 2,
        offset.dy + (size.height - icon.height * scale) / 2,
      );
    if (_mirror) {
      canvas
        ..translate(icon.width * scale, 0)
        ..scale(-1, 1);
    }
    canvas.scale(scale);
    _paint.color = _color.withValues(alpha: _color.a * alpha);
    canvas
      ..drawPath(icon.path, _paint)
      ..restore();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_side <= 0 || _color.a == 0) return;
    final from = _from;
    if (from == null) {
      _draw(context.canvas, offset, _icon, 1);
    } else {
      _draw(context.canvas, offset, from, 1 - _fade);
      _draw(context.canvas, offset, _icon, _fade);
    }
  }
}
