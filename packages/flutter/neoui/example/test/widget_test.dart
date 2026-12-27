import 'package:neoui/src/engine/liquidum.dart' as liquid;

import "package:neoui/src/moving_lens.dart";
import 'package:flutter_test/flutter_test.dart';
import 'package:neoui/neoui.dart';
import 'package:neoui_gallery/main.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('a new tab count never crossfades a tab from another icon', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const icons = [
      (Icons.camera_alt_outlined, Icons.camera_alt),
      (Icons.videocam_outlined, Icons.videocam),
      (Icons.mic_none, Icons.mic),
      (Icons.star_border, Icons.star),
    ];
    Widget bar(int count) => MaterialApp(
      home: Scaffold(
        body: Align(
          alignment: Alignment.bottomCenter,
          child: liquid.GlassTabBar(
            selectedIndex: 0,
            onSelected: (_) {},
            items: [
              for (final (normal, filled) in icons.take(count))
                liquid.GlassTabItem(
                  icon: Icon(normal),
                  selectedIcon: Icon(filled),
                  label: 'Tab',
                ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpWidget(bar(3));
    await tester.pumpAndSettle();
    final int filledVideo = find.byIcon(Icons.videocam).evaluate().length;
    await tester.pumpWidget(bar(4));
    for (var f = 0; f < 20; f++) {
      await tester.pump(const Duration(milliseconds: 16));
      expect(find.byIcon(Icons.videocam).evaluate().length, filledVideo);
    }
    await tester.pumpAndSettle();
    await tester.pumpWidget(bar(3));
    for (var f = 0; f < 20; f++) {
      await tester.pump(const Duration(milliseconds: 16));
      expect(
        find.byIcon(Icons.videocam).evaluate().length,
        lessThanOrEqualTo(filledVideo),
      );
    }
  });

  testWidgets('reversing the tabs into RTL never crossfades another icon', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const icons = [
      (Icons.camera_alt, 'Photo'),
      (Icons.videocam, 'Video'),
      (Icons.mic, 'Audio'),
      (Icons.star, 'Stars'),
    ];
    // The studio's leading action button: the list reversed, the bar in RTL.
    Widget bar(bool leading) {
      final items = [
        for (final (icon, label) in icons)
          liquid.GlassTabItem(icon: Icon(icon), label: label),
      ];
      return MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.bottomCenter,
            child: Directionality(
              textDirection: leading ? TextDirection.rtl : TextDirection.ltr,
              child: liquid.GlassTabBar(
                selectedIndex: leading ? 3 : 0,
                onSelected: (_) {},
                search: const liquid.GlassTabItem(
                  icon: Icon(Icons.search),
                  label: 'Search',
                ),
                items: leading ? items.reversed.toList() : items,
              ),
            ),
          ),
        ),
      );
    }

    await tester.pumpWidget(bar(false));
    await tester.pumpAndSettle();
    final base = {
      for (final (icon, _) in icons) icon: find.byIcon(icon).evaluate().length,
    };
    for (final leading in [true, false]) {
      await tester.pumpWidget(bar(leading));
      for (var f = 0; f < 20; f++) {
        await tester.pump(const Duration(milliseconds: 16));
        for (final (icon, _) in icons) {
          expect(find.byIcon(icon).evaluate().length, base[icon]);
        }
      }
      await tester.pumpAndSettle();
    }
  });

  testWidgets('the held search circle swells with its symbol and lets go', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    var searched = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.bottomCenter,
            child: liquid.GlassTabBar(
              selectedIndex: 0,
              onSelected: (i) => searched += i == 2 ? 1 : 0,
              search: const liquid.GlassTabItem(
                icon: Icon(Icons.search),
                label: 'Search',
              ),
              items: const [
                liquid.GlassTabItem(icon: Icon(Icons.home), label: 'Home'),
                liquid.GlassTabItem(icon: Icon(Icons.star), label: 'Stars'),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final Offset at = tester.getCenter(find.byIcon(Icons.search));
    final gesture = await tester.startGesture(at);
    for (var f = 0; f < 20; f++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    await gesture.moveBy(const Offset(0, -30));
    for (var f = 0; f < 10; f++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    await gesture.moveBy(const Offset(0, 30));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(searched, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Navigation resets pages and separates the bar studio', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const Gallery());
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Navigation'));
    await tester.tap(
      find.ancestor(
        of: find.text('Navigation'),
        matching: find.byType(NeoButton),
      ),
    );
    final entry = find.byKey(const ValueKey('bar-fade'));
    for (int i = 0; i < 40 && entry.evaluate().isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(entry, findsOneWidget);
    double travel(Finder f) =>
        tester.widget<Transform>(f).transform.getTranslation().y;
    await tester.pump(const Duration(milliseconds: 300));
    expect(travel(entry), greaterThan(0));
    await tester.pumpAndSettle();
    expect(travel(entry), 0);
    // Liquidum's glass must not sit in a save layer (an Opacity at 1 adds
    // none).
    expect(
      tester
          .widgetList<Opacity>(
            find.ancestor(
              of: find.byType(liquid.GlassTabBar),
              matching: find.byType(Opacity),
            ),
          )
          .every((o) => o.opacity == 1),
      isTrue,
    );
    final bar = find.byType(liquid.GlassTabBar);
    expect(find.byType(NeoTabScaffold), findsOneWidget);
    expect(bar, findsOneWidget);
    final list = find.byKey(const ValueKey('Explore'));
    await tester.drag(list, const Offset(0, -170));
    await tester.pumpAndSettle();
    expect(tester.widget<liquid.GlassTabBar>(bar).minimized, isTrue);
    await tester.drag(list, const Offset(0, 55));
    await tester.pumpAndSettle();
    expect(tester.widget<liquid.GlassTabBar>(bar).minimized, isFalse);
    final y = tester.getTopLeft(find.text('Iris')).dy;
    Future<void> select(int index) async {
      final rect = tester.getRect(bar);
      await tester.tapAt(
        Offset(rect.left + rect.width * (index + .5) / 3, rect.center.dy),
      );
      await tester.pumpAndSettle();
      expect(tester.widget<liquid.GlassTabBar>(bar).selectedIndex, index);
    }

    await select(1);
    await select(0);
    expect(tester.getTopLeft(find.text('Iris')).dy, greaterThan(y));
    await tester.tap(find.text('Iris'));
    await tester.pumpAndSettle();
    expect(find.text('Tap Explore again to return'), findsOneWidget);
    await select(1);
    await tester.tap(find.text('Sunrise'));
    await tester.pumpAndSettle();
    await select(0);
    expect(find.text('Tap Explore again to return'), findsNothing);
    await select(0);
    expect(find.text('Tap Explore again to return'), findsNothing);
    await select(1);
    expect(find.text('Tap Day again to return'), findsNothing);
    expect(tester.widget<liquid.GlassTabBar>(bar).glassColor, isNull);
    await select(2);
    expect(tester.widget<liquid.GlassTabBar>(bar).glassColor, isNotNull);
    expect(tester.widget<liquid.GlassTabBar>(bar).labelStyle?.fontSize, 12);
    await tester.tap(find.text('Tab bar'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    expect(find.byType(liquid.GlassTabBar), findsNWidgets(2));
    for (int i = 0; i < 10; i++) {
      expect(
        find.ancestor(
          of: find.byType(liquid.GlassTabBar),
          matching: find.byType(ImageFiltered),
        ),
        findsNothing,
      );
      await tester.pump(const Duration(milliseconds: 16));
    }
    await tester.pumpAndSettle();
    expect(find.byType(NeoTabScaffold), findsNothing);
    expect(tester.widget<liquid.GlassTabBar>(bar).selectedIndex, 0);
    expect(find.text('Tab bar studio'), findsOneWidget);
    await select(1);
    expect(find.textContaining('Selections: 1'), findsOneWidget);
    await tester.tap(find.text('2'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(NeoSwitch).last);
    await tester.pumpAndSettle();
    final search = find.bySemanticsLabel('Search tabs');
    expect(search, findsOneWidget);
    await tester.tap(find.text('Left'));
    await tester.pumpAndSettle();
    expect(tester.getCenter(bar).dx, lessThan(tester.getCenter(search).dx));
    await tester.tapAt(tester.getCenter(search));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Pho');
    await tester.pumpAndSettle();
    await tester.tap(find.byType(ListTile).first);
    await tester.pumpAndSettle();
    expect(tester.widget<liquid.GlassTabBar>(bar).selectedIndex, 0);
    await tester.tap(find.text('Right'));
    await tester.pumpAndSettle();
    expect(tester.getCenter(bar).dx, greaterThan(tester.getCenter(search).dx));
    await tester.tap(find.byType(NeoSwitch).last);
    await tester.pumpAndSettle();
    expect(search, findsNothing);
    await tester.tap(find.text('Center'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(NeoSwitch).last);
    await tester.pumpAndSettle();
    Future<void> action(int index, String name) async {
      await tester.tap(find.text(name).first);
      await tester.pumpAndSettle();
      await tester.tapAt(
        tester.getCenter(
          find.bySemanticsLabel(
            const [
              'Search tabs',
              'Add tab',
              'Next tab',
              'Reset settings',
            ][index],
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    await action(1, 'Add');
    expect(tester.widget<liquid.GlassTabBar>(bar).items.length, 3);
    await action(2, 'Next');
    expect(tester.widget<liquid.GlassTabBar>(bar).selectedIndex, 0);
    await action(3, 'Reset');
    expect(find.bySemanticsLabel('Reset settings'), findsNothing);
    for (final count in ["5", "2", "4", "3"]) {
      await tester.tap(find.text(count).first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 48));
      expect(bar, findsOneWidget);
    }
    await tester.pumpAndSettle();
    expect(tester.widget<liquid.GlassTabBar>(bar).items.length, 3);
    await tester.pumpAndSettle();
    await tester.tap(find.text('5'));
    await tester.pumpAndSettle();
    expect(tester.widget<liquid.GlassTabBar>(bar).items.length, 5);
    await tester.tap(find.byType(NeoSwitch).last);
    await tester.pumpAndSettle();
    for (final pos in ['Right', 'Left', 'Center']) {
      await tester.tap(find.text(pos));
      await tester.pumpAndSettle();
      final rect = tester.getRect(bar);
      expect(rect.height, 62);
      final left = rect.left + (pos == 'Right' ? 70 : 0);
      for (int i = 0; i < 5; i++) {
        await tester.tapAt(
          Offset(left + (rect.width - 70) * (i + .5) / 5, rect.center.dy),
        );
        await tester.pumpAndSettle();
        expect(find.textContaining('${i + 1} / 5'), findsOneWidget);
      }
    }
    await tester.tap(find.byType(NeoSwitch).last);
    await tester.pumpAndSettle();
    // Four or more tabs fill the width, as UIKit's bar does: Position has
    // nothing to move.
    final full = tester.getRect(bar);
    await tester.tap(find.text('Left'));
    await tester.pumpAndSettle();
    expect(tester.getRect(bar), full);
    await tester.tap(find.text('Center'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('3').first);
    await tester.pumpAndSettle();
    expect(tester.getRect(bar).width, lessThan(full.width));
    final center = tester.getCenter(bar).dx;
    await tester.tap(find.text('Left'));
    await tester.pumpAndSettle();
    expect(tester.getCenter(bar).dx, lessThan(center));
    await tester.tap(find.text('Right'));
    await tester.pumpAndSettle();
    expect(tester.getCenter(bar).dx, greaterThan(center));
    await tester.tap(find.byType(NeoSwitch).first);
    await tester.pumpAndSettle();
    expect(
      tester.widget<liquid.GlassTabBar>(bar).items.first.showLabel,
      isFalse,
    );
    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();
    expect(tester.widget<liquid.GlassTabBar>(bar).items.length, 3);
    expect(tester.getCenter(bar).dx, closeTo(center, 1));
    await tester.tap(find.text('Tab scaffold'));
    await tester.pumpAndSettle();
    expect(tester.widget<liquid.GlassTabBar>(bar).selectedIndex, 2);
    await select(1);
    expect(find.text('Tap Day again to return'), findsNothing);
    expect(tester.widget<liquid.GlassTabBar>(bar).glassColor, isNull);
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'one preview surface survives rapid style changes and scrolling',
    (tester) async {
      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const Gallery());
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Buttons'));
      await tester.tap(
        find.ancestor(
          of: find.text('Buttons'),
          matching: find.byType(NeoButton),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(StretchingOverscrollIndicator), findsNothing);
      final preview = find.byKey(const ValueKey('button-preview'));
      final demo = find.descendant(
        of: preview,
        matching: find.byType(NeoButton),
      );
      for (final style in [
        NeoButtonStyle.prominentGlass,
        NeoButtonStyle.clearGlass,
        NeoButtonStyle.glass,
      ]) {
        final item = find
            .byWidgetPredicate(
              (w) => w is NeoButton && w.style == style && w.icon == null,
            )
            .last;
        await tester.ensureVisible(item);
        await tester.pump();
        await tester.tap(item);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 35));
        expect(demo, findsOneWidget);
        expect(tester.widget<NeoButton>(demo).style, style);
      }
      await tester.fling(
        find.byType(ListView).last,
        const Offset(0, 500),
        1400,
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(preview);
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: demo, matching: find.byType(liquid.GlassButton)),
        findsOneWidget,
      );
      for (final dy in [-1600.0, 1600.0]) {
        await tester.fling(find.byType(ListView).last, Offset(0, dy), 2600);
        await tester.pumpAndSettle();
        expect(find.byType(StretchingOverscrollIndicator), findsNothing);
      }
      await tester.tap(
        find
            .descendant(
              of: find.byType(NeoNavigationBar),
              matching: find.byType(NeoButton),
            )
            .hitTestable()
            .first,
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 64));
      expect(
        tester
            .widgetList<SnapshotWidget>(find.byType(SnapshotWidget))
            .any((w) => w.controller.allowSnapshotting),
        isTrue,
      );
      await tester.pumpAndSettle();
      expect(find.text('Display settings'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('event controls update the preview and reset', (tester) async {
    await tester.pumpWidget(const Gallery());
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Controls'));
    await tester.tap(
      find.ancestor(
        of: find.text('Controls'),
        matching: find.byType(NeoButton),
      ),
    );
    await tester.pumpAndSettle();
    final stepper = tester.getRect(find.byType(NeoStepper));
    await tester.tapAt(stepper.centerRight - const Offset(16, 0));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 65));
    expect(
      tester
          .widgetList<AnimatedScale>(
            find.descendant(
              of: find.byType(NeoStepper),
              matching: find.byType(AnimatedScale),
            ),
          )
          .any((a) => a.scale > 1),
      isTrue,
    );
    await tester.pumpAndSettle();
    expect(find.text('Guests · 3'), findsOneWidget);
    final minus = stepper.centerLeft + const Offset(15, 0);
    final hold = await tester.startGesture(minus);
    await tester.pump(const Duration(milliseconds: 550));
    await tester.pump(const Duration(milliseconds: 160));
    await hold.up();
    await tester.pumpAndSettle();
    expect(find.text('Guests · 1'), findsOneWidget);
    await tester.tapAt(minus);
    await tester.pumpAndSettle();
    expect(find.text('Guests · 1'), findsOneWidget);
    await tester.tapAt(stepper.centerRight - const Offset(16, 0));
    await tester.pumpAndSettle();
    final slider = find.byType(NeoSlider);
    expect(tester.widget<NeoSlider>(slider).divisions, 4);
    final rect = tester.getRect(slider);
    for (final i in [0, 1, 2, 3, 4, 1]) {
      await tester.tapAt(
        Offset(rect.left + 2 + (rect.width - 4) * i / 4, rect.center.dy),
      );
      await tester.pumpAndSettle();
      expect(tester.widget<NeoSlider>(slider).value, 15 * i);
      final thumb = find.byKey(const ValueKey('slider-thumb-surface'));
      if (i == 0) expect(tester.getTopLeft(thumb).dx, closeTo(rect.left, .1));
      if (i == 4) expect(tester.getTopRight(thumb).dx, closeTo(rect.right, .1));
      for (var j = 0; j < 5; j++) {
        expect(
          tester
              .widget<AnimatedOpacity>(find.byKey(ValueKey('minute-tick-$j')))
              .opacity,
          j == i ? 0 : 1,
        );
      }
    }
    await tester.tapAt(rect.centerRight - const Offset(1, 0));
    await tester.pumpAndSettle();
    await tester.tap(
      find.ancestor(
        of: find.text('Reset event'),
        matching: find.byType(NeoButton),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 140));
    expect(
      tester
          .widgetList<MovingLens>(find.byType(MovingLens))
          .singleWhere((l) => l.slider)
          .pressed,
      greaterThan(.4),
    );
    await tester.pumpAndSettle();
    expect(tester.widget<NeoSlider>(slider).value, 15);
    final triggerRect = tester.getRect(find.text('Never'));
    await tester.tap(find.text('Never'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 32));
    final platter = find
        .ancestor(of: find.text('Weekly'), matching: find.byType(liquid.Glass))
        .first;
    final opening = tester.getRect(platter);
    expect(opening.width, greaterThan(opening.height));
    expect(opening.overlaps(triggerRect), isTrue);

    await tester.pump(const Duration(milliseconds: 120));
    expect(tester.binding.hasScheduledFrame, isTrue);
    await tester.pumpAndSettle();
    expect(find.text('Weekly'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pump();
    final label = find.byKey(const ValueKey('liquidum-anchor-label'));
    double alpha() => tester.widget<FadeTransition>(label).opacity.value;
    bool restored = false;
    var dimmed = false;
    for (var frame = 0; frame < 50; frame++) {
      await tester.pump(const Duration(milliseconds: 16));
      if (find.text('Weekly').evaluate().isNotEmpty) {
        expect(alpha(), 0);
        final group = tester.widget<liquid.GlassGroup>(
          find
              .ancestor(of: platter, matching: find.byType(liquid.GlassGroup))
              .first,
        );
        if (group.edgeStrength > 0 && group.edgeStrength < 1) dimmed = true;
      } else if (alpha() > 0 && alpha() < 1) {
        restored = true;
        break;
      }
    }
    expect(dimmed, isTrue);
    expect(restored, isTrue);
    await tester.pumpAndSettle();
    expect(alpha(), 1);
    expect(find.text('Weekly'), findsNothing);
    await tester.tap(find.text('Never'));
    await tester.pumpAndSettle();
    final highlight = find.byKey(const ValueKey('liquidum-selection'));
    final row1 = tester.getCenter(find.text('Daily'));
    final row2 = tester.getCenter(find.text('Weekly'));
    final touch = await tester.startGesture(row1);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 45));
    expect(tester.getCenter(highlight).dy, closeTo(row1.dy, 1));
    final opacityAnimation = tester
        .widget<FadeTransition>(
          find
              .ancestor(of: highlight, matching: find.byType(FadeTransition))
              .first,
        )
        .opacity;
    expect(opacityAnimation.value, inExclusiveRange(0, 1));
    await touch.moveTo(row2);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 28));
    expect(tester.getCenter(highlight).dy, inExclusiveRange(row1.dy, row2.dy));
    await tester.pump(const Duration(milliseconds: 240));
    expect(
      tester.getCenter(highlight).dy,
      closeTo(tester.getCenter(find.text('Weekly')).dy, 1),
    );
    await touch.up();
    await tester.pumpAndSettle();
    expect(find.textContaining('Repeat: Weekly'), findsOneWidget);
    final finger = await tester.startGesture(
      tester.getCenter(find.text('Weekly')),
    );
    await tester.pumpAndSettle();
    await finger.moveTo(tester.getCenter(find.text('Monthly')));
    await tester.pump(const Duration(milliseconds: 120));
    await finger.up();
    await tester.pumpAndSettle();
    expect(find.textContaining('Repeat: Monthly'), findsOneWidget);
    final trigger = tester.getCenter(find.text('Monthly'));
    await tester.tapAt(trigger);
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    await tester.tapAt(trigger);
    await tester.pumpAndSettle();
    expect(find.text('Never'), findsOneWidget);
    await tester.tapAt(const Offset(8, 80));
    await tester.pumpAndSettle();
    expect(find.text('Never'), findsNothing);
    expect(find.textContaining('Repeat: Monthly'), findsOneWidget);
    await tester.tap(find.text('Event color'));
    await tester.pumpAndSettle();
    expect(find.text('Spectrum'), findsWidgets);
    final title = find.text('Event color').last;
    final top = tester.getTopLeft(title);
    final add = find.bySemanticsLabel('Add to saved colours');
    expect(add, findsOneWidget);
    expect(
      tester.getRect(add).right,
      lessThan(
        tester.view.physicalSize.width / tester.view.devicePixelRatio - 8,
      ),
    );
    final swatch = find.byKey(const ValueKey('current-colour'));
    await tester.ensureVisible(swatch);
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(title), top);
    expect(
      tester.getBottomLeft(swatch).dy,
      lessThanOrEqualTo(
        tester.view.physicalSize.height / tester.view.devicePixelRatio,
      ),
    );

    final strip = find.ancestor(
      of: find.text('Grid').first,
      matching: find.byWidgetPredicate(
        (w) => w is liquid.GlassSegmentedControl,
      ),
    );
    expect(
      tester.widget<liquid.GlassSegmentedControl>(strip).children.length,
      3,
    );
    expect(find.text('100%'), findsOneWidget);
    final opacity = find.byWidgetPredicate(
      (w) => w.runtimeType.toString() == 'ColorChannelSlider',
    );
    final bounds = tester.getRect(opacity);
    await tester.tapAt(bounds.centerLeft + Offset(bounds.width * .25, 0));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    double channel() => (tester.widget(opacity) as dynamic).value as double;
    expect(channel(), inExclusiveRange(.25, 1));
    await tester.pumpAndSettle();
    expect(channel(), closeTo(.25, .08));
    await tester.tap(find.text('Sliders').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('Hex Color'), findsWidgets);
    await tester.tap(find.text('Spectrum').last);
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.byType(NeoSwitch));
    await tester.pumpAndSettle();
    expect(find.byType(NeoSlider), findsNothing);
    await tester.tap(
      find.ancestor(
        of: find.text('Reset event'),
        matching: find.byType(NeoButton),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(NeoSlider), findsOneWidget);
    expect(find.text('Guests · 2'), findsOneWidget);
  });
  testWidgets(
    'button gallery opens on demand and responds to style, size and group actions',
    (tester) async {
      tester.view.physicalSize = const Size(360, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const Gallery());
      await tester.pumpAndSettle();
      expect(find.byType(NeoGlassButtonGroup), findsNothing);
      await tester.ensureVisible(find.text('Buttons'));
      // Read where the home rests once the scroll has settled.
      await tester.pumpAndSettle();
      final homePosition = tester.getCenter(find.text('Restore defaults'));
      await tester.tap(
        find.ancestor(
          of: find.text('Buttons'),
          matching: find.byType(NeoButton),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(NeoGlassButtonGroup), findsOneWidget);
      final prominent = find.text('Prominent');
      expect(prominent, findsOneWidget);
      final sample = find.ancestor(
        of: prominent,
        matching: find.byType(NeoButton),
      );
      expect(tester.widget<NeoButton>(sample).leading, isNull);
      final box = tester.getSize(sample);
      expect(box.width / box.height, closeTo(6.65, .05));
      final heart = find.ancestor(
        of: find.byIcon(Icons.favorite_border),
        matching: find.byType(NeoButton),
      );
      final finger = await tester.startGesture(tester.getCenter(heart));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final matrix = tester
          .widget<Transform>(
            find.descendant(of: heart, matching: find.byType(Transform)).first,
          )
          .transform;
      expect(matrix.storage[0], inExclusiveRange(1, 1.13));
      expect(matrix.storage[13], equals(0));
      await finger.up();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 95));
      final fill = find
          .ancestor(
            of: find.byIcon(Icons.favorite),
            matching: find.byType(FadeTransition),
          )
          .first;
      expect(
        tester.widget<FadeTransition>(fill).opacity.value,
        closeTo(.5, .05),
      );
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.favorite_border), findsNothing);
      expect(find.byIcon(Icons.favorite), findsOneWidget);
      final middle = await tester.startGesture(
        tester.getCenter(find.byIcon(Icons.unfold_more)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      final group = find.byType(NeoGlassButtonGroup);
      expect(
        find.descendant(of: group, matching: find.byType(liquid.GlassGroup)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: group, matching: find.byType(liquid.GlassButton)),
        findsNWidgets(3),
      );
      final pressed = find.ancestor(
        of: find.byIcon(Icons.unfold_more),
        matching: find.byType(NeoButton),
      );
      final transform = tester.widget<Transform>(
        find.descendant(of: pressed, matching: find.byType(Transform)).first,
      );
      expect(transform.transform.storage[0], greaterThan(1));
      await middle.up();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 210));
      expect(
        tester
            .widget<NeoGlassButtonGroup>(find.byType(NeoGlassButtonGroup))
            .gap,
        greaterThan(30),
      );
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<NeoGlassButtonGroup>(find.byType(NeoGlassButtonGroup))
            .gap,
        30,
      );
      await tester.tap(
        find.ancestor(
          of: find.byIcon(Icons.unfold_less),
          matching: find.byType(NeoButton),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.ancestor(
          of: find.byIcon(Icons.chevron_right),
          matching: find.byType(NeoButton),
        ),
      );
      await tester.pump();
      Color cardStart() {
        final box = tester.widget<DecoratedBox>(
          find
              .ancestor(
                of: find.text('Sunset'),
                matching: find.byType(DecoratedBox),
              )
              .first,
        );
        return (box.decoration as BoxDecoration).gradient!.colors.first;
      }

      final before = cardStart();
      await tester.pump(const Duration(milliseconds: 160));
      final mid = cardStart();
      await tester.pumpAndSettle();
      expect(mid, isNot(before));
      expect(mid, isNot(cardStart()));
      expect(find.text('Sunset'), findsOneWidget);
      final oldSize = tester.widget<Text>(find.text('Plain')).style!.fontSize!;
      await tester.tap(find.text('XL'));
      await tester.pump();
      expect(find.text('Plain'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(
        tester.widget<Text>(find.text('Plain')).style!.fontSize!,
        greaterThan(oldSize),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Tinted'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.ancestor(
          of: find.text('Tinted'),
          matching: find.byType(NeoButton),
        ),
      );
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView).last, const Offset(0, 280));
      await tester.pumpAndSettle();
      expect(find.text('Pressed · Tinted'), findsOneWidget);
      final preview = find.byKey(const ValueKey('button-preview'));
      await tester.ensureVisible(preview);
      await tester.pumpAndSettle();
      final demo = find.descendant(
        of: preview,
        matching: find.byType(NeoButton),
      );
      expect(tester.widget<NeoButton>(demo).style, NeoButtonStyle.tinted);
      final swatch = find.bySemanticsLabel('Gradient 2');
      await tester.tap(swatch);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final orbs = find.descendant(
        of: preview,
        matching: find.byWidgetPredicate(
          (w) => w is CustomPaint && w.key is ValueKey<int>,
        ),
      );
      expect(orbs, findsNWidgets(2));
      await tester.pumpAndSettle();
      expect(orbs, findsOneWidget);
      await tester.tap(demo);
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView).last, const Offset(0, 580));
      await tester.pumpAndSettle();
      final material = find.descendant(
        of: sample,
        matching: find.byType(liquid.GlassGroup),
      );
      final groupBefore = tester.element(material);
      await tester.tap(find.byType(NeoSwitch));
      await tester.pumpAndSettle();
      expect(tester.element(material), same(groupBefore));
      expect(
        tester
            .widgetList<NeoButton>(find.byType(NeoButton))
            .where((b) => b.onPressed == null),
        hasLength(10),
      );
      await tester.tap(
        find
            .descendant(
              of: find.byType(NeoNavigationBar),
              matching: find.byType(NeoButton),
            )
            .hitTestable()
            .first,
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 80));
      expect(tester.getCenter(find.text('Restore defaults')), homePosition);
      await tester.pumpAndSettle();
      expect(find.byType(NeoGlassButtonGroup), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('held slider retains the pointer outside Title size', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 540);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const Gallery());
    await tester.pumpAndSettle();
    final slider = find.byType(NeoSlider);
    final start = tester.getCenter(slider);
    final g = await tester.startGesture(start);
    await tester.pump(const Duration(milliseconds: 350));
    await g.moveBy(const Offset(0, -100));
    await tester.pump();
    await g.moveBy(const Offset(70, 0));
    await tester.pump();
    expect(tester.widget<NeoSlider>(slider).value, greaterThan(36));
    await g.moveBy(const Offset(-140, 0));
    await tester.pump();
    expect(tester.widget<NeoSlider>(slider).value, lessThan(36));
    expect(tester.getCenter(slider), start);
    await g.up();
    await tester.pumpAndSettle();
  });
  testWidgets('Appearance moves to slot centers despite hold jitter', (
    tester,
  ) async {
    await tester.pumpWidget(const Gallery());
    await tester.pumpAndSettle();
    final control = find.byType(NeoSegmentedControl);
    final indicator = find
        .descendant(of: control, matching: find.byType(Transform))
        .first;
    double x() => tester.getCenter(indicator).dx;
    final start = x();
    final auto = tester.getCenter(find.text('Auto'));
    final finger = await tester.startGesture(auto + const Offset(28, 0));
    await tester.pump();
    await finger.moveBy(const Offset(-2, 0));
    await tester.pump(const Duration(milliseconds: 55));
    expect(x(), inExclusiveRange(start, auto.dx));
    await tester.pumpAndSettle();
    expect(x(), closeTo(auto.dx, 1));
    await finger.moveBy(const Offset(-10, 0));
    await tester.pump();
    expect(x(), closeTo(auto.dx, 1));
    await finger.cancel();
    await tester.pumpAndSettle();
    expect(x(), closeTo(start, 1));
    await tester.tap(find.text('Dark'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    expect(
      x(),
      inExclusiveRange(start, tester.getCenter(find.text('Dark')).dx),
    );
    await tester.pumpAndSettle();
  });
  testWidgets(
    'switch stays expanded during travel and settles before changing mode',
    (tester) async {
      await tester.pumpWidget(const Gallery());
      await tester.pumpAndSettle();
      final lens = find.descendant(
        of: find.byType(NeoSwitch),
        matching: find.byType(MovingLens),
      );
      await tester.tap(find.byType(NeoSwitch));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      expect(tester.widget<MovingLens>(lens).pressed, greaterThan(.65));
      expect(
        tester.widget<NeoTheme>(find.byType(NeoTheme).first).glassEnabled,
        isTrue,
      );
      await tester.pumpAndSettle();
      expect(tester.widget<MovingLens>(lens).pressed, closeTo(0, .01));
      expect(
        tester.widget<NeoTheme>(find.byType(NeoTheme).first).glassEnabled,
        isFalse,
      );
    },
  );
  testWidgets('tap edges, animate across track and drag after holding', (
    tester,
  ) async {
    await tester.pumpWidget(const Gallery());
    await tester.pumpAndSettle();
    final slider = find.byType(NeoSlider);
    final rect = tester.getRect(slider);
    double value() => tester.widget<NeoSlider>(slider).value;
    await tester.tapAt(rect.centerLeft + const Offset(1, 9));
    await tester.pumpAndSettle();
    expect(value(), 24);
    await tester.tapAt(rect.centerRight - const Offset(1, 8));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    final lens = find.descendant(of: slider, matching: find.byType(MovingLens));
    expect(tester.getCenter(lens).dx, closeTo(rect.center.dx, 30));
    expect(tester.widget<MovingLens>(lens).pressed, greaterThan(.7));
    await tester.pumpAndSettle();
    expect(value(), 48);
    final finger = await tester.startGesture(tester.getCenter(lens));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await finger.moveBy(const Offset(-8, 0));
    await tester.pump();
    expect(value(), lessThan(48));
    await finger.up();
    await tester.pumpAndSettle();
  });
  testWidgets(
    'Android gallery changes size, rendering preference and brightness',
    (tester) async {
      tester.view.physicalSize = const Size(360, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const Gallery());
      await tester.pump(const Duration(milliseconds: 300));
      expect(
        tester.widget<NeoTheme>(find.byType(NeoTheme).first).glassEnabled,
        isTrue,
      );
      await tester.tap(find.text('Auto'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
        ThemeMode.system,
      );
      await tester.drag(find.byType(NeoSlider), const Offset(-50, 0));
      await tester.pumpAndSettle();
      expect(
        tester.widget<NeoSlider>(find.byType(NeoSlider)).value,
        lessThan(36),
      );
      await tester.tap(find.byType(NeoSwitch));
      await tester.pump();
      expect(
        tester.widget<NeoTheme>(find.byType(NeoTheme).first).glassEnabled,
        isTrue,
      );
      await tester.pumpAndSettle();
      expect(
        tester.widget<NeoTheme>(find.byType(NeoTheme).first).glassEnabled,
        isFalse,
      );
      await tester.drag(find.byType(NeoSlider), const Offset(100, 0));
      await tester.pump();
      expect(find.text('NeoUI'), findsAtLeastNWidgets(2));
      await tester.pumpAndSettle();
      expect(
        tester.widget<Text>(find.text('NeoUI')).style!.fontFamily,
        'SFRounded',
      );
      expect(
        tester.widget<Text>(find.text('NeoUI')).style!.fontSize,
        greaterThan(36),
      );
      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
        ThemeMode.dark,
      );
      await tester.tap(
        find.ancestor(
          of: find.text('Restore defaults'),
          matching: find.byType(NeoButton),
        ),
      );
      final from = tester.widget<NeoSlider>(find.byType(NeoSlider)).value;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      expect(
        tester.widget<NeoSlider>(find.byType(NeoSlider).last).value,
        inExclusiveRange(36, from),
      );
      await tester.pumpAndSettle();
      expect(tester.widget<NeoSlider>(find.byType(NeoSlider)).value, 36);
      expect(tester.takeException(), isNull);
    },
  );
}
