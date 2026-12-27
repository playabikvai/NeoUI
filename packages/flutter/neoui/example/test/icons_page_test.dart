import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neoui/neoui.dart';
import 'package:neoui_gallery/icons.dart';

void main() {
  testWidgets('the icons page searches and switches style', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const MaterialApp(home: NeoTheme(child: IconsPage())),
    );
    await tester.pumpAndSettle();
    expect(find.text('${NeoIcons.solid.length} icons'), findsOneWidget);
    // The grid builds only what is on screen.
    expect(
      find.byType(NeoIcon).evaluate().length,
      lessThan(NeoIcons.solid.length ~/ 4),
    );

    await tester.enterText(find.byType(EditableText), 'heart');
    await tester.pumpAndSettle();
    final hearts = NeoIcons.solid.where((i) => i.name.contains('heart'));
    expect(find.text('${hearts.length} icons'), findsOneWidget);

    await tester.tap(find.text('Regular'));
    await tester.pumpAndSettle();
    final regular = NeoIcons.regular.where((i) => i.name.contains('heart'));
    expect(find.text('${regular.length} icons'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('heart').first);
    await tester.pumpAndSettle();
    expect(find.text('Regular'), findsWidgets);

    await tester.enterText(find.byType(EditableText), 'zzzz');
    await tester.pumpAndSettle();
    expect(find.textContaining('No icons match'), findsOneWidget);
  });
}
