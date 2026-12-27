// Regression tests for the gallery bugs the audit found (v0.1.0-dev.45).
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neoui/neoui.dart';
import 'package:neoui_gallery/controls.dart';
import 'package:neoui_gallery/main.dart';
import 'package:neoui_gallery/menus.dart';

Future<void> _frames(WidgetTester tester, [int ms = 1200]) async {
  for (var t = 0; t < ms; t += 50) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Widget _app(Widget child, {TextDirection direction = TextDirection.ltr}) =>
    MaterialApp(
      builder: (context, c) => Directionality(
        textDirection: direction,
        child: NeoTheme(child: c!),
      ),
      home: child,
    );

void main() {
  testWidgets('switching to dark keeps the app (it used to remount it)', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 915) * 2.625;
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const Gallery());
    await _frames(tester, 1500);
    final NavigatorState before = Navigator.of(
      tester.element(find.text('Appearance')),
    );
    await tester.tap(find.text('Dark'));
    await _frames(tester);
    expect(before.mounted, isTrue);
    expect(Navigator.of(tester.element(find.text('Appearance'))), same(before));
    await tester.tap(find.text('Light'));
    await _frames(tester);
    expect(before.mounted, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Controls: the reminder toggles under reduced motion', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app(const ControlsPage()));
    await _frames(tester);
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.bySemanticsLabel('Reminder').last);
      await _frames(tester, 600);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('Toolbar page: notes come and go animated, grid switches', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app(const ToolbarDemoPage()));
    await _frames(tester);
    expect(find.byType(AnimatedList), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Delete'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    // Mid-way the removed note is still there, shrinking.
    expect(find.byType(SizeTransition), findsWidgets);
    await _frames(tester, 600);
    await tester.tap(find.bySemanticsLabel('More'));
    await _frames(tester);
    await tester.tap(find.text('View as grid'));
    await _frames(tester);
    expect(find.byType(AnimatedGrid), findsOneWidget);
    expect(find.byType(AnimatedList), findsNothing);
    // The bar paints its labels, so find the button by its spoken name.
    await tester.tap(find.bySemanticsLabel('New note'));
    await _frames(tester, 600);
    // The new note lands at the end of the grid, below the fold.
    await tester.scrollUntilVisible(
      find.text('Note 24'),
      300,
      scrollable: find.descendant(
        of: find.byType(AnimatedGrid),
        matching: find.byType(Scrollable),
      ),
    );
    expect(find.text('Note 24'), findsOneWidget);
    // Back to the list and to the grid again.
    for (final view in ['View as list', 'View as grid']) {
      await tester.tap(find.bySemanticsLabel('More'));
      await _frames(tester);
      await tester.tap(find.text(view));
      await _frames(tester);
    }
    await _frames(tester);
    expect(find.byType(AnimatedGrid), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Menus: the scroll edge demo mirrors right to left', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _app(const MenusPage(), direction: TextDirection.rtl),
    );
    await _frames(tester);
    final label = tester.getRect(find.text('Library'));
    final row = tester.getRect(find.text('Photo 1'));
    expect(label.right, greaterThan(300));
    expect(row.right, greaterThan(300));
  });
}
