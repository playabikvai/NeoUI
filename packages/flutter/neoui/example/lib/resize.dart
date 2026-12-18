import 'package:material_ui/material_ui.dart';

/// Animates its child's size changes, as AnimatedSize; with reduced motion
/// it takes the new size at once (an AnimatedSize with no duration asserts
/// as it lays out: "RenderAnimatedSize was mutated in its own
/// performLayout").
class GalleryResize extends StatelessWidget {
  const GalleryResize({
    super.key,
    required this.duration,
    required this.child,
    this.curve = Curves.linear,
    this.alignment = Alignment.center,
  });
  final Duration duration;
  final Curve curve;
  final AlignmentGeometry alignment;
  final Widget child;

  @override
  Widget build(BuildContext context) => MediaQuery.disableAnimationsOf(context)
      ? Align(alignment: alignment, heightFactor: 1, child: child)
      : AnimatedSize(
          duration: duration,
          curve: curve,
          alignment: alignment,
          child: child,
        );
}
