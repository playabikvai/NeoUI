import "package:neoui/src/moving_lens.dart";
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neoui/neoui.dart';

void main() {
  testWidgets(
    'held lenses drift without changing values and settle on release',
    (tester) async {
      for (final reduced in [false, true]) {
        var changes = 0;
        await tester.pumpWidget(
          MaterialApp(
            home: MediaQuery(
              data: MediaQueryData(disableAnimations: reduced),
              child: NeoTheme(
                child: Scaffold(
                  body: Column(
                    children: [
                      NeoSwitch(value: true, onChanged: (_) => changes++),
                      NeoSlider(value: .5, onChanged: (_) => changes++),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        for (final type in [NeoSwitch, NeoSlider]) {
          final control = find.byType(type);
          final gesture = await tester.startGesture(tester.getCenter(control));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));
          await tester.pump(const Duration(milliseconds: 500));
          final lens = find.descendant(
            of: control,
            matching: find.byType(MovingLens),
          );
          double dx() => tester
              .widget<Transform>(
                find
                    .descendant(of: lens, matching: find.byType(Transform))
                    .first,
              )
              .transform
              .storage[12];
          final before = dx();
          await tester.pump(const Duration(milliseconds: 370));
          expect(dx(), reduced ? equals(before) : isNot(equals(before)));
          expect(changes, 0);
          await gesture.cancel();
          await tester.pumpAndSettle();
          expect(dx(), 0);
        }
      }
    },
  );
  testWidgets('Android fallback preserves RTL content and controlled actions', (
    tester,
  ) async {
    var count = 0;
    var value = false;
    Widget scene({bool enabled = true}) => MaterialApp(
      home: NeoTheme(
        glassEnabled: false,
        child: Scaffold(
          body: Directionality(
            textDirection: TextDirection.rtl,
            child: Center(
              child: NeoGlassCard(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    NeoButton(
                      onPressed: enabled
                          ? () {
                              count++;
                            }
                          : null,
                      label: 'ذخیره',
                    ),
                    NeoSwitch(value: value, onChanged: (next) => value = next),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpWidget(scene());
    expect(find.byType(NeoGlassContainer), findsOneWidget);
    await tester.tap(find.text('ذخیره'));
    await tester.tap(find.byType(NeoSwitch));
    await tester.pumpAndSettle();
    expect(count, 1);
    expect(value, isTrue);
    await tester.pumpWidget(scene(enabled: false));
    await tester.tap(find.text('ذخیره'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(count, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('icon button is labelled and invokes its action once', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: NeoButton.icon(
              icon: Icons.add,
              label: 'Add',
              onPressed: () {
                taps++;
              },
            ),
          ),
        ),
      ),
    );
    expect(find.bySemanticsLabel('Add'), findsOneWidget);
    await tester.tap(find.byType(NeoButton));
    await tester.pumpAndSettle();
    expect(taps, 1);
  });
}
