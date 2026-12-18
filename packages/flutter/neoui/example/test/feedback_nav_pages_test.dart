import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neoui/neoui.dart';
import 'package:neoui_gallery/feedback.dart';
import 'package:neoui_gallery/main.dart';
import 'package:neoui_gallery/nav_extras.dart';

Widget _app(Widget child) => MaterialApp(
  home: NeoTheme(child: NeoButtonSurface(child: child)),
);

Finder _button(String label) =>
    find.ancestor(of: find.text(label), matching: find.byType(NeoButton));

Future<void> _settle(WidgetTester tester) async {
  for (int i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  for (final (section, page) in [
    ('Feedback & progress', FeedbackPage),
    ('Navigation extras', NavExtrasPage),
  ]) {
    testWidgets('the gallery pushes $section with its slide', (tester) async {
      tester.view.physicalSize = const Size(400, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const Gallery());
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text(section));
      await tester.tap(_button(section));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.byType(page), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.text(section), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('feedback demos respond', (tester) async {
    tester.view.physicalSize = const Size(420, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app(const FeedbackPage()));
    await tester.pumpAndSettle();

    await tester.tap(_button('Show toast'));
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Copied to clipboard'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
    expect(find.text('Copied to clipboard'), findsNothing);

    await tester.tap(_button('Advance 20%'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Now Playing'));
    await _settle(tester);
    expect(find.text('Midnight City'), findsOneWidget);
    expect(
      tester.getSize(find.byKey(const ValueKey('island'))).height,
      greaterThan(150),
    );
    await tester.tap(find.text('Collapse'));
    await _settle(tester);
    expect(tester.getSize(find.byKey(const ValueKey('island'))).height, 52);

    // The page control under the cards moves them.
    await tester.tapAt(
      tester.getCenter(find.byType(NeoPageControl).last) + const Offset(20, 0),
    );
    await tester.pumpAndSettle();
    expect(find.text('Desert'), findsOneWidget);

    // Indeterminate keeps animating; reduce motion is honored below.
    await tester.tap(
      find.descendant(
        of: find.ancestor(
          of: find.text('Indeterminate'),
          matching: find.byType(Row),
        ),
        matching: find.byType(NeoSwitch),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(tester.hasRunningAnimations, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('navigation extras demos respond', (tester) async {
    tester.view.physicalSize = const Size(420, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app(const NavExtrasPage()));
    await tester.pumpAndSettle();

    expect(find.byType(NeoSidebar), findsOneWidget);
    await tester.tap(find.text('Sent').first);
    await tester.pumpAndSettle();
    expect(find.text('Sent'), findsNWidgets(2));

    await tester.tap(find.text('Rail'));
    await tester.pumpAndSettle();
    expect(find.byType(NeoTabRail), findsOneWidget);
    expect(find.byType(NeoSidebar), findsNothing);

    // Off Apple platforms the native bar is NeoTabBar.
    expect(find.byType(NeoTabBarNative), findsOneWidget);

    await tester.tap(_button('Open detail'));
    await tester.pumpAndSettle();
    expect(find.text('Back'), findsOneWidget);
    await tester.tap(_button('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Open detail'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
