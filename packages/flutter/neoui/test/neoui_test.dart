import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neoui/neoui.dart';

void main() {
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
