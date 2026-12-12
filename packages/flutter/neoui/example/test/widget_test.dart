import "package:neoui/src/moving_lens.dart";
import 'package:flutter_test/flutter_test.dart';
import 'package:neoui/neoui.dart';
import 'package:neoui_gallery/main.dart';
import 'package:material_ui/material_ui.dart';

void main() {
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
      await tester.tap(find.text('Restore defaults'));
      await tester.pumpAndSettle();
      expect(tester.widget<NeoSlider>(find.byType(NeoSlider)).value, 36);
      expect(tester.takeException(), isNull);
    },
  );
}
