import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neoui/neoui.dart';

Widget _app(Widget child, {NeoFonts? fonts}) => MaterialApp(
  home: NeoTheme(
    fonts: fonts,
    child: Scaffold(body: child),
  ),
);

Future<BuildContext> _host(WidgetTester tester) async {
  late BuildContext ctx;
  await tester.pumpWidget(
    _app(
      Center(
        child: Builder(
          builder: (c) {
            ctx = c;
            return const SizedBox(width: 44, height: 44);
          },
        ),
      ),
    ),
  );
  return ctx;
}

const _tabs = [
  NeoTabItem(label: 'Home', icon: Icons.home),
  NeoTabItem(label: 'Search', icon: Icons.search, badge: '3'),
  NeoTabItem(label: 'Library', icon: Icons.library_books),
];

void main() {
  group('NeoToast', () {
    testWidgets('slides in from the top, stays, then leaves on its own', (
      tester,
    ) async {
      final ctx = await _host(tester);
      var gone = false;
      showNeoToast(
        ctx,
        message: 'Copied',
        duration: const Duration(seconds: 2),
      ).then((_) => gone = true);
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 120));
      // On its way: above its resting place.
      final double mid = tester.getTopLeft(find.text('Copied')).dy;
      await tester.pump(const Duration(milliseconds: 600));
      final double rest = tester.getTopLeft(find.text('Copied')).dy;
      expect(mid, lessThan(rest));
      await tester.pump(const Duration(seconds: 2));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump();
      expect(find.text('Copied'), findsNothing);
      expect(gone, isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets('queues toasts and swipes one away', (tester) async {
      final ctx = await _host(tester);
      showNeoToast(ctx, message: 'First');
      showNeoToast(ctx, message: 'Second');
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('First'), findsOneWidget);
      expect(find.text('Second'), findsNothing);
      await tester.drag(find.text('First'), const Offset(0, -80));
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('First'), findsNothing);
      expect(find.text('Second'), findsOneWidget);
      NeoToast.dismissAll(ctx);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump();
      expect(find.text('Second'), findsNothing);
    });

    testWidgets('the action runs once and dismisses', (tester) async {
      final ctx = await _host(tester);
      var undone = 0;
      showNeoToast(
        ctx,
        message: 'Deleted',
        actionLabel: 'Undo',
        onAction: () => undone++,
      );
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      await tester.tap(find.text('Undo'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump();
      expect(undone, 1);
      expect(find.text('Deleted'), findsNothing);
    });
  });

  group('NeoProgressIndicator', () {
    testWidgets('eases to a new value and reports it', (tester) async {
      final semantics = tester.ensureSemantics();
      Widget bar(double? v) => _app(
        Center(
          child: SizedBox(
            width: 200,
            child: NeoProgressIndicator(value: v, semanticLabel: 'Upload'),
          ),
        ),
      );
      await tester.pumpWidget(bar(.2));
      expect(find.bySemanticsLabel('Upload'), findsOneWidget);
      await tester.pumpWidget(bar(.8));
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.hasRunningAnimations, isTrue);
      await tester.pumpAndSettle();
      expect(tester.getSemantics(find.bySemanticsLabel('Upload')).value, '80%');
      // Indeterminate: keeps moving.
      await tester.pumpWidget(bar(null));
      await tester.pump(const Duration(seconds: 1));
      expect(tester.hasRunningAnimations, isTrue);
      expect(tester.takeException(), isNull);
      semantics.dispose();
    });

    testWidgets('circular spinner and ring', (tester) async {
      await tester.pumpWidget(
        _app(
          const Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                NeoProgressIndicator.circular(),
                NeoProgressIndicator.circular(value: .5),
              ],
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));
      final sizes = tester
          .widgetList<SizedBox>(
            find.descendant(
              of: find.byType(NeoProgressIndicator),
              matching: find.byType(SizedBox),
            ),
          )
          .map((s) => s.width)
          .toList();
      expect(sizes, containsAll(<double>[20, 28]));
      expect(tester.takeException(), isNull);
    });
  });

  group('NeoGauge', () {
    testWidgets('linear capacity shows its labels and animates', (
      tester,
    ) async {
      Widget gauge(double v) => _app(
        Center(
          child: SizedBox(
            width: 240,
            child: NeoGauge(
              value: v,
              label: 'Storage',
              currentValueLabel: '${(v * 100).round()} GB',
              minLabel: '0',
              maxLabel: '100 GB',
            ),
          ),
        ),
      );
      await tester.pumpWidget(gauge(.3));
      expect(find.text('Storage'), findsOneWidget);
      expect(find.text('100 GB'), findsOneWidget);
      await tester.pumpWidget(gauge(.7));
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.hasRunningAnimations, isTrue);
      await tester.pumpAndSettle();
      expect(find.text('70 GB'), findsOneWidget);
    });

    testWidgets('circular styles draw at their size', (tester) async {
      await tester.pumpWidget(
        _app(
          const Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                NeoGauge(
                  value: 72,
                  max: 100,
                  style: NeoGaugeStyle.accessoryCircular,
                  currentValueLabel: '72',
                  minLabel: '0',
                  maxLabel: '100',
                  colors: [Colors.green, Colors.yellow, Colors.red],
                ),
                NeoGauge(
                  value: .4,
                  style: NeoGaugeStyle.accessoryCircularCapacity,
                  currentValueLabel: '40%',
                ),
              ],
            ),
          ),
        ),
      );
      expect(find.text('72'), findsOneWidget);
      expect(tester.getSize(find.byType(NeoGauge).first), const Size(58, 58));
      expect(tester.takeException(), isNull);
    });
  });

  group('NeoPageControl', () {
    testWidgets('tap goes forward, drag scrubs, the dot animates', (
      tester,
    ) async {
      var page = 1;
      await tester.pumpWidget(
        _app(
          Center(
            child: StatefulBuilder(
              builder: (context, set) => NeoPageControl(
                count: 5,
                currentPage: page,
                glass: true,
                onPageChanged: (p) => set(() => page = p),
              ),
            ),
          ),
        ),
      );
      final Rect box = tester.getRect(find.byType(NeoPageControl));
      await tester.tapAt(box.centerRight - const Offset(12, 0));
      await tester.pump(const Duration(milliseconds: 100));
      expect(page, 2);
      expect(tester.hasRunningAnimations, isTrue);
      await tester.pumpAndSettle();
      await tester.dragFrom(
        box.centerLeft + const Offset(14, 0),
        Offset(box.width - 20, 0),
      );
      await tester.pumpAndSettle();
      expect(page, 4);
      expect(tester.takeException(), isNull);
    });

    testWidgets('follows a page controller', (tester) async {
      final pages = PageController();
      addTearDown(pages.dispose);
      await tester.pumpWidget(
        _app(
          Column(
            children: [
              Expanded(
                child: PageView(
                  controller: pages,
                  children: [
                    for (int i = 0; i < 3; i++) Center(child: Text('P$i')),
                  ],
                ),
              ),
              NeoPageControl(count: 3, currentPage: 0, controller: pages),
            ],
          ),
        ),
      );
      pages.jumpToPage(2);
      await tester.pump();
      expect(find.text('P2'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('NeoFloatingIsland', () {
    testWidgets('morphs from pill to panel and back', (tester) async {
      var open = false;
      await tester.pumpWidget(
        _app(
          Align(
            alignment: Alignment.topCenter,
            child: StatefulBuilder(
              builder: (context, set) => NeoFloatingIsland(
                expanded: open,
                onExpandedChanged: (v) => set(() => open = v),
                accessory: const Icon(Icons.play_arrow),
                expandedChild: Center(
                  child: TextButton(
                    onPressed: () => set(() => open = false),
                    child: const Text('Collapse'),
                  ),
                ),
                child: const Text('Now Playing'),
              ),
            ),
          ),
        ),
      );
      expect(tester.getSize(find.byType(NeoFloatingIsland)).height, 52);
      await tester.tap(find.text('Now Playing'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 120));
      final double mid = tester.getSize(find.byType(NeoFloatingIsland)).height;
      expect(mid, greaterThan(52));
      expect(mid, lessThan(180));
      await tester.pumpAndSettle();
      expect(open, isTrue);
      expect(tester.getSize(find.byType(NeoFloatingIsland)).height, 180);
      await tester.tap(find.text('Collapse'));
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byType(NeoFloatingIsland)).height, 52);
      expect(tester.takeException(), isNull);
    });
  });

  group('NeoSidebar and NeoTabRail', () {
    testWidgets('rail selects a tab and slides its highlight', (tester) async {
      final semantics = tester.ensureSemantics();
      var index = 0;
      await tester.pumpWidget(
        _app(
          Center(
            child: StatefulBuilder(
              builder: (context, set) => NeoTabRail(
                items: _tabs,
                selectedIndex: index,
                showLabels: true,
                onSelected: (i) => set(() => index = i),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.bySemanticsLabel('Library'));
      await tester.pump(const Duration(milliseconds: 80));
      expect(index, 2);
      expect(tester.hasRunningAnimations, isTrue);
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(find.bySemanticsLabel('Library')),
        isSemantics(isSelected: true, isButton: true),
      );
      semantics.dispose();
    });

    testWidgets('sidebar shows its title, rows and badges', (tester) async {
      var index = 0;
      await tester.pumpWidget(
        _app(
          Align(
            alignment: Alignment.topLeft,
            child: StatefulBuilder(
              builder: (context, set) => NeoSidebar(
                title: 'Mail',
                items: _tabs,
                selectedIndex: index,
                onSelected: (i) => set(() => index = i),
              ),
            ),
          ),
        ),
      );
      expect(find.text('Mail'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      expect(tester.getSize(find.byType(NeoSidebar)).width, 280);
      await tester.tap(find.text('Search'));
      await tester.pumpAndSettle();
      expect(index, 1);
    });
  });

  group('NeoAccessibility', () {
    testWidgets('writes its settings below and turns glass off', (
      tester,
    ) async {
      late NeoAccessibilityData data;
      late MediaQueryData media;
      await tester.pumpWidget(
        _app(
          NeoAccessibility(
            reduceMotion: true,
            reduceTransparency: true,
            boldText: true,
            textScale: 1.3,
            child: Builder(
              builder: (c) {
                data = NeoAccessibility.of(c);
                media = MediaQuery.of(c);
                return const SizedBox();
              },
            ),
          ),
        ),
      );
      expect(data.reduceMotion, isTrue);
      expect(data.reduceTransparency, isTrue);
      expect(data.boldText, isTrue);
      expect(data.motion(const Duration(seconds: 1)), Duration.zero);
      expect(media.disableAnimations, isTrue);
      expect(media.textScaler.scale(10), closeTo(13, .001));
    });

    testWidgets('reduced motion cuts Neo animations short', (tester) async {
      Widget bar(double v) => _app(
        NeoAccessibility(
          reduceMotion: true,
          child: Center(
            child: SizedBox(width: 100, child: NeoProgressIndicator(value: v)),
          ),
        ),
      );
      await tester.pumpWidget(bar(.1));
      await tester.pumpWidget(bar(.9));
      await tester.pump();
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('reduced transparency draws frosted surfaces', (tester) async {
      await tester.pumpWidget(
        _app(
          const NeoAccessibility(
            reduceTransparency: true,
            child: Center(child: NeoToast(message: 'Saved')),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 600));
      expect(
        find.descendant(
          of: find.byType(NeoToast),
          matching: find.byType(DecoratedBox),
        ),
        findsWidgets,
      );
    });
  });

  group('tab bar extras', () {
    testWidgets('route observer slides the bar away and back', (tester) async {
      final routes = NeoTabBarRouteObserver();
      final nav = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: nav,
          navigatorObservers: [routes],
          home: const Scaffold(body: Text('Root')),
          builder: (context, child) => NeoTheme(
            child: Stack(
              children: [
                child!,
                Align(
                  alignment: Alignment.bottomCenter,
                  child: NeoTabBar(
                    items: _tabs,
                    selectedIndex: 0,
                    onSelected: (_) {},
                    routeObserver: routes,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(routes.hidden.value, isFalse);
      final double shown = tester.getTopLeft(find.text('Home').last).dy;
      nav.currentState!.push(
        MaterialPageRoute<void>(builder: (_) => const Text('Detail')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(routes.hidden.value, isTrue);
      final double moving = tester.getTopLeft(find.text('Home').last).dy;
      expect(moving, greaterThan(shown));
      await tester.pumpAndSettle();
      nav.currentState!.pop();
      await tester.pumpAndSettle();
      expect(routes.hidden.value, isFalse);
      expect(tester.getTopLeft(find.text('Home').last).dy, shown);
    });

    testWidgets('native bar falls back to NeoTabBar off Apple platforms', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          Align(
            alignment: Alignment.bottomCenter,
            child: NeoTabBarNative(
              items: _tabs,
              selectedIndex: 1,
              onSelected: (_) {},
            ),
          ),
        ),
      );
      expect(NeoTabBarNative.isNative, isFalse);
      expect(find.byType(NeoTabBar), findsOneWidget);
    });

    testWidgets('menus and the date picker use the theme\'s font', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          fonts: const NeoFonts(family: 'NeoTestFont'),
          Center(
            child: NeoDatePicker(
              value: DateTime(2026, 12, 18),
              onChanged: (_) {},
            ),
          ),
        ),
      );
      final style = DefaultTextStyle.of(
        tester.element(find.byType(NeoDatePicker).first),
      ).style;
      expect(style.fontFamily, isNot('NeoTestFont'));
      final inner = tester.widgetList<DefaultTextStyle>(
        find.descendant(
          of: find.byType(NeoDatePicker),
          matching: find.byType(DefaultTextStyle),
        ),
      );
      expect(inner.any((d) => d.style.fontFamily == 'NeoTestFont'), isTrue);
    });
  });
}
