import 'package:flutter_test/flutter_test.dart';
import 'package:neoui/src/engine/liquidum.dart' as liquid;
import 'package:material_ui/material_ui.dart';
import 'package:neoui/neoui.dart';
import 'package:neoui_gallery/presentations.dart';

Widget _app(Widget child) => MaterialApp(home: NeoTheme(child: child));

Finder _button(String label) =>
    find.ancestor(of: find.text(label), matching: find.byType(NeoButton));

void main() {
  testWidgets('search filters with folding rows and brings in close', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app(const PresentationsPage()));
    await tester.pumpAndSettle();
    expect(find.byType(NeoSearchBar), findsOneWidget);
    expect(find.bySemanticsLabel('Close'), findsNothing);
    expect(find.byType(NeoMicGlyph), findsOneWidget);
    await tester.tap(find.byType(EditableText));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    // Halfway in, the close circle is growing, not jumping.
    final mid = tester.getSize(find.byType(liquid.Glass).first).width;
    await tester.pumpAndSettle();
    final end = tester.getSize(find.byType(liquid.Glass).first).width;
    expect(end, lessThan(mid));
    await tester.enterText(find.byType(EditableText), 'sun');
    await tester.pump(const Duration(milliseconds: 60));
    // Rows that don't match are folding, still on screen mid-way.
    expect(find.text('Harbor'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(tester.getSize(find.text('Harbor')).height, greaterThan(0));
    final harbor = find.ancestor(
      of: find.text('Harbor'),
      matching: find.byType(ClipRect),
    );
    expect(tester.getSize(harbor.first).height, 0);
    expect(tester.getSize(find.text('Sunrise')).height, greaterThan(0));
    await tester.tap(find.bySemanticsLabel('Clear'));
    await tester.pumpAndSettle();
    expect(find.byType(EditableText), findsOneWidget);
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).controller.text,
      '',
    );
    await tester.tap(find.bySemanticsLabel('Close').last);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('alerts and action sheets return the Neo action chosen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app(const PresentationsPage()));
    await tester.pumpAndSettle();

    await tester.tap(_button('Delete alert'));
    await tester.pumpAndSettle();
    expect(find.text('Delete photo?'), findsOneWidget);
    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();
    expect(find.text('Delete alert: Delete'), findsOneWidget);

    await tester.tap(_button('Alert'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('Alert: OK'), findsOneWidget);

    await tester.tap(_button('Action sheet'));
    await tester.pumpAndSettle();
    expect(find.text('Copy link'), findsOneWidget);
    await tester.tap(find.text('Copy link'));
    await tester.pumpAndSettle();
    expect(find.text('Action sheet: Copy link'), findsOneWidget);

    await tester.tap(_button('Alert with field'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText).last, 'Trip');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Renamed to "Trip"'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the search circle symbol stays a crisp, stretchable symbol', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        Scaffold(
          body: Align(
            alignment: Alignment.bottomCenter,
            child: NeoTabBar(
              items: const [
                NeoTabItem(label: 'Home', icon: Icons.home),
                NeoTabItem(label: 'Saved', icon: Icons.bookmark),
              ],
              search: const NeoTabItem(label: 'Add', icon: Icons.add),
              selectedIndex: 0,
              onSelected: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(NeoCrispIcon), findsOneWidget);
    await tester.pumpWidget(
      _app(
        Scaffold(
          body: Align(
            alignment: Alignment.bottomCenter,
            child: NeoTabBar(
              items: const [NeoTabItem(label: 'Home', icon: Icons.home)],
              search: const NeoTabItem(label: 'Search'),
              selectedIndex: 0,
              onSelected: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(liquid.BarGlyph), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
