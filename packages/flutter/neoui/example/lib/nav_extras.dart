import 'package:material_ui/material_ui.dart';
import 'package:neoui/neoui.dart';

/// NeoSidebar, NeoTabRail, NeoTabBarNative and NeoTabBarRouteObserver,
/// each written with its defaults.
class NavExtrasPage extends StatefulWidget {
  const NavExtrasPage({super.key});
  @override
  State<NavExtrasPage> createState() => _NavExtrasState();
}

class _NavExtrasState extends State<NavExtrasPage> {
  int side = 0;
  int rail = 0;
  int native = 0;
  int routed = 0;
  int layout = 0;
  final routes = NeoTabBarRouteObserver();
  final inner = GlobalKey<NavigatorState>();

  static const mail = [
    NeoTabItem(label: 'Inbox', icon: Icons.inbox, badge: '12'),
    NeoTabItem(label: 'Flagged', icon: Icons.flag_outlined),
    NeoTabItem(label: 'Sent', icon: Icons.send_outlined),
    NeoTabItem(label: 'Archive', icon: Icons.archive_outlined),
  ];
  static const tabs = [
    NeoTabItem(
      label: 'Home',
      icon: Icons.home_outlined,
      selectedIcon: Icons.home,
    ),
    NeoTabItem(label: 'Browse', icon: Icons.grid_view),
    NeoTabItem(
      label: 'Library',
      icon: Icons.library_music_outlined,
      badge: '2',
    ),
  ];

  /// The tab bars float 21pt in, as NeoTabScaffold's; a page's own
  /// content keeps clear of the 62pt bar.
  static const double barInset = 21, barSpace = barInset + 62;

  Duration motion(int ms) => MediaQuery.disableAnimationsOf(context)
      ? Duration.zero
      : Duration(milliseconds: ms);

  Widget heading(String text) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 22, 4, 10),
    child: Text(text, style: Theme.of(context).textTheme.titleMedium),
  );

  Widget backdrop({required Widget child, double height = 360}) => ClipRRect(
    borderRadius: BorderRadius.circular(22),
    child: SizedBox(
      height: height,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFD60A), Color(0xFFFF9F0A), Color(0xFFFF375F)],
          ),
        ),
        child: child,
      ),
    ),
  );

  Widget pageLabel(String text) => Center(
    child: AnimatedSwitcher(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 220),
      child: Text(
        text,
        key: ValueKey(text),
        style: const TextStyle(
          color: Colors.white,
          fontSize: 26,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Scaffold(
        appBar: const NeoNavigationBar(title: 'Navigation extras'),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                heading('Sidebar & tab rail'),
                NeoSegmentedControl(
                  labels: const ['Sidebar', 'Rail'],
                  selectedIndex: layout,
                  onChanged: (i) => setState(() => layout = i),
                ),
                const SizedBox(height: 12),
                backdrop(
                  height: 300,
                  child: Row(
                    // The sidebar runs the card's height, as iPadOS's; the
                    // rail is a capsule at its top.
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(10),
                        // The column narrows to the rail and widens to the
                        // sidebar with the switch, so the page beside it
                        // moves with them rather than jumping at the end.
                        child: AnimatedSize(
                          duration: motion(300),
                          curve: Curves.easeInOutCubic,
                          alignment: AlignmentDirectional.centerStart,
                          clipBehavior: Clip.none,
                          child: AnimatedSwitcher(
                            duration: motion(420),
                            layoutBuilder: (current, previous) => Stack(
                              alignment: AlignmentDirectional.topStart,
                              children: [...previous, ?current],
                            ),
                            // Out to the leading edge, where the bars sit, and
                            // the other in from it once the first has mostly
                            // gone (glass can't fade, so it slides).
                            transitionBuilder: (child, a) => SlideTransition(
                              position: a.drive(
                                Tween(
                                  begin: Offset(
                                    Directionality.of(context) ==
                                            TextDirection.rtl
                                        ? 1.2
                                        : -1.2,
                                    0,
                                  ),
                                  end: Offset.zero,
                                ).chain(
                                  CurveTween(
                                    curve: const Interval(
                                      .35,
                                      1,
                                      curve: Curves.easeOutCubic,
                                    ),
                                  ),
                                ),
                              ),
                              child: child,
                            ),
                            child: layout == 0
                                ? NeoSidebar(
                                    key: const ValueKey('sidebar'),
                                    title: 'Mail',
                                    width: 210,
                                    items: mail,
                                    selectedIndex: side,
                                    onSelected: (i) => setState(() => side = i),
                                  )
                                : Align(
                                    key: const ValueKey('rail'),
                                    alignment: AlignmentDirectional.topStart,
                                    widthFactor: 1,
                                    child: NeoTabRail(
                                      items: mail,
                                      showLabels: true,
                                      selectedIndex: side,
                                      onSelected: (i) =>
                                          setState(() => side = i),
                                    ),
                                  ),
                          ),
                        ),
                      ),
                      Expanded(child: pageLabel(mail[side].label!)),
                    ],
                  ),
                ),
                heading('Native tab bar'),
                backdrop(
                  height: 240,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        bottom: barSpace,
                        child: pageLabel(tabs[native].label!),
                      ),
                      // Floated as NeoTabScaffold floats its bar: 21pt
                      // from the sides and bottom.
                      Positioned(
                        left: barInset,
                        right: barInset,
                        bottom: barInset,
                        child: NeoTabBarNative(
                          items: tabs,
                          selectedIndex: native,
                          onSelected: (i) => setState(() => native = i),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
                  child: Text(
                    NeoTabBarNative.isNative
                        ? 'Drawn by the system (UITabBar).'
                        : 'No system tab bar here: drawn as NeoTabBar.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                heading('Route observer'),
                backdrop(
                  height: 320,
                  child: Stack(
                    children: [
                      Navigator(
                        key: inner,
                        observers: [routes],
                        onGenerateRoute: (_) => PageRouteBuilder<void>(
                          pageBuilder: (_, _, _) => Padding(
                            padding: const EdgeInsets.only(bottom: barSpace),
                            child: Center(
                              child: NeoButton(
                                label: 'Open detail',
                                style: NeoButtonStyle.prominentGlass,
                                onPressed: () => inner.currentState!.push(
                                  PageRouteBuilder<void>(
                                    transitionDuration: const Duration(
                                      milliseconds: 340,
                                    ),
                                    reverseTransitionDuration: const Duration(
                                      milliseconds: 260,
                                    ),
                                    transitionsBuilder: (_, a, _, child) =>
                                        SlideTransition(
                                          position: a.drive(
                                            Tween(
                                              begin: const Offset(1, 0),
                                              end: Offset.zero,
                                            ).chain(
                                              CurveTween(
                                                curve: Curves.easeOutCubic,
                                              ),
                                            ),
                                          ),
                                          child: child,
                                        ),
                                    pageBuilder: (c, _, _) => ColoredBox(
                                      color: Theme.of(c).colorScheme.surface,
                                      child: Center(
                                        child: NeoButton(
                                          label: 'Back',
                                          onPressed: () =>
                                              Navigator.of(c).pop(),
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
                      Positioned(
                        left: barInset,
                        right: barInset,
                        bottom: barInset,
                        child: NeoTabBar(
                          items: tabs,
                          selectedIndex: routed,
                          onSelected: (i) => setState(() => routed = i),
                          routeObserver: routes,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
