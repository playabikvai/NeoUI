import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoTextField;
import 'package:liquidum/liquidum.dart' as liquid;
import 'package:material_ui/material_ui.dart';

import 'style.dart';

/// The text of a [NeoSearchBar], to read, set or clear it from code.
class NeoSearchBarController extends TextEditingController {
  NeoSearchBarController({super.text});

  /// What is typed, trimmed.
  String get query => text.trim();
}

/// NeoUI's search field, built as Liquidum's (UIKit's toolbar search field,
/// iOS 26): a capsule of Liquid Glass with a magnifying glass and the text.
/// Focused, it slides aside to make room for a close circle that comes in
/// beside it; a clear button appears inside once something is typed. The
/// cursor is iOS's: rounded, fading in and out. Every change is animated.
///
/// ```dart
/// NeoSearchBar(
///   placeholder: 'Search photos',
///   onChanged: (text) => setState(() => query = text),
/// )
/// ```
class NeoSearchBar extends StatefulWidget {
  const NeoSearchBar({
    super.key,
    this.controller,
    this.focusNode,
    this.placeholder = 'Search',
    this.onChanged,
    this.onSubmitted,
    this.onClose,
    this.autofocus = false,
    this.showClose = true,
    this.showMicrophone = true,
    this.onMicrophone,
    this.textStyle,
  });

  /// The field's text. NeoUI keeps its own when null.
  final TextEditingController? controller;
  final FocusNode? focusNode;

  /// Shown while the field is empty.
  final String placeholder;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  /// Called when the close circle is tapped, after the text is cleared and
  /// the keyboard is closed.
  final VoidCallback? onClose;
  final bool autofocus;

  /// Whether focusing the field brings in the close circle.
  final bool showClose;

  /// Whether the empty field shows a microphone at its end, as iOS's
  /// search field does. It gives way to the clear button once there is text.
  final bool showMicrophone;

  /// Called when the microphone is tapped (start dictation or voice search).
  final VoidCallback? onMicrophone;

  /// Merged over NeoUI's text style (17pt, [NeoFonts]).
  final TextStyle? textStyle;

  /// The field's height, and the close circle's size.
  static const double height = 48;

  @override
  State<NeoSearchBar> createState() => _NeoSearchBarState();
}

class _NeoSearchBarState extends State<NeoSearchBar>
    with SingleTickerProviderStateMixin {
  // Measured on UIKit's toolbar search field (iOS 26.5).
  static const double _gap = 12;
  static const double _inset = 5;
  static const Duration _duration = Duration(milliseconds: 350);

  late final AnimationController _focused = AnimationController(
    vsync: this,
    duration: _duration,
  );
  late final Animation<double> _t = CurvedAnimation(
    parent: _focused,
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeOutCubic.flipped,
  );
  TextEditingController? _ownText;
  FocusNode? _ownFocus;

  TextEditingController get _text =>
      widget.controller ?? (_ownText ??= TextEditingController());
  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _focus.addListener(_focusChanged);
    _text.addListener(_textChanged);
  }

  @override
  void didUpdateWidget(NeoSearchBar old) {
    super.didUpdateWidget(old);
    if (old.focusNode != widget.focusNode) {
      (old.focusNode ?? _ownFocus)?.removeListener(_focusChanged);
      _focus.addListener(_focusChanged);
    }
    if (old.controller != widget.controller) {
      (old.controller ?? _ownText)?.removeListener(_textChanged);
      _text.addListener(_textChanged);
    }
  }

  @override
  void dispose() {
    _focus.removeListener(_focusChanged);
    _text.removeListener(_textChanged);
    _ownFocus?.dispose();
    _ownText?.dispose();
    _focused.dispose();
    super.dispose();
  }

  bool _hadText = false;
  void _textChanged() {
    final bool has = _text.text.isNotEmpty;
    if (has != _hadText) setState(() => _hadText = has);
  }

  void _focusChanged() {
    if (!widget.showClose) return;
    _focus.hasFocus ? _focused.forward() : _focused.reverse();
  }

  void _clear() {
    _text.clear();
    widget.onChanged?.call('');
  }

  void _close() {
    _clear();
    _focus.unfocus();
    widget.onClose?.call();
  }

  // The cursor: the alert field's (UIKit's blue, 2pt, rounded, fading).
  static const Color _cursor = Color(0xFF426BF2);

  @override
  Widget build(BuildContext context) {
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final Color label = dark ? Colors.white : Colors.black;
    // UIKit's toolbar search field (iOS 26.5), as Liquidum's: the
    // magnifier in the label color with 2pt strokes, the placeholder,
    // microphone and clear button a neutral gray.
    final Color secondary = dark
        ? const Color(0xC2EBEBF5)
        : const Color(0x8C000000);
    final NeoThemeData theme = NeoTheme.of(context);
    final TextStyle style = theme.fonts
        .apply(TextStyle(fontSize: 17, color: label, letterSpacing: -0.43))
        .merge(widget.textStyle);
    final Widget field = Row(
      children: <Widget>[
        const SizedBox(width: 13),
        SizedBox(
          width: 20.67,
          child: Center(
            child: IconTheme(
              data: IconThemeData(color: label),
              child: const liquid.BarGlyph.field(size: 16.5, stroke: 2),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: CupertinoTextField.borderless(
            controller: _text,
            focusNode: _focus,
            autofocus: widget.autofocus,
            placeholder: widget.placeholder,
            padding: EdgeInsets.zero,
            style: style,
            placeholderStyle: style.copyWith(color: secondary),
            cursorColor: theme.colors.accent ?? _cursor,
            cursorWidth: 2,
            cursorHeight: 22,
            cursorRadius: const Radius.circular(1),
            cursorOpacityAnimates: true,
            textInputAction: TextInputAction.search,
            contextMenuBuilder: liquid.GlassEditMenu.builder,
            onChanged: widget.onChanged,
            onSubmitted: widget.onSubmitted,
          ),
        ),
        // The microphone and the clear button share the end of the field
        // and cross-fade: no glass of their own, so they may fade.
        SizedBox.square(
          dimension: 32,
          child: Stack(
            alignment: Alignment.center,
            children: <Widget>[
              if (widget.showMicrophone)
                _Fading(
                  shown: !_hadText,
                  child: Semantics(
                    button: true,
                    label: 'Dictate',
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: widget.onMicrophone,
                      child: SizedBox.square(
                        dimension: 32,
                        child: Center(child: NeoMicGlyph(color: secondary)),
                      ),
                    ),
                  ),
                ),
              _ClearButton(
                shown: _hadText,
                color: secondary,
                glyph: dark ? Colors.black : Colors.white,
                onTap: _clear,
              ),
            ],
          ),
        ),
        const SizedBox(width: 6),
      ],
    );
    return SizedBox(
      height: NeoSearchBar.height,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double full = constraints.maxWidth;
          const double room = NeoSearchBar.height + _gap;
          return AnimatedBuilder(
            animation: _t,
            child: field,
            builder: (BuildContext context, Widget? field) {
              final double t = _t.value;
              return liquid.GlassGroup(
                child: Stack(
                  children: <Widget>[
                    PositionedDirectional(
                      start: 0,
                      top: 0,
                      bottom: 0,
                      width: full - room * t,
                      child: liquid.Glass(
                        interactive: true,
                        child: Padding(
                          padding: const EdgeInsets.all(_inset),
                          child: field,
                        ),
                      ),
                    ),
                    // The close circle, as Liquidum's: it keeps its size
                    // (never scaled, so its glass stays round however a
                    // press stretches it) and its glass materializes as it
                    // comes in.
                    if (t > 0)
                      PositionedDirectional(
                        end: 0,
                        top: 0,
                        width: NeoSearchBar.height,
                        height: NeoSearchBar.height,
                        child: Opacity(
                          opacity: t,
                          child: Semantics(
                            button: true,
                            label: 'Close',
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: _close,
                              child: liquid.Glass(
                                interactive: true,
                                visible: t > 0.5,
                                child: Center(
                                  child: IconTheme(
                                    data: IconThemeData(color: label),
                                    child: const liquid.BarGlyph.close(),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

/// The field's clear button: a gray circle with a cross that grows and
/// fades in once there is text, and away when it is cleared.
class _ClearButton extends StatelessWidget {
  const _ClearButton({
    required this.shown,
    required this.color,
    required this.glyph,
    required this.onTap,
  });

  final bool shown;
  final Color color;
  final Color glyph;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AnimatedScale(
    scale: shown ? 1 : 0.6,
    duration: const Duration(milliseconds: 220),
    curve: Curves.easeOutCubic,
    child: AnimatedOpacity(
      opacity: shown ? 1 : 0,
      duration: const Duration(milliseconds: 180),
      child: IgnorePointer(
        ignoring: !shown,
        child: Semantics(
          button: true,
          label: 'Clear',
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: SizedBox.square(
              dimension: 32,
              child: Center(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                  child: SizedBox.square(
                    dimension: 18,
                    child: Center(
                      child: IconTheme(
                        data: IconThemeData(color: glyph),
                        child: const liquid.BarGlyph.close(
                          size: 7,
                          stroke: 1.6,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Grows and fades [child] in while [shown], and away when not.
class _Fading extends StatelessWidget {
  const _Fading({required this.shown, required this.child});

  final bool shown;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedScale(
    scale: shown ? 1 : 0.6,
    duration: const Duration(milliseconds: 220),
    curve: Curves.easeOutCubic,
    child: AnimatedOpacity(
      opacity: shown ? 1 : 0,
      duration: const Duration(milliseconds: 180),
      child: IgnorePointer(ignoring: !shown, child: child),
    ),
  );
}

/// A microphone drawn as a vector in the style of the search field's
/// magnifying glass: round-capped strokes, sharp at any size. iOS 26's
/// mic.fill proportions: a filled capsule, a cradle arc and a stand.
class NeoMicGlyph extends StatelessWidget {
  const NeoMicGlyph({super.key, this.size = 18, this.stroke = 1.7, this.color});

  final double size;
  final double stroke;

  /// Defaults to the [IconTheme]'s color.
  final Color? color;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size * 0.72,
    height: size,
    child: CustomPaint(
      painter: _MicPainter(
        color: color ?? IconTheme.of(context).color ?? const Color(0xFF000000),
        stroke: stroke,
      ),
    ),
  );
}

class _MicPainter extends CustomPainter {
  const _MicPainter({required this.color, required this.stroke});

  final Color color;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width, h = size.height;
    final double cx = w / 2;
    final Paint fill = Paint()
      ..color = color
      ..isAntiAlias = true;
    final Paint line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = stroke
      ..isAntiAlias = true;
    // The capsule.
    final double capW = w * 0.5;
    final double capH = h * 0.62;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cx - capW / 2, 0, capW, capH),
        Radius.circular(capW / 2),
      ),
      fill,
    );
    // The cradle: a U around the capsule's lower half.
    final double r = w / 2 - stroke / 2;
    final double top = h * 0.40;
    final Path cradle = Path()
      ..moveTo(cx - r, top)
      ..arcToPoint(
        Offset(cx + r, top),
        radius: Radius.circular(r),
        clockwise: false,
      );
    canvas.drawPath(cradle, line);
    // The stand.
    final double bottom = top + r;
    canvas.drawLine(Offset(cx, bottom), Offset(cx, h - stroke / 2), line);
  }

  @override
  bool shouldRepaint(_MicPainter old) =>
      old.color != color || old.stroke != stroke;
}

/// NeoUI's edit menu, iOS 26's: the row of Cut, Copy, Paste, Select All
/// (and the rest) on a capsule of glass, over a text selection. NeoUI's own
/// fields use it already; give it to any other text field:
///
/// ```dart
/// TextField(contextMenuBuilder: NeoEditMenu.builder)
/// ```
abstract final class NeoEditMenu {
  /// A text field's `contextMenuBuilder`.
  static Widget builder(BuildContext context, EditableTextState state) =>
      liquid.GlassEditMenu.builder(context, state);
}
