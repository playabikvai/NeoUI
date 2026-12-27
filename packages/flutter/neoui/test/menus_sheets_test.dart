// ignore_for_file: implementation_imports
import 'package:flutter_test/flutter_test.dart';
import 'package:neoui/src/engine/bars/scroll_edge.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neoui/neoui.dart';

Widget _app(Widget child) => MaterialApp(
  home: NeoTheme(child: Scaffold(body: child)),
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

void main() {
  testWidgets('context menu opens on a long press and fires the row', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    var copied = 0;
    var taps = 0;
    await tester.pumpWidget(
      _app(
        Center(
          child: NeoContextMenu(
            items: [
              NeoMenuItem(
                label: 'Copy',
                icon: const NeoIcon(NeoIcons.copy),
                onPressed: () => copied++,
              ),
              const NeoMenuItem.divider(),
              NeoMenuItem(label: 'Delete', destructive: true, onPressed: () {}),
            ],
            child: GestureDetector(
              onTap: () => taps++,
              child: const SizedBox(
                width: 120,
                height: 80,
                child: ColoredBox(color: Color(0xFF3366FF)),
              ),
            ),
          ),
        ),
      ),
    );
    // A short tap stays the child's own.
    await tester.tap(find.byType(ColoredBox).last);
    await tester.pumpAndSettle();
    expect(taps, 1);
    expect(find.text('Copy'), findsNothing);

    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(ColoredBox).last),
    );
    await tester.pump(const Duration(milliseconds: 900));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(find.text('Copy'), findsOneWidget);
    expect(find.text('Delete'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Copy')), findsWidgets);
    // The NeoIcon is drawn in the row.
    expect(find.byType(NeoIcon), findsOneWidget);
    await tester.tap(find.text('Copy'));
    await tester.pumpAndSettle();
    expect(copied, 1);
    expect(find.text('Copy'), findsNothing);
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('popup menu button opens its menu and closes on choice', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    String? chosen;
    await tester.pumpWidget(
      _app(
        Center(
          child: NeoPopupMenuButton(
            label: 'Sort',
            items: [
              NeoMenuItem(
                label: 'Name',
                checked: true,
                onPressed: () => chosen = 'Name',
              ),
              NeoMenuItem(label: 'Date', onPressed: () => chosen = 'Date'),
            ],
          ),
        ),
      ),
    );
    expect(find.bySemanticsLabel('Sort'), findsWidgets);
    await tester.tap(find.byType(NeoPopupMenuButton));
    await tester.pumpAndSettle();
    expect(find.text('Date'), findsOneWidget);
    await tester.tap(find.text('Date'));
    await tester.pumpAndSettle();
    expect(chosen, 'Date');
    expect(find.text('Date'), findsNothing);

    // An icon-only button is named for screen readers.
    await tester.pumpWidget(
      _app(
        Center(
          child: NeoPopupMenuButton.icon(
            icon: Icons.more_horiz,
            semanticLabel: 'More',
            items: [NeoMenuItem(label: 'Share', onPressed: () {})],
          ),
        ),
      ),
    );
    expect(find.bySemanticsLabel('More'), findsWidgets);
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('popover shows its content and completes with a value', (
    tester,
  ) async {
    final ctx = await _host(tester);
    final done = showNeoPopover<String>(
      context: ctx,
      builder: (c) => Padding(
        padding: const EdgeInsets.all(16),
        child: GestureDetector(
          onTap: () => Navigator.of(c).pop('picked'),
          child: const Text('Inside'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Inside'), findsOneWidget);
    await tester.tap(find.text('Inside'));
    await tester.pumpAndSettle();
    expect(await done, 'picked');
    expect(find.text('Inside'), findsNothing);

    // A tap outside dismisses it with null.
    final outside = NeoPopover.show<String>(
      context: ctx,
      builder: (_) => const Text('Again'),
    );
    await tester.pumpAndSettle();
    expect(find.text('Again'), findsOneWidget);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(await outside, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('bottom sheet rises, pops with a value and goes', (tester) async {
    final ctx = await _host(tester);
    final done = showNeoBottomSheet<int>(
      context: ctx,
      detents: const [NeoSheetDetent.medium],
      showGrabber: true,
      builder: (c) => Center(
        child: GestureDetector(
          onTap: () => Navigator.of(c).pop(7),
          child: const Text('Sheet body'),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    // Rising, not jumping: partway up after 120ms.
    final mid = tester.getTopLeft(find.text('Sheet body')).dy;
    await tester.pumpAndSettle();
    final end = tester.getTopLeft(find.text('Sheet body')).dy;
    expect(end, lessThan(mid));
    expect(find.byType(NeoSheetGrabber), findsOneWidget);
    await tester.tap(find.text('Sheet body'));
    await tester.pumpAndSettle();
    expect(await done, 7);
    expect(find.text('Sheet body'), findsNothing);

    final custom = NeoBottomSheet.show<void>(
      context: ctx,
      detents: const [NeoSheetDetent.height(240)],
      builder: (_) => const Text('Short'),
    );
    await tester.pumpAndSettle();
    expect(find.text('Short'), findsOneWidget);
    Navigator.of(ctx, rootNavigator: true).pop();
    await tester.pumpAndSettle();
    await custom;
    expect(find.text('Short'), findsNothing);
    expect(NeoSheetDetent.height(240), const NeoSheetDetent.height(240));
    expect(tester.takeException(), isNull);
  });

  testWidgets('native sheet lists rows and completes with the tapped row', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final ctx = await _host(tester);
    var wifi = 0;
    var done = 0;
    final result = NeoNativeSheet.show(
      context: ctx,
      title: 'Options',
      trailing: [
        NeoSheetButton(label: 'Done', bold: true, onPressed: () => done++),
      ],
      rows: [
        NeoSheetRow(
          title: 'Wi-Fi',
          subtitle: 'Home',
          icon: const NeoIcon(NeoIcons.house),
          onTap: () => wifi++,
        ),
        const NeoSheetRow(title: 'Version 1.0'),
      ],
    );
    await tester.pumpAndSettle();
    expect(find.text('Options'), findsOneWidget);
    expect(find.bySemanticsLabel('Wi-Fi, Home'), findsOneWidget);
    await tester.tap(find.text('Wi-Fi'));
    await tester.pumpAndSettle();
    expect(wifi, 1);
    expect((await result)?.title, 'Wi-Fi');
    expect(find.text('Options'), findsNothing);

    final again = NeoNativeSheet.show(
      context: ctx,
      title: 'Options',
      trailing: [NeoSheetButton(label: 'Done', onPressed: () => done++)],
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(done, 1);
    expect(await again, isNull);
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('date picker opens its calendar and reports the day', (
    tester,
  ) async {
    DateTime? picked;
    final day = DateTime(2026, 12, 18);
    await tester.pumpWidget(
      _app(
        Center(
          child: NeoDatePicker(
            value: day,
            semanticLabel: 'Trip date',
            onChanged: (d) => picked = d,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel(RegExp('Trip date')), findsWidgets);
    await tester.tap(find.byType(NeoDatePicker));
    await tester.pumpAndSettle();
    // The calendar is open: the 21st is a day to pick.
    expect(find.text('21'), findsOneWidget);
    await tester.tap(find.text('21'));
    await tester.pumpAndSettle();
    expect(picked?.day, 21);
    expect(picked?.month, 12);
    // A tap elsewhere folds it back.
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(find.text('21'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('scroll edge effect fades in once content scrolls under it', (
    tester,
  ) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      _app(
        Stack(
          children: [
            ListView(
              controller: controller,
              children: [
                for (var i = 0; i < 40; i++)
                  SizedBox(height: 60, child: Text('Row $i')),
              ],
            ),
            NeoScrollEdgeEffect(controller: controller, extent: 80),
            NeoScrollEdgeEffect(
              edge: NeoScrollEdge.bottom,
              controller: controller,
              style: NeoScrollEdgeStyle.dim,
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    List<ScrollEdgeEffect> fx() => tester
        .widgetList<ScrollEdgeEffect>(find.byType(ScrollEdgeEffect))
        .toList();
    // At the top: no top edge; more below: the bottom one dims.
    expect(fx().first.wash, 0);
    expect(fx().first.barAbove, isTrue);
    expect(fx().last.black, closeTo(0.25, 1e-6));
    controller.jumpTo(200);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    final mid = fx().first.wash;
    expect(mid, greaterThan(0));
    expect(mid, lessThan(0.8));
    await tester.pumpAndSettle();
    expect(fx().first.wash, closeTo(0.8, 1e-6));
    expect(fx().first.blur, closeTo(1, 1e-6));
    // Touches pass through to the list.
    await tester.tap(find.text('Row 4'));
    expect(tester.takeException(), isNull);
  });

  testWidgets('toolbar shows its bars and its items fire', (tester) async {
    final semantics = tester.ensureSemantics();
    var deleted = 0;
    var shared = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: NeoTheme(
          child: NeoToolbar(
            title: 'Notes',
            actions: [
              NeoBarItem(
                icon: Icons.more_horiz,
                semanticLabel: 'More',
                menu: [NeoMenuItem(label: 'Share', onPressed: () => shared++)],
              ),
            ],
            items: [
              NeoBarItem(
                icon: Icons.delete_outline,
                semanticLabel: 'Delete',
                onPressed: () => deleted++,
              ),
              const NeoBarItem.space(),
              NeoBarItem(label: 'Done', prominent: true, onPressed: () {}),
            ],
            child: ListView(
              children: [for (var i = 0; i < 30; i++) Text('Note $i')],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Notes'), findsWidgets);
    await tester.tap(find.bySemanticsLabel('Delete'));
    await tester.pumpAndSettle();
    expect(deleted, 1);
    await tester.tap(find.bySemanticsLabel('More'));
    await tester.pumpAndSettle();
    expect(find.text('Share'), findsOneWidget);
    await tester.tap(find.text('Share'));
    await tester.pumpAndSettle();
    expect(shared, 1);
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });
}
