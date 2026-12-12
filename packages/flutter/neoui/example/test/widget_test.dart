import 'package:flutter_test/flutter_test.dart';
import 'package:neoui/neoui.dart';
import 'package:neoui_gallery/main.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'Android gallery changes size, rendering preference and brightness',
    (tester) async {
      tester.view.physicalSize = const Size(360, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const Gallery());
      await tester.pump(const Duration(milliseconds: 300));
      expect(
        tester.widget<NeoTheme>(find.byType(NeoTheme)).glassEnabled,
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
      await tester.pump(const Duration(milliseconds: 300));
      expect(
        tester.widget<NeoTheme>(find.byType(NeoTheme)).glassEnabled,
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
