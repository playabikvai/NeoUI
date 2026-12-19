// NeoNavigationBar, the tab rail's highlight, and a glass tab bar inside a
// scrolling list.

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neoui/neoui.dart';

Widget _app(Widget home, {TextDirection dir = TextDirection.ltr}) =>
    MaterialApp(
      theme: NeoTheme.appTheme(Brightness.light),
      builder: (context, child) => Directionality(
        textDirection: dir,
        child: NeoTheme(child: child!),
      ),
      home: home,
    );

class _Pusher extends StatelessWidget {
  const _Pusher(this.page);
  final Widget page;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: NeoButton(
        label: 'Open',
        onPressed: () =>
            Navigator.of(context)
                .push(MaterialPageRoute<void>(builder: (_) => page)),
      ),
    ),
  );
}

Finder get _back => find.descendant(
  of: find.byType(NeoNavigationBar),
  matching: find.byType(NeoButton),
);

void main() {
  final page = Scaffold(
    appBar: const NeoNavigationBar(title: 'Settings'),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (var i = 0; i < 40; i++)
          SizedBox(height: 60, child: Text('Row $i')),
      ],
    ),
  );

  testWidgets('NeoNavigationBar: back, centered title, no tint or jump', (
    tester,
  ) async {
    await tester.pumpWidget(_app(_Pusher(page)));
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    final bar = find.byType(NeoNavigationBar);
    expect(_back, findsOneWidget);
    final title = tester.getCenter(find.text('Settings'));
    expect(title.dx, closeTo(tester.getCenter(bar).dx, 1));
    final barSize = tester.getSize(bar);
    final rowTop = tester.getTopLeft(find.text('Row 0'));
    Color fill() => tester
        .widget<ColoredBox>(
          find.descendant(of: bar, matching: find.byType(ColoredBox)).first,
        )
        .color;
    final before = fill();

    // Scrolled under: the bar keeps its color and height; the content
    // under it stays where it starts.
    await tester.drag(find.byType(ListView), const Offset(0, -200));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(fill(), before);
    expect(tester.getSize(bar), barSize);
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, 400));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('Row 0')), rowTop);
    expect(fill(), before);
    expect(tester.takeException(), isNull);

    await tester.tap(_back);
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsNothing);
  });

  testWidgets('NeoNavigationBar has no back button on a first page', (
    tester,
  ) async {
    await tester.pumpWidget(_app(page));
    await tester.pumpAndSettle();
    expect(_back, findsNothing);
    expect(find.text('Settings'), findsOneWidget);
  });

  testWidgets('NeoNavigationBar back button leads in right to left', (
    tester,
  ) async {
    await tester.pumpWidget(_app(_Pusher(page), dir: TextDirection.rtl));
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    final bar = tester.getRect(find.byType(NeoNavigationBar));
    expect(tester.getCenter(_back).dx, greaterThan(bar.center.dx));
  });

  testWidgets('the rail highlight spans the rail, badge inside it', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: NeoTabRail(
              items: const [
                NeoTabItem(label: 'Inbox', icon: Icons.inbox, badge: '12'),
                NeoTabItem(label: 'Archive', icon: Icons.archive_outlined),
              ],
              showLabels: true,
              selectedIndex: 0,
              onSelected: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final rail = tester.getRect(find.byType(NeoTabRail));
    // Each stop is as wide as the rail's inside (its highlight is drawn
    // across it), not as wide as its icon or label.
    final stop = tester.getRect(
      find
          .ancestor(
            of: find.text('Inbox'),
            matching: find.byType(GestureDetector),
          )
          .first,
    );
    expect(stop.width, rail.width);
    final badge = tester.getRect(find.text('12'));
    expect(badge.left, greaterThan(rail.left + 6));
    expect(badge.right, lessThan(rail.right - 6));
    expect(badge.top, greaterThan(stop.top + 2));
  });

  testWidgets('a glass tab bar in a scrolling list repaints as it scrolls', (
    tester,
  ) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      _app(
        Scaffold(
          body: ListView(
            controller: controller,
            children: [
              const SizedBox(height: 300),
              SizedBox(
                height: 120,
                child: Stack(
                  children: [
                    Positioned(
                      left: 21,
                      right: 21,
                      bottom: 21,
                      child: NeoTabBar(
                        items: const [
                          NeoTabItem(label: 'Home', icon: Icons.home),
                          NeoTabItem(label: 'Browse', icon: Icons.grid_view),
                        ],
                        selectedIndex: 0,
                        onSelected: (_) {},
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 1200),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    RenderObject glassBar() {
      RenderObject? found;
      void visit(RenderObject o) {
        if (o.runtimeType.toString() == '_RenderGlassTabBar') found = o;
        o.visitChildren(visit);
      }

      visit(tester.renderObject(find.byType(NeoTabBar)));
      return found!;
    }

    expect(glassBar().debugNeedsPaint, isFalse);
    controller.jumpTo(80);
    // Its glass is placed on screen as it paints: it must paint again.
    expect(glassBar().debugNeedsPaint, isTrue);
    await tester.pump();
    expect(glassBar().debugNeedsPaint, isFalse);
    expect(tester.takeException(), isNull);
  });
}
