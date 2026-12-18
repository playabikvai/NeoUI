import 'package:liquidum/liquidum.dart' as liquid;
import 'package:material_ui/material_ui.dart';

import 'accessibility.dart';
import 'style.dart';

/// NeoUI's glass behind [child], as Liquidum's [liquid.Glass]: a capsule
/// unless [radius] is set, tinted with the [NeoTheme]'s glass color. Under
/// reduced transparency (or with the theme's glass off) it is a frosted,
/// nearly opaque surface of the same shape instead.
///
/// [visible] materializes and dematerializes the glass (Liquidum's own
/// half-second motion); the frosted surface fades with it.
class NeoGlassSurface extends StatelessWidget {
  const NeoGlassSurface({
    super.key,
    this.radius,
    this.visible = true,
    this.interactive = false,
    this.clear = false,
    required this.child,
  });

  final double? radius;
  final bool visible;
  final bool interactive;
  final bool clear;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (NeoAccessibility.of(context).reduceTransparency) {
      final double r = radius ?? 999;
      return TweenAnimationBuilder<double>(
        tween: Tween(end: visible ? 1 : 0),
        duration: NeoAccessibility.of(context)
            .motion(liquid.Glass.materializeDuration),
        curve: Curves.easeInOut,
        builder: (context, v, content) {
          final Color frosted = neoFrosted(context);
          return DecoratedBox(
            decoration: BoxDecoration(
              color: frosted.withValues(alpha: frosted.a * v),
              borderRadius: BorderRadius.circular(r),
              boxShadow: [
                BoxShadow(
                  color: Color.fromRGBO(0, 0, 0, .12 * v),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: content,
          );
        },
        child: child,
      );
    }
    return liquid.Glass(
      radius: radius,
      style: clear ? liquid.GlassStyle.clear : liquid.GlassStyle.regular,
      tint: NeoTheme.of(context).colors.glass,
      visible: visible,
      interactive: interactive,
      child: child,
    );
  }
}
