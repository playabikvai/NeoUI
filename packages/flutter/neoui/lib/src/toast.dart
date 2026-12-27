import 'dart:async';
import 'dart:collection';

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import 'accessibility.dart';
import 'neo_surface.dart';
import 'style.dart';

/// A short message on a capsule of glass, as iOS shows a brief status
/// ("Copied", "Saved to Photos"): an optional [icon], the [message] and an
/// optional action.
///
/// Shown with [showNeoToast], it slides and fades in from the top of the
/// screen, stays for a moment and leaves on its own; swiping it up sends it
/// away sooner. It can also be placed anywhere as a plain widget.
///
/// ```dart
/// showNeoToast(context, message: 'Copied', icon: const NeoIcon(NeoIcons.copy));
/// ```
class NeoToast extends StatelessWidget {
  const NeoToast({
    super.key,
    required this.message,
    this.icon,
    this.actionLabel,
    this.onAction,
  });

  final String message;

  /// Drawn before the message in the label color, such as a [NeoIcon].
  final Widget? icon;

  /// A trailing action in the accent color, such as "Undo".
  final String? actionLabel;
  final VoidCallback? onAction;

  /// Every toast waiting in [context]'s overlay, and the one showing, goes
  /// away: the showing one slides out.
  static void dismissAll(BuildContext context) =>
      _ToastQueue.of(Overlay.of(context, rootOverlay: true)).clear();

  @override
  Widget build(BuildContext context) => _ToastBody(
    message: message,
    icon: icon,
    actionLabel: actionLabel,
    onAction: onAction,
    visible: true,
  );
}

/// Shows a [NeoToast] at the top of the screen for [duration], after any
/// toast already showing or waiting. Completes once it has gone.
///
/// It slides down from above the top edge (with Reduce Motion, it only
/// fades) on glass that materializes as it comes, and swiping it up
/// dismisses it. Screen readers announce the message.
Future<void> showNeoToast(
  BuildContext context, {
  required String message,
  Widget? icon,
  String? actionLabel,
  VoidCallback? onAction,
  Duration duration = const Duration(seconds: 3),
}) {
  final OverlayState overlay = Overlay.of(context, rootOverlay: true);
  final request = _ToastRequest(
    NeoToast(
      message: message,
      icon: icon,
      actionLabel: actionLabel,
      onAction: onAction,
    ),
    duration,
    // The toast keeps the theme of the place it was shown from, taken now:
    // a queued toast may show after that place has gone.
    InheritedTheme.capture(from: context, to: overlay.context).wrap,
  );
  _ToastQueue.of(overlay).add(request);
  return request.done.future;
}

class _ToastRequest {
  _ToastRequest(this.toast, this.duration, this.wrap);
  final NeoToast toast;
  final Duration duration;
  final Widget Function(Widget) wrap;
  final Completer<void> done = Completer<void>();
}

class _ToastQueue {
  _ToastQueue(this.overlay);
  final OverlayState overlay;
  final Queue<_ToastRequest> _waiting = Queue<_ToastRequest>();
  OverlayEntry? _entry;
  GlobalKey<_ToastHostState>? _host;

  static final Expando<_ToastQueue> _queues = Expando<_ToastQueue>();
  static _ToastQueue of(OverlayState overlay) =>
      _queues[overlay] ??= _ToastQueue(overlay);

  void add(_ToastRequest request) {
    _waiting.add(request);
    if (_entry == null) _next();
  }

  void clear() {
    while (_waiting.isNotEmpty) {
      _waiting.removeFirst().done.complete();
    }
    _host?.currentState?.dismiss();
  }

  void _next() {
    if (_waiting.isEmpty || !overlay.mounted) return;
    final _ToastRequest request = _waiting.removeFirst();
    final key = GlobalKey<_ToastHostState>();
    _host = key;
    _entry = OverlayEntry(
      builder: (_) => request.wrap(
        _ToastHost(
          key: key,
          request: request,
          onGone: () {
            _entry?.remove();
            _entry?.dispose();
            _entry = null;
            _host = null;
            if (!request.done.isCompleted) request.done.complete();
            _next();
          },
        ),
      ),
    );
    overlay.insert(_entry!);
  }
}

class _ToastHost extends StatefulWidget {
  const _ToastHost({super.key, required this.request, required this.onGone});
  final _ToastRequest request;
  final VoidCallback onGone;
  @override
  State<_ToastHost> createState() => _ToastHostState();
}

class _ToastHostState extends State<_ToastHost> with TickerProviderStateMixin {
  late final AnimationController _shown = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
    reverseDuration: const Duration(milliseconds: 320),
  );
  // How far a finger has pulled the toast (points; negative is up).
  final ValueNotifier<double> _drag = ValueNotifier<double>(0);
  // Springs a let-go toast back to where it rests.
  AnimationController? _back;
  late final CurvedAnimation _fade = CurvedAnimation(
    parent: _shown,
    curve: Curves.easeOut,
  );
  Timer? _timer;
  bool _visible = false;
  bool _leaving = false;
  bool _reduce = false;

  @override
  void initState() {
    super.initState();
    // Glass materializes when it turns visible, so it starts hidden.
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() => _visible = true);
      _shown.forward().whenComplete(_arm);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduce = NeoAccessibility.of(context).reduceMotion;
    if (_reduce) {
      _shown.duration = const Duration(milliseconds: 200);
      _shown.reverseDuration = const Duration(milliseconds: 200);
    }
  }

  void _arm() {
    _timer?.cancel();
    if (_leaving || !mounted) return;
    _timer = Timer(widget.request.duration, dismiss);
  }

  void dismiss() {
    if (_leaving || !mounted) return;
    _leaving = true;
    _timer?.cancel();
    setState(() => _visible = false);
    _shown.reverse().whenComplete(() {
      if (mounted) widget.onGone();
    });
  }

  void _dragUpdate(DragUpdateDetails d) {
    if (_leaving) return;
    _timer?.cancel();
    // A finger on the toast again takes it from the spring.
    _back?.stop();
    final double next = _drag.value + d.delta.dy;
    // Up follows the finger; down only gives a little.
    _drag.value = next < 0 ? next : next * .25;
  }

  void _dragEnd(DragEndDetails d) {
    if (_leaving) return;
    final double v = d.primaryVelocity ?? 0;
    if (_drag.value < -24 || v < -400) {
      dismiss();
      return;
    }
    // Spring back where it rests, then wait out its time again.
    final double from = _drag.value;
    final AnimationController back = _back ??= AnimationController(vsync: this)
      ..addListener(() => _drag.value = _springFrom * (1 - _springT));
    _springFrom = from;
    back.duration = NeoAccessibility.of(context)
        .motion(const Duration(milliseconds: 260));
    back.forward(from: 0).whenComplete(_arm);
  }

  double _springFrom = 0;
  double get _springT => Curves.easeOutCubic.transform(_back!.value);

  @override
  void dispose() {
    _timer?.cancel();
    _back?.dispose();
    _fade.dispose();
    _shown.dispose();
    _drag.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final NeoToast toast = widget.request.toast;
    final EdgeInsets padding = MediaQuery.paddingOf(context);
    final double top = padding.top + 8;
    final Widget body = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onVerticalDragUpdate: _dragUpdate,
      onVerticalDragEnd: _dragEnd,
      child: _ToastBody(
        message: toast.message,
        icon: toast.icon,
        actionLabel: toast.actionLabel,
        onAction: toast.onAction == null
            ? null
            : () {
                toast.onAction!();
                dismiss();
              },
        visible: _visible,
        fade: _fade,
      ),
    );
    // Fills the overlay but takes touches only on the toast itself.
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16 + padding.left,
        top,
        16 + padding.right,
        0,
      ),
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: AnimatedBuilder(
            animation: Listenable.merge([_shown, _drag]),
            child: body,
            builder: (context, child) {
              final double t = _leaving
                  ? Curves.easeInCubic.flipped.transform(_shown.value)
                  : Curves.easeOutBack.transform(_shown.value);
              final double travel = _reduce ? 0 : -(top + 64) * (1 - t);
              return Transform.translate(
                offset: Offset(0, travel + _drag.value),
                child: child,
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ToastBody extends StatelessWidget {
  const _ToastBody({
    required this.message,
    required this.icon,
    required this.actionLabel,
    required this.onAction,
    required this.visible,
    this.fade,
  });

  final String message;
  final Widget? icon;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool visible;
  final Animation<double>? fade;

  @override
  Widget build(BuildContext context) {
    final Color label = neoLabel(context);
    final NeoFonts fonts = NeoTheme.of(context).fonts;
    Widget content = Padding(
      padding: EdgeInsets.fromLTRB(
        icon == null ? 20 : 16,
        12,
        actionLabel == null ? 20 : 8,
        12,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            IconTheme.merge(
              data: IconThemeData(color: label, size: 18),
              child: DefaultTextStyle.merge(
                style: TextStyle(color: label),
                child: icon!,
              ),
            ),
            const SizedBox(width: 10),
          ],
          Flexible(
            child: Text(
              message,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: fonts.apply(
                TextStyle(
                  fontSize: 15,
                  height: 20 / 15,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.23,
                  color: label,
                  decoration: TextDecoration.none,
                ),
              ),
            ),
          ),
          if (actionLabel != null) ...[
            const SizedBox(width: 6),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onAction,
              child: Semantics(
                button: true,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  child: Text(
                    actionLabel!,
                    style: fonts.apply(
                      TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: neoAccent(context),
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
    if (fade != null) {
      // Only the content fades; the glass materializes on its own.
      content = FadeTransition(opacity: fade!, child: content);
    }
    return Semantics(
      liveRegion: true,
      container: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: NeoGlassSurface(visible: visible, child: content),
      ),
    );
  }
}
