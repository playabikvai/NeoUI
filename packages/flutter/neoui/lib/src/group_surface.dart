import 'package:flutter/widgets.dart';

/// The shared rim is stroked only once, including during separation.
class GroupSurface extends CustomPainter {
  const GroupSurface(this.count, this.gap, this.spacing);
  final int count;
  final double gap, spacing;
  @override
  void paint(Canvas canvas, Size size) {
    final w = (size.width - gap * (count - 1)) / count;
    final h = size.height / 2;
    final outline = Path();
    final blend = spacing == 0 ? 0.0 : (1 - gap / spacing).clamp(0.0, 1.0);
    // One contour avoids unstable boolean intersections at near-tangent rims.
    if (blend == 0 || count == 1) {
      for (var i = 0; i < count; i++) {
        outline.addRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(i * (w + gap), 0, w, 2 * h),
            Radius.circular(h),
          ),
        );
      }
    } else {
      final waist = h * (1 - .95 * Curves.easeOut.transform(blend));
      void edge(double start, double sign) {
        double x(double d) => start + sign * d;
        double y(double d) => h + sign * (d - h);
        for (var i = 1; i < count; i++) {
          final m = i * (w + gap) - gap / 2;
          final r = h + gap / 2;
          // At detachment each shoulder tends to a quarter circle, leaving
          // only a hairline bridge instead of abruptly cutting two wedges.
          final d = gap / 2 * (1 - blend);
          final shoulder = waist * (1 - .18 * blend);
          final tangent = .5523 * h;
          outline
            ..lineTo(x(m - r), y(0))
            ..cubicTo(
              x(m - r + tangent),
              y(0),
              x(m - d - h * .2 * blend),
              y(shoulder * (.45 + .55 * blend)),
              x(m - d),
              y(shoulder),
            )
            ..quadraticBezierTo(x(m - d * .65), y(waist), x(m), y(waist))
            ..quadraticBezierTo(x(m + d * .65), y(waist), x(m + d), y(shoulder))
            ..cubicTo(
              x(m + d + h * .2 * blend),
              y(shoulder * (.45 + .55 * blend)),
              x(m + r - tangent),
              y(0),
              x(m + r),
              y(0),
            );
        }
        outline
          ..lineTo(x(size.width - h), y(0))
          ..arcToPoint(
            Offset(x(size.width - h), y(2 * h)),
            radius: Radius.circular(h),
          );
      }

      outline.moveTo(h, 0);
      edge(0, 1);
      edge(size.width, -1);
      outline.close();
    }
    final rect = Offset.zero & size;
    canvas.drawShadow(outline, const Color(0x55071424), 3, true);
    canvas.drawPath(
      outline,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x96ffffff), Color(0x82ffffff), Color(0x78ffffff)],
        ).createShader(rect),
    );
    canvas.drawPath(
      outline,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = .65
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xc0ffffff), Color(0x26ffffff), Color(0x85ffffff)],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(GroupSurface old) =>
      old.gap != gap || old.count != count || old.spacing != spacing;
}
