// Reuse adaptive_liquid_glass 0.8.0's shader and fitted parameters without
// sampling the scrolling screen. Only for uniform gallery backgrounds.
// ignore_for_file: implementation_imports
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:adaptive_liquid_glass/src/core/glass_constants.dart';
import 'package:adaptive_liquid_glass/src/core/glass_variant.dart';
import 'package:adaptive_liquid_glass/src/shader/glass_program.dart';
import 'package:adaptive_liquid_glass/src/shader/glass_shape_uniform.dart';
import 'package:adaptive_liquid_glass/src/shader/glass_frame_uniforms.dart';

class LocalGlass extends StatefulWidget {
  const LocalGlass({
    super.key,
    required this.clear,
    required this.backing,
    required this.brightness,
    required this.child,
  });
  final bool clear;
  final Color backing;
  final Brightness brightness;
  final Widget child;
  @override
  State<LocalGlass> createState() => _LocalGlassState();
}

class _LocalGlassState extends State<LocalGlass> {
  ui.Image? sample;
  ui.FragmentShader? shader;
  void _prepare() {
    final program = GlassProgram.instance.program.value;
    if (program == null || !ui.ImageFilter.isShaderFilterSupported) return;
    final recorder = ui.PictureRecorder();
    Canvas(recorder).drawColor(widget.backing, BlendMode.src);
    final picture = recorder.endRecording();
    final next = picture.toImageSync(1, 1);
    picture.dispose();
    shader ??= program.fragmentShader();
    shader!.setImageSampler(0, next);
    sample?.dispose();
    sample = next;
  }

  @override
  void initState() {
    super.initState();
    _prepare();
  }

  @override
  void didUpdateWidget(LocalGlass old) {
    super.didUpdateWidget(old);
    if (old.backing != widget.backing || shader == null) _prepare();
  }

  @override
  void dispose() {
    shader?.dispose();
    sample?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      painter: _Capsule(shader, sample, widget.clear, widget.brightness),
      child: widget.child,
    ),
  );
}

class _Capsule extends CustomPainter {
  const _Capsule(this.shader, this.sample, this.clear, this.brightness);
  final ui.FragmentShader? shader;
  final ui.Image? sample;
  final bool clear;
  final Brightness brightness;
  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rect = Offset.zero & size;
    final program = shader;
    if (program == null) {
      final shape = RRect.fromRectAndRadius(
        rect,
        Radius.circular(size.height / 2),
      );
      canvas.drawRRect(shape, Paint()..color = const Color(0x25ffffff));
      canvas.drawRRect(
        shape,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = .7
          ..color = const Color(0x60ffffff),
      );
      return;
    }
    // A Paint shader uses local logical coordinates even under scale/scroll.
    final data = packGlassUniforms(
      GlassFrameUniforms(
        shapes: [
          GlassShapeUniform(
            rect: rect,
            radius: size.height / 2,
            cornerExponent: 2,
            variant: clear ? GlassVariant.clear : GlassVariant.regular,
          ),
        ],
        devicePixelRatio: 1,
        lightAngle: -2.35619449,
        smoothing: 0,
        brightness: brightness,
        constants: GlassConstants.standard,
      ),
    );
    program
      ..setFloat(0, size.width)
      ..setFloat(1, size.height);
    for (var i = 0; i < data.length; i++) {
      program.setFloat(kFirstUserFloat + i, data[i]);
    }
    // The package filter also paints its input outside the lens.
    // Bound that input to the capsule on non-white page backgrounds.
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(size.height / 2)),
      Paint()..shader = program,
    );
  }

  @override
  bool shouldRepaint(_Capsule old) =>
      old.sample != sample ||
      old.brightness != brightness ||
      old.clear != clear;
}
