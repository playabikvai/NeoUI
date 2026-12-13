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
    controller.dispose();
    super.dispose();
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

  static const photos = [
    (
      'Library',
      CupertinoIcons.photo_on_rectangle,
      CupertinoIcons.photo_fill_on_rectangle_fill,
    ),
    (
      'Collections',
      CupertinoIcons.rectangle_stack,
      CupertinoIcons.rectangle_stack_fill,
    ),
  ];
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
              builder: (_, t, child) => t == 0
                  ? const SizedBox.shrink()
                  : ClipRect(
                      child: Align(
                        heightFactor: t,
                        alignment: Alignment.topCenter,
                        child: IgnorePointer(
                          ignoring: !showAction,
                          child: Opacity(opacity: t, child: child),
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
    final items = count == 2 ? photos : tools.take(count).toList();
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

    Widget symbol(int i, IconData icon) => _StudioGlyph(
      icon: alternate ? variants[i] : icon,
      title: items[i].$1,
      labels: labels,
    );
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 320);
    final night = controller.index == 2;
    Widget studioBar() => Positioned(
      left: margin.left,
      right: margin.right,
      bottom: margin.bottom,
      child: SizedBox(
        height: 64,
        child: LayoutBuilder(
          builder: (_, box) {
            final width = box.maxWidth;
            final limit = (width - (showAction ? 72 : 32)).clamp(1.0, width);
            final barWidth = limit.clamp(
              1.0,
              count == 2
                  ? 202.0
                  : count == 3
                  ? 278.0
                  : 390.0,
            );
            final center = (width - barWidth - (showAction ? 72 : 0)) / 2;
            final left = switch (position) {
              0 => 0.0,
              2 => width - barWidth,
              _ => center,
            };
            final actionLeft = switch (position) {
              0 => width - 62,
              2 => 0.0,
              _ => center + barWidth + 10,
            };
            return Stack(
              alignment: Alignment.center,
              children: [
                AnimatedPositioned(
                  duration: duration,
                  curve: _liquid,
                  left: left,
                  width: barWidth,
                  height: 62,
                  top: 1,
                  child: _SurfaceSwap(
                    id: count,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: SizedBox(
                        width: count >= 4
                            ? barWidth.clamp(54.0 * count, 390.0)
                            : null,
                        child: NeoTabBar(
                          key: ValueKey(count),
                          brightness: theme.brightness,
                          adaptive: false,
                          labelStyle: labelStyle,
                          reduceTransparency: !widget.glass,
                          selectedIndex: selected,
                          onSelected: select,
                          onReselected: select,
                          items: [
                            for (final (i, item) in items.indexed)
                              NeoTabItem(
                                icon: symbol(i, item.$2),
                                selectedIcon: symbol(i, item.$3),
                                label: item.$1,
                                showLabel: false, // The glyph animates the title while preserving semantics.
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                AnimatedPositioned(
                  duration: duration,
                  curve: _liquid,
                  left: actionLeft,
                  top: 1,
                  width: 62,
                  height: 62,
                  child: _SurfaceSwap(
                    id: showAction ? action : -1,
                    child: showAction
                        ? FittedBox(
                            key: ValueKey('nav-action-$action'),
                            child: NeoButton.icon(
                              label: actions[action].$2,
                              icon: actions[action].$3,
                              size: NeoButtonSize.extraLarge,
                              onPressed: switch (action) {
                                0 => search,
                                1 => count < tools.length ? addTab : null,
                                2 => () => select((selected + 1) % count),
                                _ => reset,
                              },
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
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
                              studioBar(),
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
  final double direction;
  final Duration duration;
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    duration: duration,
    curve: Curves.easeInOutCubic,
    tween: Tween(begin: direction < 0 ? 1 : 0, end: active ? 1 : 0),
    child: RepaintBoundary(child: child),
    builder: (_, value, content) => Offstage(
      offstage: value == 0,
      child: TickerMode(
        enabled: value > 0,
        child: IgnorePointer(
          ignoring: !active,
          child: FractionalTranslation(
            translation: Offset(direction * .075 * (1 - value), 0),
            child: Opacity(opacity: value, child: content),
          ),
        ),
      ),
    ),
  );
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
    key: PageStorageKey(name),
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

class _StudioGlyph extends StatelessWidget {
  const _StudioGlyph({
    required this.icon,
    required this.title,
    required this.labels,
  });
  final IconData icon;
  final String title;
  final bool labels;
  @override
  Widget build(BuildContext context) {
    final time = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 260);
    final color = IconTheme.of(context).color;
    return SizedBox.expand(
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          AnimatedSlide(
            duration: time,
            curve: _liquid,
            offset: Offset(0, labels ? -.19 : 0),
            child: AnimatedSwitcher(
              duration: time,
              reverseDuration: time ~/ 2,
              transitionBuilder: _glyphTransition,
              child: Icon(icon, key: ValueKey(icon)),
            ),
          ),
          Positioned(
            top: 41,
            left: -10,
            right: -10,
            child: AnimatedSlide(
              offset: Offset(0, labels ? 0 : -.45),
              curve: Curves.easeOutCubic,
              duration: time,
              child: AnimatedOpacity(
                opacity: labels ? 1 : 0,
                duration: time,
                curve: Curves.easeInOut,
                child: Text(
                  title,
                  style: _NavigationPageState.labelStyle.copyWith(color: color),
                  textScaler: TextScaler.noScaling,
                  softWrap: false,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Widget _glyphTransition(Widget child, Animation<double> animation) =>
      FadeTransition(
        opacity: animation,
        child: ScaleTransition(
          scale: Tween(
            begin: .64,
            end: 1.0,
          ).animate(animation.drive(CurveTween(curve: _liquid))),
          child: child,
        ),
      );
}

// Keep a single live material. If another change arrives during the dip,
// replace the pending target without restarting the animation.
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
