import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neoui/neoui.dart';
import 'package:neoui_gallery/main.dart';
import 'package:neoui_gallery/menus.dart';

Widget _app(Widget child) => MaterialApp(
  home: NeoTheme(child: NeoButtonSurface(child: child)),
);

Finder _button(String label) =>
    find.ancestor(of: find.text(label), matching: find.byType(NeoButton));

void main() {
  testWidgets('the gallery pushes Menus & sheets with its slide', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const Gallery());
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Menus & sheets'));
    await tester.tap(_button('Menus & sheets'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    // Mid-push: the page is on its way in, not jumped into place.
    expect(find.byType(MenusPage), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('Hold me'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('every demo opens, reports its choice and closes', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app(const MenusPage()));
    await tester.pumpAndSettle();

    // Context menu.
    final hold = await tester.startGesture(
      tester.getCenter(find.byKey(const ValueKey('context-card'))),
    );
    await tester.pump(const Duration(milliseconds: 900));
    await hold.up();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Copy'));
    await tester.pumpAndSettle();
    expect(find.text('Context menu: Copy'), findsOneWidget);

    // Menu button.
    await tester.tap(find.byType(NeoPopupMenuButton).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Date').last);
    await tester.pumpAndSettle();
    expect(find.text('Sorted by Date'), findsOneWidget);

    // Popover.
    await tester.ensureVisible(_button('Popover'));
    await tester.tap(_button('Popover'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Large'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.text('Popover: Large'), findsOneWidget);

    // Bottom sheet.
    await tester.tap(_button('Bottom sheet'));
    await tester.pumpAndSettle();
    expect(find.byType(NeoSheetGrabber), findsOneWidget);
    await tester.tap(_button('Add to album'));
    await tester.pumpAndSettle();
    expect(find.text('Bottom sheet: Added'), findsOneWidget);

    // Native sheet.
    await tester.tap(_button('Native sheet'));
    await tester.pumpAndSettle();
    expect(find.text('Photo options'), findsOneWidget);
    await tester.tap(find.text('Favorite'));
    await tester.pumpAndSettle();
    expect(find.text('Native sheet: Favorite'), findsOneWidget);

    // Toolbar page, and back.
    await tester.tap(_button('Toolbar page'));
    await tester.pumpAndSettle();
    expect(find.byType(NeoToolbar), findsOneWidget);
    expect(find.text('Note 1'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('New note'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(NeoToolbar), findsNothing);

    // Scroll edge: scrolling the list fades the top edge in.
    await tester.ensureVisible(find.byKey(const ValueKey('edge-list')));
    await tester.drag(
      find.byKey(const ValueKey('edge-list')),
      const Offset(0, -120),
    );
    await tester.pumpAndSettle();
    expect(find.byType(NeoScrollEdgeEffect), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });
}
