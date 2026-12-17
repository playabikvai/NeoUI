import 'package:adaptive_liquid_glass/adaptive_liquid_glass.dart'
    show GlassSegment;
import 'package:neoui/src/segments.dart' show GlassSegmentedControl;
import 'package:material_ui/material_ui.dart';
import 'package:neoui/neoui.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;

class NavigationPage extends StatefulWidget {
  const NavigationPage({super.key, required this.glass});
  final bool glass;
  @override
  State<NavigationPage> createState() => _NavigationPageState();
}

class _NavigationPageState extends State<NavigationPage> {
  final controller = NeoTabController();
  bool standalone = false;
  static const destinations = [
    ('Explore', CupertinoIcons.compass, CupertinoIcons.compass_fill),
    ('Day', CupertinoIcons.sun_max, CupertinoIcons.sun_max_fill),
    ('Night', CupertinoIcons.moon, CupertinoIcons.moon_fill),
  ];
  @override
  void dispose() {
    route?.removeStatusListener(routeStatus);
    controller.dispose();
    super.dispose();
  }

  // The bars come in once the page has faded in: glass under the route's
  // fade would be drawn through a save layer, and costs frames.
  bool entered = false;
  Animation<double>? route;
  void routeStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && !entered && mounted) {
      setState(() => entered = true);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final animation = ModalRoute.of(context)?.animation;
    if (animation != route) {
      route?.removeStatusListener(routeStatus);
      route = animation;
      animation?.addStatusListener(routeStatus);
      if (animation == null || animation.isCompleted) entered = true;
    }
  }

  int count = 3, position = 1;
  bool visited = false, showAction = false;
  static const labelStyle = TextStyle(
    fontFamily: "SFDisplay",
    fontSize: 12,
    height: 1,
  );
  bool labels = true, alternate = false;
  int selected = 0;
  int events = 0;
  int action = 0;
  static const actions = [
    ('Search', 'Search tabs', CupertinoIcons.search),
    ('Add', 'Add tab', CupertinoIcons.plus),
    ('Next', 'Next tab', CupertinoIcons.arrow_right),
    ('Reset', 'Reset settings', CupertinoIcons.arrow_counterclockwise),
  ];
  void reset() => setState(() {
    selected = 0;
    events = 0;
    count = 3;
    position = 1;
    showAction = false;
    action = 0;
    alternate = false;
    labels = true;
  });
  void addTab() => setState(() {
    if (count < tools.length) {
      count++;
      selected = count - 1;
    }
  });
  void select(int i) {
    setState(() {
      events++;
      selected = i;
    });
  }

  static const tools = [
    ('Photo', CupertinoIcons.camera, CupertinoIcons.camera_fill),
    ('Video', CupertinoIcons.videocam, CupertinoIcons.videocam_fill),
    ('Audio', CupertinoIcons.mic, CupertinoIcons.mic_fill),
    ('Stars', CupertinoIcons.star, CupertinoIcons.star_fill),
    ('Places', CupertinoIcons.map, CupertinoIcons.map_fill),
  ];
  static const variants = [
    CupertinoIcons.photo_fill,
    CupertinoIcons.film_fill,
    CupertinoIcons.music_note,
    CupertinoIcons.heart_fill,
    CupertinoIcons.location_fill,
  ];
  Widget options() {
    Widget toggle(String name, bool value, ValueChanged<bool> onChanged) =>
        SizedBox(
          height: 52,
          child: Row(
            children: [
              Expanded(child: Text(name)),
              NeoSwitch(value: value, onChanged: onChanged),
            ],
          ),
        );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Number of tabs'),
            const SizedBox(height: 10),
            _NavSegments(
              labels: const ['2', '3', '4', '5'],
              selectedIndex: count - 2,
              onChanged: (i) => setState(() {
                count = i + 2;
                if (selected >= count) selected = count - 1;
              }),
            ),
            const SizedBox(height: 10),
            toggle('Show labels', labels, (v) => setState(() => labels = v)),
            toggle(
              'Alternate icons',
              alternate,
              (v) => setState(() => alternate = v),
            ),
            toggle(
              'Action button',
              showAction,
              (v) => setState(() => showAction = v),
            ),
            TweenAnimationBuilder<double>(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 280),
              curve: Curves.easeInOutCubic,
              tween: Tween(end: showAction ? 1 : 0),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _NavSegments(
                  labels: [for (final item in actions) item.$1],
                  selectedIndex: action,
                  onChanged: (i) => setState(() => action = i),
                ),
              ),
              // Revealed by its height alone: no Opacity over the glass
              // segments, and no clip once it is open, so their lens can
              // grow past the row.
              builder: (_, t, child) => Offstage(
                offstage: t == 0,
                child: ClipRect(
                  clipBehavior: t < 1 ? Clip.hardEdge : Clip.none,
                  child: Align(
                    heightFactor: t,
                    alignment: Alignment.topCenter,
                    child: IgnorePointer(
                      ignoring: !showAction,
                      child: Transform.translate(
                        offset: Offset(0, -10 * (1 - t)),
                        child: child,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const Divider(),
            const Text('Position'),
            const SizedBox(height: 10),
            _NavSegments(
              labels: const ['Left', 'Center', 'Right'],
              selectedIndex: position,
              onChanged: (i) => setState(() => position = i),
            ),
            // Liquidum sizes the bar as UIKit does, so Position can only
            // move a bar narrower than the screen.
            AnimatedSize(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 220),
              curve: Curves.easeInOutCubic,
              alignment: Alignment.topCenter,
              child: switch ((showAction, count)) {
                (true, _) => const _Note(
                  'With the action button the bar spans the width. '
                  'Right moves the button to the left end.',
                ),
                (false, >= 4) => const _Note(
                  'Four or more tabs fill the width.',
                ),
                _ => const SizedBox(width: double.infinity),
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final safe = MediaQuery.viewPaddingOf(context);
    final margin = EdgeInsets.fromLTRB(
      21 + safe.left,
      0,
      21 + safe.right,
      (safe.bottom - 13).clamp(21.0, double.infinity) + 6,
    );
    final items = tools.take(count).toList();
    Future<void> search() async {
      var query = '';
      final result = await showModalBottomSheet<int>(
        context: context,
        isScrollControlled: true,
        builder: (modal) => StatefulBuilder(
          builder: (ctx, update) {
            final matches = items.indexed
                .where((e) => e.$2.$1.toLowerCase().contains(query))
                .toList();
            return SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  18,
                  18,
                  18,
                  MediaQuery.viewInsetsOf(ctx).bottom + 12,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        autofocus: true,
                        style: const TextStyle(
                          fontFamily: 'SFDisplay',
                          fontSize: 18,
                        ),
                        decoration: const InputDecoration(
                          prefixIcon: Icon(CupertinoIcons.search),
                          hintText: 'Search tabs',
                        ),
                        onChanged: (value) =>
                            update(() => query = value.trim().toLowerCase()),
                        onSubmitted: (_) {
                          if (matches.isNotEmpty)
                            Navigator.pop(modal, matches.first.$1);
                        },
                      ),
                      if (matches.isEmpty)
                        const Padding(
                          padding: EdgeInsets.all(18),
                          child: Text('No matching tabs'),
                        ),
                      for (final (i, item) in matches)
                        ListTile(
                          leading: Icon(alternate ? variants[i] : item.$2),
                          title: Text(
                            item.$1,
                            style: labelStyle.copyWith(fontSize: 18),
                          ),
                          onTap: () => Navigator.pop(modal, i),
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      );
      if (mounted && result != null) select(result);
    }

    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 320);
    final night = controller.index == 2;
    Widget studioBar() {
      final leading = position == 2 && showAction;
      int slot(int i) => leading ? items.length - 1 - i : i;
      void choose(int i) {
        if (i < items.length) {
          select(slot(i));
          return;
        }
        switch (action) {
          case 0:
            search();
          case 1:
            addTab();
          case 2:
            select((selected + 1) % count);
          default:
            reset();
        }
      }

      final disabled = action == 1 && count == tools.length;
      final circle = showAction
          ? NeoTabItem(
              label: actions[action].$2,
              icon: Icon(
                actions[action].$3,
                key: ValueKey('nav-action-$action'),
              ),
              unselectedColor: disabled ? theme.disabledColor : null,
            )
          : null;
      final entries = [
        for (final (i, item) in items.indexed)
          NeoTabItem(
            // Told apart by its label, so reversing the list for a leading
            // action button keeps every tab's own icon (no crossfade from
            // the tab that held its place).
            id: item.$1,
            label: item.$1,
            showLabel: labels,
            icon: Icon(alternate ? variants[i] : item.$2),
            selectedIcon: Icon(alternate ? variants[i] : item.$3),
          ),
      ];
      // Liquidum sizes the bar as UIKit does (up to three tabs hug them,
      // more fill the width, a search tab spans it) and mirrors it in RTL.
      // The bar is kept as one widget, never re-keyed or wrapped in a save
      // layer, so its glass keeps reading the screen behind it.
      final bar = NeoTabBar(
        brightness: theme.brightness,
        adaptive: false,
        labelStyle: labelStyle,
        reduceTransparency: !widget.glass,
        selectedIndex: slot(selected),
        onSelected: choose,
        onReselected: choose,
        search: circle,
        items: leading ? entries.reversed.toList() : entries,
      );
      return Positioned(
        left: margin.left,
        right: margin.right,
        bottom: margin.bottom,
        child: _BarFade(
          active: standalone && entered,
          initial: false,
          child: AnimatedAlign(
            duration: duration,
            curve: Curves.easeOutCubic,
            alignment: Alignment(showAction ? 0 : position - 1.0, 0),
            heightFactor: 1,
            child: Directionality(
              textDirection: leading ? TextDirection.rtl : TextDirection.ltr,
              child: bar,
            ),
          ),
        ),
      );
    }

    return Theme(
      data: theme.copyWith(
        textTheme: theme.textTheme.apply(
          fontFamily: 'SFDisplay',
          fontSizeDelta: 2,
        ),
      ),
      child: Scaffold(
        appBar: AppBar(title: const Text('Navigation')),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: _NavSegments(
                labels: const ['Tab scaffold', 'Tab bar'],
                selectedIndex: standalone ? 1 : 0,
                onChanged: (i) => setState(() {
                  standalone = i == 1;
                  visited |= standalone;
                }),
              ),
            ),
            Expanded(
              child: ClipRect(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (visited)
                      _Pane(
                        key: const ValueKey("studio"),
                        active: standalone,
                        direction: 1,
                        duration: duration,
                        child: RepaintBoundary(
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              ListView(
                                padding: EdgeInsets.fromLTRB(
                                  16,
                                  6,
                                  16,
                                  margin.bottom + 84,
                                ),
                                children: [
                                  const Text(
                                    'Tab bar studio',
                                    style: TextStyle(
                                      fontFamily: 'SFDisplay',
                                      fontSize: 26,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  options(),
                                  const SizedBox(height: 14),
                                  Row(
                                    children: [
                                      _SurfaceSwap(
                                        id: (selected, alternate, count == 2),
                                        child: Icon(
                                          alternate
                                              ? variants[selected]
                                              : items[selected].$3,
                                          key: ValueKey((selected, alternate)),
                                          size: 36,
                                          color: theme.colorScheme.primary,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: _SurfaceSwap(
                                          id: (selected, count, events),
                                          child: Text(
                                            '${items[selected].$1}  ·  ${selected + 1} / $count\nSelections: $events',
                                          ),
                                        ),
                                      ),
                                      TextButton(
                                        onPressed: reset,
                                        child: const Text('Reset'),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    _Pane(
                      key: const ValueKey("nav"),
                      active: !standalone,
                      direction: -1,
                      duration: duration,
                      child: NeoTabScaffold(
                        controller: controller,
                        restartOnSelection: true,
                        // The pane slides sideways; its bar only slides
                        // down and up, as the studio's does.
                        barBuilder: (bar) => _PaneShift.counter(
                          child: _BarFade(
                            active: !standalone && entered,
                            initial: !visited,
                            child: bar,
                          ),
                        ),
                        brightness: night ? Brightness.dark : theme.brightness,
                        adaptive: false,
                        glassColor: night ? const Color(0x98202450) : null,
                        selectedColor: night ? const Color(0xffb9c8ff) : null,
                        labelStyle: labelStyle,
                        onTabChanged: (_) => setState(() {}),
                        reduceTransparency: !widget.glass,
                        minimizeOnScroll: true,
                        barMargin: margin,
                        backgroundColor: theme.scaffoldBackgroundColor,
                        tabs: [
                          for (final (name, icon, filled) in destinations)
                            NeoTab(
                              label: name,
                              icon: icon,
                              selectedIcon: filled,
                              page: _Collection(name, filled),
                            ),
                        ],
                      ),
                    ),
                    // Painted after the panes, outside their fades: glass
                    // must not sit in a save layer (Liquidum's rule).
                    if (visited) studioBar(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: SizedBox(
      width: double.infinity,
      child: Text(
        text,
        style: TextStyle(
          fontSize: 13,
          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: .6),
        ),
      ),
    ),
  );
}

class _NavSegments extends StatelessWidget {
  const _NavSegments({
    required this.labels,
    required this.selectedIndex,
    required this.onChanged,
  });
  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onChanged;
  @override
  Widget build(BuildContext context) => GlassSegmentedControl<int>(
    segments: [
      for (final (i, name) in labels.indexed)
        GlassSegment(
          value: i,
          label: Text(
            name,
            style: const TextStyle(fontFamily: 'SFDisplay', fontSize: 15),
          ),
        ),
    ],
    selected: selectedIndex,
    onChanged: onChanged,
  );
}

// The two panes slide side by side, as pages do: no Opacity, which would
// put their glass in a save layer.
class _Pane extends StatelessWidget {
  const _Pane({
    super.key,
    required this.active,
    required this.child,
    required this.direction,
    required this.duration,
  });
  final bool active;
  final Widget child;

  /// The side the pane waits on while hidden: -1 left, 1 right.
  final double direction;
  final Duration duration;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => TweenAnimationBuilder<double>(
      duration: duration,
      curve: Curves.easeInOutCubic,
      tween: Tween(begin: direction < 0 ? 1 : 0, end: active ? 1 : 0),
      child: RepaintBoundary(
        child: ColoredBox(
          color: Theme.of(context).scaffoldBackgroundColor,
          child: child,
        ),
      ),
      builder: (_, value, content) {
        final dx = direction * (1 - value) * constraints.maxWidth;
        return Offstage(
          offstage: value == 0,
          child: TickerMode(
            enabled: value > 0 || active,
            child: IgnorePointer(
              ignoring: !active,
              child: _PaneShift(
                dx: dx,
                child: Transform.translate(
                  offset: Offset(dx, 0),
                  child: content,
                ),
              ),
            ),
          ),
        );
      },
    ),
  );
}

/// How far its pane has slid sideways, so its bar can hold still.
class _PaneShift extends InheritedWidget {
  const _PaneShift({required this.dx, required super.child});
  final double dx;

  /// Undoes the pane's slide for [child].
  static Widget counter({required Widget child}) => Builder(
    builder: (context) {
      final dx =
          context.dependOnInheritedWidgetOfExactType<_PaneShift>()?.dx ?? 0;
      return Transform.translate(offset: Offset(-dx, 0), child: child);
    },
  );

  @override
  bool updateShouldNotify(_PaneShift old) => old.dx != dx;
}

class _Collection extends StatelessWidget {
  const _Collection(this.name, this.icon);
  final String name;
  final IconData icon;
  static const palettes = [
    ('Lagoon', 0xff09426b, 0xff11cbad),
    ('Iris', 0xff43247d, 0xffdf83bc),
    ('Ember', 0xff85234c, 0xffff974c),
    ('Alpine', 0xff122555, 0xff529de8),
    ('Jade', 0xff054e4f, 0xff64bf81),
    ('Dusk', 0xff332259, 0xff827eff),
  ];
  @override
  Widget build(BuildContext context) => ListView.builder(
    key: ValueKey(name),
    padding: EdgeInsets.fromLTRB(
      16,
      8,
      16,
      100 + MediaQuery.viewPaddingOf(context).bottom,
    ),
    itemCount: palettes.length + 1,
    itemBuilder: (context, index) {
      if (index == 0)
        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Text(
            name,
            style: const TextStyle(
              fontFamily: 'SFDisplay',
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
        );
      final (title, a, b) = switch (name) {
        'Day' => const [
          ('Sunrise', 0xffad3750, 0xffffb84a),
          ('Coral', 0xffb63251, 0xfffe8561),
          ('Citrus', 0xff985914, 0xffffbf26),
          ('Sky', 0xff0063b9, 0xff61d7fd),
          ('Mint', 0xff00766d, 0xff72ddac),
          ('Peach', 0xffb4424e, 0xffffab82),
        ],
        'Night' => const [
          ('Midnight', 0xff070d30, 0xff433897),
          ('Orion', 0xff150b32, 0xff73378d),
          ('Eclipse', 0xff160826, 0xffad395d),
          ('Aurora', 0xff071432, 0xff009d95),
          ('Indigo', 0xff110933, 0xff573fa7),
          ('Luna', 0xff15172b, 0xff495c91),
        ],
        _ => palettes,
      }[index - 1];
      return GestureDetector(
        onTap: () => Navigator.of(context).push(
          PageRouteBuilder<void>(
            transitionsBuilder: (_, animation, _, child) =>
                FadeTransition(opacity: animation, child: child),
            pageBuilder: (page, _, _) => DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(a), Color(b)],
                ),
              ),
              child: Column(
                children: [
                  Align(
                    alignment: AlignmentDirectional.topStart,
                    child: IconButton(
                      tooltip: 'Back to $name',
                      color: Colors.white,
                      icon: const Icon(Icons.arrow_back),
                      onPressed: () => Navigator.pop(page),
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(icon, color: Colors.white, size: 56),
                          Text(
                            title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontFamily: 'SFDisplay',
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Tap $name again to return',
                            style: const TextStyle(
                              color: Colors.white,
                              fontFamily: 'SFDisplay',
                              fontSize: 18,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 104),
                ],
              ),
            ),
          ),
        ),
        child: Container(
          height: 156,
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(a), Color(b)],
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'SFDisplay',
                    fontSize: 28,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
              Icon(icon, color: Colors.white, size: 35),
            ],
          ),
        ),
      );
    },
  );
}

// A short overshoot with a soft landing. Position and scale only.
const _liquid = Cubic(.22, .85, .31, 1.075);

class _BarFade extends StatelessWidget {
  const _BarFade({
    required this.active,
    required this.initial,
    required this.child,
  });
  final bool active, initial;
  final Widget child;

  /// How far below its place the bar waits while hidden: past the bottom
  /// edge, so it never shows half drawn.
  static const double _travel = 140;

  // Slides the bar in and out without Opacity or ImageFiltered: Liquidum's
  // glass has to paint into the root layer to read what is behind it, and a
  // save layer around it shows an empty, gray bar.
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    duration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : Duration(milliseconds: initial ? 440 : 320),
    tween: Tween(begin: 0, end: active ? 1 : 0),
    builder: (_, t, bar) {
      final v = Curves.easeOutCubic.transform(t);
      return Offstage(
        offstage: t == 0,
        child: IgnorePointer(
          ignoring: !active || t < 1,
          child: Transform.translate(
            key: const ValueKey("bar-fade"),
            offset: Offset(0, _travel * (1 - v)),
            child: bar!,
          ),
        ),
      );
    },
    child: child,
  );
}

class _SurfaceSwap extends StatefulWidget {
  const _SurfaceSwap({required this.id, required this.child});
  final Object id;
  final Widget child;
  @override
  State<_SurfaceSwap> createState() => _SurfaceSwapState();
}

class _SurfaceSwapState extends State<_SurfaceSwap>
    with SingleTickerProviderStateMixin {
  late final progress = AnimationController(
    vsync: this,
    value: 1,
    duration: const Duration(milliseconds: 230),
    reverseDuration: const Duration(milliseconds: 92),
  )..addStatusListener(_status);
  late Object current = widget.id;
  late Widget shown = widget.child;
  bool get empty => current == -1;
  void _status(AnimationStatus status) {
    if (status != AnimationStatus.dismissed || !mounted || current == widget.id)
      return;
    setState(() {
      current = widget.id;
      shown = widget.child;
    });
    if (!empty) progress.forward();
  }

  @override
  void didUpdateWidget(_SurfaceSwap old) {
    super.didUpdateWidget(old);
    if (current == widget.id ||
        empty ||
        MediaQuery.disableAnimationsOf(context)) {
      current = widget.id;
      shown = widget.child;
      if (MediaQuery.disableAnimationsOf(context)) {
        progress.value = 1;
      } else if (!empty &&
          (old.id == -1 ||
              !progress.isCompleted &&
                  progress.status != AnimationStatus.forward)) {
        progress.forward(from: old.id == -1 ? 0 : null);
      }
    } else if (progress.status != AnimationStatus.reverse) {
      if (progress.isDismissed) {
        current = widget.id;
        shown = widget.child;
        progress.forward();
      } else {
        progress.reverse();
      }
    }
  }

  @override
  void dispose() {
    progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final child = shown;
    final compact = widget.id == -1 || current == -1 || child is! FittedBox;
    return IgnorePointer(
      ignoring: current != widget.id,
      child: FadeTransition(
        opacity: progress,
        child: ScaleTransition(
          scale: Tween(
            begin: compact ? .72 : .92,
            end: 1.0,
          ).animate(progress.drive(CurveTween(curve: _liquid))),
          child: child,
        ),
      ),
    );
  }
}
