import 'package:liquidum/liquidum.dart' as liquid;
import 'package:material_ui/material_ui.dart';

import 'style.dart';

/// The text of a [NeoSearchBar], to read, set or clear it from code.
class NeoSearchBarController extends TextEditingController {
  NeoSearchBarController({super.text});

  /// What is typed, trimmed.
  String get query => text.trim();
}

/// NeoUI's search field: a capsule of Liquid Glass with a magnifying glass
/// and the text. Focused, it slides aside to make room for a close circle
/// that grows in beside it; a clear button appears inside once something
/// is typed. Every change is animated.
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

  @override
  Widget build(BuildContext context) {
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final Color label = dark ? Colors.white : Colors.black;
    final Color secondary = dark
        ? const Color(0xC2EBEBF5)
        : const Color(0x8C000000);
    final TextStyle style = NeoTheme.of(context).fonts
        .apply(TextStyle(fontSize: 17, color: label, height: 1.2))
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
          child: TextField(
            controller: _text,
            focusNode: _focus,
            autofocus: widget.autofocus,
            style: style,
            cursorColor: NeoTheme.of(context).colors.accent ?? label,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration.collapsed(
              hintText: widget.placeholder,
              hintStyle: style.copyWith(color: secondary),
            ),
            onChanged: widget.onChanged,
            onSubmitted: widget.onSubmitted,
          ),
        ),
        // The clear button: no glass of its own, so it may fade.
        AnimatedScale(
          scale: _hadText ? 1 : 0.6,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          child: AnimatedOpacity(
            opacity: _hadText ? 1 : 0,
            duration: const Duration(milliseconds: 180),
            child: IgnorePointer(
              ignoring: !_hadText,
              child: Semantics(
                button: true,
                label: 'Clear',
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _clear,
                  child: SizedBox.square(
                    dimension: 32,
                    child: Center(
                      child: Container(
                        width: 18,
                        height: 18,
                        decoration: BoxDecoration(
                          color: secondary,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: IconTheme(
                            data: IconThemeData(
                              color: dark ? Colors.black : Colors.white,
                            ),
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
                    // The close circle grows in: scaled, never faded, so
                    // its glass keeps reading what is behind it.
                    if (t > 0.001)
                      PositionedDirectional(
                        end: 0,
                        top: 0,
                        width: NeoSearchBar.height,
                        height: NeoSearchBar.height,
                        child: Transform.scale(
                          scale: 0.4 + 0.6 * t,
                          child: Semantics(
                            button: true,
                            label: 'Close',
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: _close,
                              child: liquid.Glass(
                                interactive: true,
                                child: Center(
                                  child: IconTheme(
                                    data: IconThemeData(
                                      color: label.withValues(alpha: t),
                                    ),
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
