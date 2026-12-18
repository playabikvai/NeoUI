// NeoUI's look lives in the package: with no styling, the components take
// the gallery's colors, fonts and motion from NeoTheme's defaults.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neoui/neoui.dart';

Widget _app(Widget child, {Brightness brightness = Brightness.light}) =>
    MaterialApp(
      theme: NeoTheme.appTheme(brightness),
      home: Scaffold(body: Center(child: child)),
    );

void main() {
  test('appTheme is the gallery palette', () {
    final light = NeoTheme.appTheme(Brightness.light);
    final dark = NeoTheme.appTheme(Brightness.dark);
    expect(light.colorScheme.primary, const Color(0xff007aff));
    expect(dark.colorScheme.primary, const Color(0xff0a84ff));
    expect(light.scaffoldBackgroundColor, const Color(0xfff2f2f7));
    expect(dark.scaffoldBackgroundColor, const Color(0xff000000));
    expect(light.colorScheme.surface, Colors.white);
    expect(dark.colorScheme.surface, const Color(0xff1c1c1e));
    final fonts = NeoTheme.appTheme(
      Brightness.light,
      fonts: const NeoFonts(family: 'A', fallback: ['B']),
    );
    expect(fonts.textTheme.bodyMedium!.fontFamily, 'A');
    expect(
      NeoTheme.appTheme(
        Brightness.light,
        colors: const NeoColors(accent: Color(0xff123456)),
      ).colorScheme.primary,
      const Color(0xff123456),
    );
  });

  test('the accent defaults to iOS system blue and stays overridable', () {
    expect(const NeoColors().accentFor(Brightness.light), NeoColors.systemBlue);
    expect(
      const NeoColors().accentFor(Brightness.dark),
      NeoColors.systemBlueDark,
    );
    expect(
      const NeoColors(accent: Color(0xffff0000)).accentFor(Brightness.dark),
      const Color(0xffff0000),
    );
  });

  testWidgets('a nested NeoTheme keeps the outer glass setting', (
    tester,
  ) async {
    late NeoThemeData inner, forced;
    await tester.pumpWidget(
      _app(
        NeoTheme(
          glassEnabled: false,
          child: NeoTheme(
            colors: const NeoColors(accent: Color(0xff00ff00)),
            child: Builder(
              builder: (c) {
                inner = NeoTheme.of(c);
                return NeoTheme(
                  glassEnabled: true,
                  child: Builder(
                    builder: (c) {
                      forced = NeoTheme.of(c);
                      return const SizedBox();
                    },
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
    expect(inner.glassEnabled, isFalse);
    expect(inner.colors.accent, const Color(0xff00ff00));
    expect(forced.glassEnabled, isTrue);
    expect(forced.colors.accent, const Color(0xff00ff00));
  });

  testWidgets('segmented control labels draw in NeoTheme fonts', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: NeoTheme(
          fonts: const NeoFonts(family: 'NeoTestFont'),
          child: Scaffold(
            body: Center(
              child: NeoSegmentedControl(
                labels: const ['One', 'Two'],
                selectedIndex: 0,
                onChanged: (_) {},
              ),
            ),
          ),
        ),
      ),
    );
    final style = DefaultTextStyle.of(tester.element(find.text('One'))).style;
    expect(style.fontFamily, 'NeoTestFont');
  });

  testWidgets('controls cross-fade when glass is turned off', (tester) async {
    Widget page(bool glass) => _app(
      NeoTheme(
        glassEnabled: glass,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            NeoSlider(value: .5, onChanged: (_) {}),
            NeoSegmentedControl(
              labels: const ['A', 'B'],
              selectedIndex: 0,
              onChanged: (_) {},
            ),
          ],
        ),
      ),
    );
    await tester.pumpWidget(page(true));
    await tester.pumpAndSettle();
    await tester.pumpWidget(page(false));
    await tester.pump(const Duration(milliseconds: 100));
    // Both looks are on screen half-way through the fade.
    expect(
      find.descendant(
        of: find.byType(NeoSegmentedControl),
        matching: find.text('A'),
      ),
      findsNWidgets(2),
    );
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(NeoSegmentedControl),
        matching: find.text('A'),
      ),
      findsOneWidget,
    );
  });
}
