import 'presentations.dart';
import 'feedback.dart';
import 'nav_extras.dart';
import 'menus.dart';
import 'icons.dart';
import 'controls.dart';
import 'navigation.dart';
import "buttons.dart";

import "package:firebase_core/firebase_core.dart";
import 'package:material_ui/material_ui.dart';
import 'package:neoui/neoui.dart';

Future<void> main() async {
  await NeoCore.initialize();
  if (const bool.fromEnvironment("USE_FIREBASE")) {
    await Firebase.initializeApp();
  }
  runApp(const Gallery());
}

class Gallery extends StatefulWidget {
  const Gallery({super.key});
  @override
  State<Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<Gallery> with SingleTickerProviderStateMixin {
  late final AnimationController restore = AnimationController.unbounded(
    vsync: this,
    value: 36,
  )..addListener(() => size.value = restore.value);
  void resetTitle(BuildContext context) {
    restore.value = size.value;
    restore.animateTo(
      36,
      duration: MediaQuery.maybeOf(context)?.disableAnimations == true
          ? Duration.zero
          : const Duration(milliseconds: 360),
      curve: Curves.easeInOutCubic,
    );
  }

  bool glass = true;
  bool switchValue = true;
  final size = ValueNotifier<double>(36);
  @override
  void dispose() {
    restore.dispose();
    size.dispose();
    super.dispose();
  }

  Widget sized(Widget Function(double) builder) =>
      ValueListenableBuilder<double>(
        valueListenable: size,
        builder: (_, scale, _) => builder(scale),
      );
  ThemeMode mode = ThemeMode.light;
  static const modes = [ThemeMode.light, ThemeMode.dark, ThemeMode.system];

  late final light = palette(Brightness.light), dark = palette(Brightness.dark);
  ThemeData palette(Brightness brightness) => ThemeData(
    fontFamily: 'SFDisplay',
    fontFamilyFallback: const ['SFArabic'],
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xff007aff),
      brightness: brightness,
      primary: brightness == Brightness.dark
          ? const Color(0xff0a84ff)
          : const Color(0xff007aff),
      surface: brightness == Brightness.dark
          ? const Color(0xff1c1c1e)
          : Colors.white,
      onSurface: brightness == Brightness.dark ? Colors.white : Colors.black,
    ),
    scaffoldBackgroundColor: brightness == Brightness.light
        ? const Color(0xfff2f2f7)
        : const Color(0xff000000),
  );

  @override
  Widget build(BuildContext context) => MaterialApp(
    // Android stretch applies a post-paint transform that moves the
    // backdrop independently of the screen-space Liquidum shaders.
    scrollBehavior: const MaterialScrollBehavior().copyWith(overscroll: false),
    title: "NeoUI",
    debugShowCheckedModeBanner: false,
    themeAnimationDuration: const Duration(milliseconds: 240),
    themeAnimationCurve: Curves.easeInOut,
    theme: light,
    darkTheme: dark,
    themeMode: mode,
    // The Navigation page is drawn once, hidden under the home page, as
    // the app starts, so that its first opening does not stall on building
    // it and preparing its glass for the GPU.
    // The gallery's fonts, set once for every NeoUI component.
    builder: (context, child) => NeoTheme(
      glassEnabled: glass,
      fonts: galleryFonts,
      child: _WarmUp(
        warm: NeoTheme(
          glassEnabled: glass,
          // The search page warms too, so its first opening is smooth.
          child: NeoButtonSurface(
            child: Stack(
              children: [
                const PresentationsPage(),
                NavigationPage(glass: glass),
              ],
            ),
          ),
        ),
        child: child!,
      ),
    ),
    home: NeoTheme(
      glassEnabled: glass,
      child: Scaffold(
        body: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 24,
                ),
                children: [
                  SizedBox(
                    height: 60,
                    child: Center(child: sized((scale) => _Title(scale))),
                  ),
                  const SizedBox(height: 24),
                  const _Heading('Appearance'),
                  _Panel(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _ModeFade(
                          glass: glass,
                          child: NeoSegmentedControl(
                            labels: const ['Light', 'Dark', 'Auto'],
                            selectedIndex: modes.indexOf(mode),
                            onChanged: (i) => setState(() => mode = modes[i]),
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Divider(height: 16),
                        MergeSemantics(
                          child: Row(
                            children: [
                              const Expanded(child: Text('Liquid Glass')),
                              NeoTheme(
                                child: NeoSwitch(
                                  value: switchValue,
                                  onChanged: (v) =>
                                      setState(() => switchValue = v),
                                  onSettled: (v) {
                                    if (v != glass) setState(() => glass = v);
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  sized((scale) => _Heading('Title size · ${scale.round()}')),
                  _Panel(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 4,
                    ),
                    child: Row(
                      children: [
                        const Text('A', style: TextStyle(fontSize: 12)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: sized(
                            (scale) => _ModeFade(
                              glass: glass,
                              child: NeoSlider(
                                restoring: restore.isAnimating,
                                min: 24,
                                max: 48,
                                value: scale,
                                semanticLabel: 'Title size',
                                color: const Color(0xFF007AFE),
                                onChanged: (v) {
                                  restore.stop();
                                  size.value = v;
                                },
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Text('A', style: TextStyle(fontSize: 22)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  _Panel(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        const Text(
                          'Display settings',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 12),
                        NeoButtonSurface(
                          child: NeoButton(
                            label: 'Restore defaults',
                            onPressed: () => setState(() {
                              glass = true;
                              switchValue = true;
                              resetTitle(context);
                              mode = ThemeMode.light;
                            }),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Builder(
                    builder: (context) => NeoButtonSurface(
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          for (final section in [
                            'Buttons',
                            'Controls',
                            'Navigation',
                            'Search & alerts',
                            'Menus & sheets',
                            'Feedback & progress',
                            'Navigation extras',
                            'Icons',
                          ])
                            NeoButton(
                              label: section,
                              icon: switch (section) {
                                'Buttons' => Icons.widgets,
                                'Controls' => Icons.tune,
                                'Search & alerts' => Icons.search,
                                'Menus & sheets' => Icons.menu_open,
                                'Feedback & progress' => Icons.speed,
                                'Navigation extras' => Icons.view_sidebar,
                                'Icons' => Icons.category,
                                _ => Icons.explore,
                              },
                              style: NeoButtonStyle.prominentGlass,
                              onPressed: () => Navigator.of(context).push(
                                PageRouteBuilder<void>(
                                  transitionDuration: const Duration(
                                    milliseconds: 380,
                                  ),
                                  reverseTransitionDuration: const Duration(
                                    milliseconds: 260,
                                  ),
                                  // The page slides in a little and fades
                                  // in. The motion waits out the page's
                                  // first, heaviest frames (its glass is
                                  // built then), so it is always seen.
                                  transitionsBuilder: (_, a, _, child) =>
                                      SlideTransition(
                                        position: a.drive(
                                          Tween(
                                            begin: const Offset(0.12, 0),
                                            end: Offset.zero,
                                          ).chain(
                                            CurveTween(
                                              curve: const Interval(
                                                0.12,
                                                1,
                                                curve: Curves.easeOutCubic,
                                              ),
                                            ),
                                          ),
                                        ),
                                        child: FadeTransition(
                                          opacity: a.drive(
                                            CurveTween(
                                              curve: const Interval(
                                                0.12,
                                                0.8,
                                                curve: Curves.easeOut,
                                              ),
                                            ),
                                          ),
                                          child:
                                              section == 'Navigation' ||
                                                  section == 'Buttons' ||
                                                  section ==
                                                      'Search & alerts' ||
                                                  section == 'Menus & sheets'
                                              ? _ExitFrame(
                                                  // A snapshot of the page
                                                  // on entry costs a frame;
                                                  // its glass comes in after.
                                                  cacheEntry: false,
                                                  animation: a,
                                                  child: child,
                                                )
                                              : RepaintBoundary(child: child),
                                        ),
                                      ),
                                  pageBuilder: (_, _, _) => NeoTheme(
                                    glassEnabled: glass,
                                    child: NeoButtonSurface(
                                      child: switch (section) {
                                        'Buttons' => const ButtonsPage(),
                                        'Controls' => const ControlsPage(),
                                        'Search & alerts' =>
                                          const PresentationsPage(),
                                        'Menus & sheets' => const MenusPage(),
                                        'Feedback & progress' =>
                                          const FeedbackPage(),
                                        'Navigation extras' =>
                                          const NavExtrasPage(),
                                        'Icons' => const IconsPage(),
                                        _ => NavigationPage(glass: glass),
                                      },
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(start: 14, bottom: 8),
    child: Text(
      text,
      style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
    ),
  );
}

class _Panel extends StatelessWidget {
  const _Panel({required this.padding, required this.child});
  final EdgeInsets padding;
  final Widget child;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(26),
    ),
    child: Padding(padding: padding, child: child),
  );
}

class _ModeFade extends StatelessWidget {
  const _ModeFade({required this.glass, required this.child});
  final bool glass;
  final Widget child;
  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 200),
    child: NeoTheme(key: ValueKey(glass), glassEnabled: glass, child: child),
  );
}

class _Title extends StatefulWidget {
  const _Title(this.size);
  final double size;
  @override
  State<_Title> createState() => _TitleState();
}

class _TitleState extends State<_Title> {
  int generation = 0;
  @override
  void didUpdateWidget(_Title old) {
    super.didUpdateWidget(old);
    // Crossfade jumps without stacking copies on every small slider update.
    if ((old.size - widget.size).abs() >= 3) generation++;
  }

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 160),
    child: Text(
      'NeoUI',
      key: ValueKey(generation),
      style: TextStyle(
        fontFamily: 'SFRounded',
        fontSize: widget.size,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

// Reuse the static navigation frame during entry and release it when interactive.
class _ExitFrame extends StatefulWidget {
  const _ExitFrame({
    required this.animation,
    required this.child,
    required this.cacheEntry,
  });
  final bool cacheEntry;
  final Animation<double> animation;
  final Widget child;
  @override
  State<_ExitFrame> createState() => _ExitFrameState();
}

class _ExitFrameState extends State<_ExitFrame> {
  final controller = SnapshotController();
  void sync(AnimationStatus status) {
    controller.allowSnapshotting =
        status == AnimationStatus.reverse ||
        (widget.cacheEntry && status == AnimationStatus.forward);
  }

  @override
  void initState() {
    super.initState();
    widget.animation.addStatusListener(sync);
    sync(widget.animation.status);
  }

  @override
  void didUpdateWidget(_ExitFrame oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animation != widget.animation) {
      oldWidget.animation.removeStatusListener(sync);
      widget.animation.addStatusListener(sync);
      sync(widget.animation.status);
    }
  }

  @override
  void dispose() {
    widget.animation.removeStatusListener(sync);
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SnapshotWidget(
    controller: controller,
    mode: SnapshotMode.permissive,
    child: RepaintBoundary(child: widget.child),
  );
}

// Draws [warm] under [child] for a few frames after the first, then drops
// it: the first real opening of that page then finds its code, fonts and
// GPU pipelines ready.
class _WarmUp extends StatefulWidget {
  const _WarmUp({required this.warm, required this.child});
  final Widget warm;
  final Widget child;
  @override
  State<_WarmUp> createState() => _WarmUpState();
}

class _WarmUpState extends State<_WarmUp> {
  bool warming = false, done = false;
  int frames = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => warming = true);
      WidgetsBinding.instance.addPostFrameCallback(painted);
    });
  }

  // Kept for a few painted frames: the bars and their glass come in over
  // the page's first frames.
  void painted(Duration _) {
    if (!mounted) return;
    if (++frames < 6) {
      WidgetsBinding.instance.addPostFrameCallback(painted);
      WidgetsBinding.instance.scheduleFrame();
    } else {
      setState(() {
        warming = false;
        done = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      if (warming && !done)
        IgnorePointer(
          child: ExcludeSemantics(
            child: ExcludeFocus(
              child: HeroControllerScope.none(
                child: RepaintBoundary(child: widget.warm),
              ),
            ),
          ),
        ),
      KeyedSubtree(key: const ValueKey('app'), child: widget.child),
    ],
  );
}

/// The gallery's typefaces, given to every NeoUI component through
/// [NeoTheme].
const galleryFonts = NeoFonts(
  family: 'SFDisplay',
  fallback: ['SFArabic'],
  rounded: 'SFRounded',
);
