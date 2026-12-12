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
    final path = Path();
    final blend = spacing == 0 ? 0.0 : (1 - gap / spacing).clamp(0.0, 1.0);
    for (var i = 0; i < count; i++) {
      final x = i * (w + gap);
      path.addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, 0, w, 2 * h),
          Radius.circular(h),
        ),
      );
    }
    var outline = path;
    if (blend > 0) {
      for (var i = 1; i < count; i++) {
        final mid = i * (w + gap) - gap / 2;
        final span = h * .82 + gap / 2;
        final neck = h * .78 * blend;
        final bridge = Path()
          ..moveTo(mid - span, h - h * .97)
          ..cubicTo(
            mid - span * .47,
            h - h * .97,
            mid - span * .49,
            h - neck,
            mid,
            h - neck,
          )
          ..cubicTo(
            mid + span * .49,
            h - neck,
            mid + span * .47,
            h - h * .97,
            mid + span,
            h - h * .97,
          )
          ..lineTo(mid + span, h + h * .97)
          ..cubicTo(
            mid + span * .47,
            h + h * .97,
            mid + span * .49,
            h + neck,
            mid,
            h + neck,
          )
          ..cubicTo(
            mid - span * .49,
            h + neck,
            mid - span * .47,
            h + h * .97,
            mid - span,
            h + h * .97,
          )
          ..close();
        outline = Path.combine(PathOperation.union, outline, bridge);
      }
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
      old.gap != gap || old.count != count || old.spacing != spacing;
}
