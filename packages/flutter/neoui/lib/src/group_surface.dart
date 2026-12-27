import 'package:flutter/widgets.dart';

/// The shared rim is stroked only once, including during separation.
class GroupSurface extends CustomPainter {
  GroupSurface(
    this.count,
    this.gap,
    this.spacing, [
    this.scales = const [],
    this.rtl = false,
  ]) : super(repaint: Listenable.merge(scales));
  final List<ValueNotifier<double>> scales;
  final bool rtl;
  final int count;
  final double gap, spacing;
  @override
  void paint(Canvas canvas, Size size) {
    final w = (size.width - gap * (count - 1)) / count;
    final h = size.height / 2;
    double growth(int i) =>
        scales.isEmpty ? 0 : h * (scales[rtl ? count - 1 - i : i].value - 1);
    final outline = Path();
    final blend = spacing == 0 ? 0.0 : (1 - gap / spacing).clamp(0.0, 1.0);
    // One contour avoids unstable boolean intersections at near-tangent rims.
    if (blend == 0 || count == 1) {
      for (var i = 0; i < count; i++) {
        outline.addRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(i * (w + gap), 0, w, 2 * h).inflate(growth(i)),
            Radius.circular(h + growth(i)),
          ),
        );
      }
    } else {
      final waist = h * (1 - .78 * blend);
      void edge(double start, double sign) {
        double x(double d) => start + sign * d;
        double y(double d) => h + sign * (d - h);
        double grow(int i) => growth(sign > 0 ? i : count - 1 - i);
        for (var i = 1; i < count; i++) {
          final m = i * (w + gap) - gap / 2;
          final r = h + gap / 2;
          outline
            ..lineTo(x(m - r), y(-grow(i - 1)))
            ..cubicTo(
              x(m - r * .44),
              y(-grow(i - 1)),
              x(m - r * .36),
              y(waist),
              x(m),
              y(waist),
            )
            ..cubicTo(
              x(m + r * .36),
              y(waist),
              x(m + r * .44),
              y(-grow(i)),
              x(m + r),
              y(-grow(i)),
            );
        }
        outline
          ..lineTo(x(size.width - h), y(-grow(count - 1)))
          ..arcToPoint(
            Offset(x(size.width - h), y(2 * h + grow(count - 1))),
            radius: Radius.circular(h + grow(count - 1)),
          );
      }

      outline.moveTo(h, -growth(0));
      edge(0, 1);
      edge(size.width, -1);
      outline.close();
    }
    final rect = Offset.zero & size;
    canvas.drawPath(
      outline,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xbaffffff), Color(0x99ffffff), Color(0xacffffff)],
        ).createShader(rect),
    );
    canvas.drawPath(
      outline,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = .65
        ..color = const Color(0x86ffffff),
    );
  }

  @override
  bool shouldRepaint(GroupSurface old) =>
      old.rtl != rtl ||
      old.scales != scales ||
      old.gap != gap ||
      old.count != count ||
      old.spacing != spacing;
}
