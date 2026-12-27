import 'src/engine/liquidum.dart' as liquid;

import 'src/stepper.dart';
import 'src/style.dart';
import 'src/presentations.dart';
export 'src/presentations.dart' show NeoColorBackdrop;
export 'src/style.dart';
export 'src/tabs.dart';
export 'src/crisp_icon.dart';
export 'src/neo_icon.dart';
export 'src/dialogs.dart';
export 'src/search_bar.dart';
export 'src/menus.dart' hide neoMenuItems;
export 'src/sheets.dart';
export 'src/date_picker.dart';
export 'src/scroll_edge.dart';
export 'src/toolbar.dart';
export 'src/navigation_bar.dart';
export 'src/accessibility.dart' show NeoAccessibility, NeoAccessibilityData;
export 'src/toast.dart';
export 'src/progress.dart';
export 'src/gauge.dart';
export 'src/page_control.dart';
export 'src/floating_island.dart';
export 'src/side_navigation.dart';
export 'src/tab_native.dart';

import 'src/button_motion.dart';

import 'package:flutter/foundation.dart'
    show
        defaultTargetPlatform,
        TargetPlatform,
        LicenseEntryWithLineBreaks,
        LicenseRegistry;

import 'src/segments.dart';
import "src/glass_toggle.dart";
import "src/glass_slider.dart";

import 'package:cupertino_native_better/cupertino_native_better.dart' as cn;
// CN uses Flutter's original Material types for its Android controls.
// ignore: deprecated_member_use
import 'package:flutter/material.dart' as legacy;
import 'package:adaptive_liquid_glass/adaptive_liquid_glass.dart' as glass;
import 'package:material_ui/material_ui.dart';

/// Call before runApp to warm the Android glass shaders.
abstract final class NeoCore {
  static Future<void> initialize() async {
    WidgetsFlutterBinding.ensureInitialized();
    // NeoIcon's outlines are Font Awesome Free icons (CC BY 4.0); credit
    // them on the app's license page.
    LicenseRegistry.addLicense(
      () => Stream.value(
        const LicenseEntryWithLineBreaks(
          ['NeoIcon (Font Awesome Free)'],
          'Font Awesome Free 6.7.2 icons by Fonticons, Inc. '
          '(https://fontawesome.com), licensed under CC BY 4.0 '
          '(https://fontawesome.com/license/free). Solid and regular '
          'styles only; no brand icons.',
        ),
      ),
    );
    // The glass engine is adapted from Liquidum (MIT); keep its notice.
    LicenseRegistry.addLicense(
      () => Stream.value(
        const LicenseEntryWithLineBreaks(
          ['NeoUI glass engine (Liquidum)'],
          'Adapted from Liquidum 1.1.0 '
          '(https://github.com/mohamedalsamrai/liquidum).\n\n'
          'MIT License\n\n'
          'Copyright (c) 2026 Mohammed AL-Samarraie\n\n'
          'Permission is hereby granted, free of charge, to any person '
          'obtaining a copy of this software and associated documentation '
          'files (the "Software"), to deal in the Software without '
          'restriction, including without limitation the rights to use, '
          'copy, modify, merge, publish, distribute, sublicense, and/or sell '
          'copies of the Software, and to permit persons to whom the '
          'Software is furnished to do so, subject to the following '
          'conditions:\n\n'
          'The above copyright notice and this permission notice shall be '
          'included in all copies or substantial portions of the Software.'
          '\n\n'
          'THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, '
          'EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF '
          'MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND '
          'NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT '
          'HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, '
          'WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, '
          'OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER '
          'DEALINGS IN THE SOFTWARE.',
        ),
      ),
    );
    await Future.wait([
      glass.AdaptiveLiquidGlass.initialize(supportLiquidGlassOnAndroid: true),
      liquid.Glass.precache(),
      liquid.GlassTabBar.precache(),
    ]);
  }
}

class NeoGlassContainer extends StatelessWidget {
  const NeoGlassContainer({
    super.key,
    required this.child,
    this.radius = 20,
    this.padding = EdgeInsets.zero,
  }) : assert(radius >= 0);
  final Widget child;
  final double radius;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => glass.LiquidGlass(
    shape: glass.GlassShape.rect(radius),
    padding: padding,
    child: child,
  );
}

class NeoGlassCard extends StatelessWidget {
  const NeoGlassCard({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => NeoGlassContainer(
    radius: 28,
    padding: const EdgeInsets.all(24),
    child: child,
  );
}

enum NeoButtonStyle {
  plain,
  gray,
  tinted,
  bordered,
  borderedProminent,
  filled,
  glass,
  prominentGlass,
  clearGlass,
}

enum NeoButtonSize { mini, small, regular, large, extraLarge }

/// Sizing and contrast preferences for a button showcase.
class NeoButtonSurface extends InheritedWidget {
  const NeoButtonSurface({
    super.key,
    required super.child,
    this.lightGlass = false,
    this.overGradient = false,
  });
  final bool lightGlass, overGradient;
  @override
  bool updateShouldNotify(NeoButtonSurface old) =>
      old.lightGlass != lightGlass || old.overGradient != overGradient;
}

const _heights = [28.0, 32.0, 38.0, 46.0, 54.0];

class _ButtonResize extends StatelessWidget {
  const _ButtonResize({required this.size, required this.child});
  final NeoButtonSize size;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final target = _heights[size.index];
    return TweenAnimationBuilder<double>(
      tween: Tween(end: target),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 240),
      curve: Curves.easeInOutCubic,
      child: child,
      builder: (_, height, button) {
        final factor = height / target;
        return Align(
          widthFactor: factor,
          heightFactor: factor,
          child: Transform.scale(scale: factor, child: button),
        );
      },
    );
  }
}

class NeoButton extends StatelessWidget {
  const NeoButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.leading,
    this.style = NeoButtonStyle.glass,
    this.size = NeoButtonSize.regular,
    this.tint,
    this.foregroundColor,
  }) : assert(
         leading == null ||
             (style == NeoButtonStyle.prominentGlass && icon == null),
       ),
       _only = false;
  const NeoButton.icon({
    super.key,
    required IconData this.icon,
    required this.label,
    required this.onPressed,
    this.style = NeoButtonStyle.glass,
    this.size = NeoButtonSize.regular,
    this.tint,
    this.foregroundColor,
  }) : leading = null,
       _only = true;

  final String label;
  final IconData? icon;
  final Widget? leading;
  final bool _only;
  final VoidCallback? onPressed;
  final NeoButtonStyle style;
  final NeoButtonSize size;
  final Color? tint, foregroundColor;

  @override
  Widget build(BuildContext context) {
    final liveGlass =
        !_apple &&
        _glass(context) &&
        (style == NeoButtonStyle.glass ||
            style == NeoButtonStyle.clearGlass ||
            style == NeoButtonStyle.prominentGlass);
    final surface = _surface(context);
    return ButtonMotion(
      label: label,
      activate: onPressed,
      plain: style == NeoButtonStyle.plain,

      child: _only
          ? surface
          : _ButtonResize(
              size: size,
              child: liveGlass
                  ? surface
                  : AnimatedSwitcher(
                      duration: MediaQuery.disableAnimationsOf(context)
                          ? Duration.zero
                          : const Duration(milliseconds: 180),
                      child: KeyedSubtree(
                        key: ValueKey((onPressed != null, _glass(context))),
                        child: onPressed != null
                            ? surface
                            : ColorFiltered(
                                colorFilter: const ColorFilter.matrix([
                                  .2126,
                                  .7152,
                                  .0722,
                                  0,
                                  0,
                                  .2126,
                                  .7152,
                                  .0722,
                                  0,
                                  0,
                                  .2126,
                                  .7152,
                                  .0722,
                                  0,
                                  0,
                                  0,
                                  0,
                                  0,
                                  1,
                                  0,
                                ]),
                                child: surface,
                              ),
                      ),
                    ),
            ),
    );
  }

  Widget _surface(BuildContext context) {
    final enabled = onPressed != null;
    final theme = NeoTheme.of(context);
    final accent = tint ?? theme.colors.accentFor(Theme.of(context).brightness);
    final height = _heights[size.index];
    final joined =
        context.findAncestorWidgetOfExactType<NeoGlassButtonGroup>() != null;
    final native =
        defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS;
    if (native && leading == null) {
      final config = cn.CNButtonConfig(
        style: cn.CNButtonStyle.values.byName(style.name),
        shrinkWrap: true,
        minHeight: height,
        labelColor: foregroundColor,
      );
      return _only
          ? cn.CNButton.icon(
              config: config,
              customIcon: icon,
              semanticLabel: label,
              enabled: enabled,
              tint: tint,
              onPressed: onPressed,
            )
          : cn.CNButton(
              config: config,
              label: label,
              customIcon: icon,
              enabled: enabled,
              tint: tint,
              onPressed: onPressed,
            );
    }
    if (style == NeoButtonStyle.plain && !_only && icon == null) {
      return Container(
        height: height,
        alignment: null,
        padding: EdgeInsets.symmetric(horizontal: height * .32),
        child: Center(
          widthFactor: 1,
          child: Text(
            label,
            style: theme.fonts.apply(
              TextStyle(
                fontSize: height * .43,
                color:
                    (foregroundColor ??
                            tint ??
                            Theme.of(context).colorScheme.onSurface)
                        .withValues(alpha: enabled ? 1 : .42),
              ),
            ),
          ),
        ),
      );
    }
    final clear = style == NeoButtonStyle.clearGlass;
    final prominent = style == NeoButtonStyle.prominentGlass;
    final surface = context
        .dependOnInheritedWidgetOfExactType<NeoButtonSurface>();

    final fixedGlass = surface?.lightGlass ?? false;
    final wideProminent =
        prominent && !_only && (fixedGlass || leading != null);

    if (_glass(context) &&
        (clear || prominent || style == NeoButtonStyle.glass)) {
      final fg =
          foregroundColor ??
          (prominent
              ? Colors.white
              : tint ??
                    (joined
                        ? Colors.black
                        : Theme.of(context).colorScheme.onSurface));
      final content = Container(
        height: height,
        width: wideProminent
            ? height * 6.65
            : _only
            ? (joined ? height * 1.26 : height)
            : null,
        padding: EdgeInsets.symmetric(horizontal: _only ? 0 : height * .4),
        alignment: _only ? Alignment.center : null,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (leading != null) ...[
              SizedBox.square(dimension: height * .4, child: leading),
              SizedBox(width: height * .22),
            ],
            if (icon != null)
              if (clear && _only && fixedGlass)
                AnimatedSwitcher(
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 190),
                  switchInCurve: Curves.easeInOut,
                  switchOutCurve: Curves.easeInOut,
                  child: Icon(
                    icon,
                    key: ValueKey(icon),
                    color: fg,
                    size: height * .51,
                  ),
                )
              else
                Icon(icon, color: fg, size: height * .51),
            if (icon != null && !_only) const SizedBox(width: 7),
            if (!_only)
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: theme.fonts.apply(
                    TextStyle(
                      fontSize: height * (wideProminent ? .33 : .4),
                      color: fg,
                      fontWeight: wideProminent
                          ? FontWeight.w400
                          : FontWeight.w600,
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
      // Keep one shader and one group alive across enabled-state changes.
      // Only fade the foreground. Liquidum supplies the disabled material.
      final button = liquid.GlassButton(
        label: label,
        content: AnimatedOpacity(
          opacity: enabled ? 1 : .42,
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 180),
          child: content,
        ),
        onPressed: onPressed,
        style: clear ? liquid.GlassStyle.clear : liquid.GlassStyle.regular,
        prominent: prominent,
        tint: accent,
      );
      return joined
          ? button
          : liquid.GlassGroup(
              brightness: foregroundColor == Colors.white
                  ? Brightness.dark
                  : Theme.of(context).brightness,
              child: button,
            );
    }
    final kind = switch (style) {
      NeoButtonStyle.plain => glass.GlassButtonStyle.plain,
      NeoButtonStyle.gray ||
      NeoButtonStyle.tinted ||
      NeoButtonStyle.bordered => glass.GlassButtonStyle.bordered,
      NeoButtonStyle.filled || NeoButtonStyle.borderedProminent =>
        glass.GlassButtonStyle.borderedProminent,
      NeoButtonStyle.prominentGlass => glass.GlassButtonStyle.glassProminent,
      _ => glass.GlassButtonStyle.glass,
    };
    final color = style == NeoButtonStyle.gray ? null : accent;
    final fg =
        foregroundColor ??
        (style == NeoButtonStyle.gray
            ? Theme.of(context).colorScheme.onSurface
            : style == NeoButtonStyle.plain
            ? tint
            : null);
    final scale = glass.GlassControlSize.values.byName(size.name);
    final button = icon == null
        ? glass.GlassButton(
            onPressed: onPressed,
            style: kind,
            tint: color,
            foregroundColor: fg,
            size: scale,
            child: Text(label),
          )
        : glass.GlassButton.icon(
            icon: icon!,
            label: _only ? null : Text(label),
            semanticLabel: _only ? label : null,
            onPressed: onPressed,
            style: kind,
            tint: color,
            foregroundColor: fg,
            size: scale,
          );
    if (style == NeoButtonStyle.bordered ||
        style == NeoButtonStyle.borderedProminent) {
      return DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: ShapeDecoration(
          shape: StadiumBorder(
            side: BorderSide(
              width: 1,
              color: accent.withValues(alpha: enabled ? .6 : .2),
            ),
          ),
        ),
        child: button,
      );
    }
    return button;
  }
}

/// Adjacent glass buttons blend within the group's spacing threshold.
class NeoGlassButtonGroup extends StatelessWidget {
  const NeoGlassButtonGroup({
    super.key,
    required this.children,
    this.spacing = 12,
    this.gap = 4,
  }) : assert(spacing >= 0 && gap >= 0);
  final List<NeoButton> children;
  final double spacing, gap;
  @override
  Widget build(BuildContext context) {
    final row = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: gap,
      children: children,
    );
    return _glass(context)
        ? liquid.GlassGroup(
            brightness: Brightness.light,
            spacing: spacing,
            child: row,
          )
        : row;
  }
}

/// Cross-fades a control between its glass and its plain look when the
/// nearest [NeoTheme] turns glass on or off. Each side keeps the mode it was
/// built in while it fades.
class _GlassModeFade extends StatelessWidget {
  const _GlassModeFade({required this.builder});
  final WidgetBuilder builder;
  @override
  Widget build(BuildContext context) {
    final enabled = _glass(context);
    return AnimatedSwitcher(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 200),
      child: NeoTheme(
        key: ValueKey(enabled),
        glassEnabled: enabled,
        child: Builder(builder: builder),
      ),
    );
  }
}

bool _glass(BuildContext context) =>
    glass.LiquidGlassTheme.of(context).supportLiquidGlassOnAndroid;

// Glass off on iOS and macOS: the system's own controls. Elsewhere the
// controls stay NeoUI's, which draw without glass themselves (see
// NeoTheme.glassEnabled): this bridge is never used on Android.
// The legacy controls cannot see material_ui's Material or Theme.
Widget _bridge(BuildContext context, Widget child) => legacy.Theme(
  data: legacy.ThemeData(
    brightness: Theme.of(context).brightness,
    colorSchemeSeed: NeoTheme.of(context).colors
        .accentFor(Theme.of(context).brightness),
  ),
  child: legacy.Material(type: legacy.MaterialType.transparency, child: child),
);

class NeoSwitch extends StatelessWidget {
  static Widget controlled({
    Key? key,
    required NeoSwitchController controller,
    String? semanticLabel,
  }) => ListenableBuilder(
    key: key,
    listenable: controller,
    builder: (_, _) => NeoSwitch(
      value: controller.value,
      semanticLabel: semanticLabel,
      onChanged: controller.enabled ? controller.setValue : null,
    ),
  );

  const NeoSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.onSettled,
    this.semanticLabel,
  });
  final ValueChanged<bool>? onSettled;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => _GlassModeFade(
    builder: (context) => _glass(context) || !_apple
        ? Semantics(
            label: semanticLabel,
            child: GlassToggle(
              onSettled: onSettled,
              value: value,
              onChanged: onChanged,
            ),
          )
        : _bridge(
            context,
            cn.CNSwitch(
              value: value,
              semanticLabel: semanticLabel,
              enabled: onChanged != null,
              onChanged: (v) => onChanged?.call(v),
            ),
          ),
  );
}

class NeoSlider extends StatelessWidget {
  static Widget controlled({
    Key? key,
    required NeoSliderController controller,
    String? semanticLabel,
    int? divisions,
  }) => ListenableBuilder(
    key: key,
    listenable: controller,
    builder: (_, _) => NeoSlider(
      value: controller.value,
      min: controller.min,
      divisions: divisions,
      max: controller.max,
      semanticLabel: semanticLabel,
      onChanged: controller.enabled ? controller.setValue : null,
    ),
  );

  const NeoSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.semanticLabel,
    this.divisions,
    this.restoring = false,
    this.color,
  }) : assert(divisions == null || divisions > 0),
       assert(min < max),
       assert(value >= min && value <= max);

  /// The filled part of the track; NeoUI's amber when null.
  final Color? color;
  final bool restoring;
  final int? divisions;
  final double value;
  final double min;
  final double max;
  final String? semanticLabel;
  final ValueChanged<double>? onChanged;

  @override
  Widget build(BuildContext context) => _GlassModeFade(
    builder: (context) => _glass(context) || !_apple
        ? Semantics(
            label: semanticLabel,
            child: GlassSlider(
              restoring: restoring,
              divisions: divisions,
              tint: color ?? const Color(0xffffbf00),
              min: min,
              max: max,
              value: value,
              onChanged: onChanged,
            ),
          )
        : _bridge(
            context,
            cn.CNSlider(
              step: divisions == null ? null : (max - min) / divisions!,
              min: min,
              max: max,
              value: value,
              semanticLabel: semanticLabel,
              enabled: onChanged != null,
              onChanged: (v) => onChanged?.call(v),
            ),
          ),
  );
}

class NeoSegmentedControl extends StatelessWidget {
  const NeoSegmentedControl({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onChanged,
  });
  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    assert(
      labels.length >= 2 && selectedIndex >= 0 && selectedIndex < labels.length,
    );
    final fonts = NeoTheme.of(context).fonts;
    return _GlassModeFade(
      builder: (context) => DefaultTextStyle.merge(
        style: TextStyle(
          fontFamily: fonts.family,
          fontFamilyFallback: fonts.fallback,
        ),
        child: _segments(context),
      ),
    );
  }

  Widget _segments(BuildContext context) {
    if (_glass(context) || !_apple) {
      return GlassSegmentedControl<int>(
        segments: [
          for (var i = 0; i < labels.length; i++)
            glass.GlassSegment(value: i, label: Text(labels[i])),
        ],
        selected: selectedIndex,
        onChanged: onChanged,
      );
    }
    return _bridge(
      context,
      cn.CNSegmentedControl(
        labels: labels,
        selectedIndex: selectedIndex,
        onValueChanged: onChanged,
      ),
    );
  }
}

class NeoSliderController extends ChangeNotifier {
  NeoSliderController({double value = 0, double min = 0, double max = 1})
    : _min = min,
      _max = max,
      _value = value {
    if (!min.isFinite ||
        !max.isFinite ||
        min >= max ||
        !value.isFinite ||
        value < min ||
        value > max)
      throw ArgumentError('Invalid slider range or value');
  }
  double _min, _max, _value;
  bool _enabled = true;
  double get min => _min;
  double get max => _max;
  double get value => _value;
  bool get enabled => _enabled;
  void setEnabled(bool next) {
    if (next == _enabled) return;
    _enabled = next;
    notifyListeners();
  }

  void setValue(double next) {
    if (!next.isFinite) throw ArgumentError.value(next);
    final v = next.clamp(min, max);
    if (v == value) return;
    _value = v;
    notifyListeners();
  }

  void setRange({required double min, required double max}) {
    if (!min.isFinite || !max.isFinite || min >= max)
      throw ArgumentError('Invalid range');
    _min = min;
    _max = max;
    _value = value.clamp(min, max);
    notifyListeners();
  }
}

class NeoSwitchController extends ChangeNotifier {
  NeoSwitchController({bool value = false}) : _value = value;
  bool _value, _enabled = true;
  bool get value => _value;
  bool get enabled => _enabled;
  void setValue(bool next) {
    if (next == value) return;
    _value = next;
    notifyListeners();
  }

  void toggle() => setValue(!value);
  void setEnabled(bool next) {
    if (next == enabled) return;
    _enabled = next;
    notifyListeners();
  }
}

bool get _apple =>
    defaultTargetPlatform == TargetPlatform.iOS ||
    defaultTargetPlatform == TargetPlatform.macOS;

class NeoStepper extends StatelessWidget {
  const NeoStepper({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 100,
    this.step = 1,
  }) : assert(min < max && step > 0 && value >= min && value <= max);
  final double value, min, max, step;
  final ValueChanged<double>? onChanged;
  @override
  Widget build(BuildContext context) => _apple
      ? cn.CNStepper(
          value: value,
          min: min,
          max: max,
          step: step,
          enabled: onChanged != null,
          onChanged: (v) => onChanged?.call(v),
        )
      : GlassStepper(
          value: value,
          min: min,
          max: max,
          step: step,
          onChanged: onChanged,
        );
}

class NeoColorWell extends StatelessWidget {
  const NeoColorWell({
    super.key,
    required this.color,
    required this.onChanged,
    this.label = 'Color',
    this.supportsAlpha = true,
    this.onPanelVisibility,
  });
  final Color color;
  final ValueChanged<Color>? onChanged;
  final String label;
  final bool supportsAlpha;
  final ValueChanged<bool>? onPanelVisibility;
  @override
  Widget build(BuildContext context) => _apple
      ? Row(
          children: [
            Expanded(child: Text(label)),
            cn.CNColorWell(
              title: label,
              color: color,
              supportsAlpha: supportsAlpha,
              enabled: onChanged != null,
              onChanged: (v) => onChanged?.call(v),
            ),
          ],
        )
      : ColorControl(
          label: label,
          value: color,
          supportsOpacity: supportsAlpha,
          onPanelVisibility: onPanelVisibility,
          onChanged: onChanged,
        );
}

class NeoPopUpButton<T extends Object> extends StatelessWidget {
  const NeoPopUpButton({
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
  Widget build(BuildContext context) {
    assert(items.containsKey(value));
    return _apple
        ? cn.CNPopUpButton<T>(
            items: [
              for (final e in items.entries)
                cn.CNPopUpButtonItem<T>(value: e.key, label: e.value),
            ],
            value: value,
            enabled: onChanged != null,
            semanticLabel: semanticLabel,
            onChanged: (v) => onChanged?.call(v),
          )
        : _glass(context)
        ? PackagePicker<T>(
            items: items,
            value: value,
            onChanged: onChanged,
            semanticLabel: semanticLabel,
          )
        : glass.GlassPicker<T>(
            items: [
              for (final e in items.entries)
                glass.GlassPickerItem(value: e.key, label: e.value),
            ],
            mode: glass.GlassRenderMode.material,
            selected: value,
            onChanged: onChanged,
            semanticLabel: semanticLabel,
          );
  }
}
