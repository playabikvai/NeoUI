import 'package:flutter_test/flutter_test.dart';
import 'package:neoui/src/engine/liquidum.dart' as liquid;
import 'package:material_ui/material_ui.dart';
import 'package:neoui/neoui.dart';

Finder item(String label) => find.bySemanticsLabel(label);

void main() {
  testWidgets('long press in the search field shows the glass edit menu', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final controller = NeoSearchBarController(text: 'Sunrise harbor');
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: NeoSearchBar(controller: controller),
          ),
        ),
      ),
    );
    await tester.longPress(find.byType(EditableText));
    await tester.pumpAndSettle();
    expect(find.byType(liquid.GlassEditMenu), findsOneWidget);
    expect(item('Select All'), findsOneWidget);
    await tester.tap(item('Select All'));
    await tester.pumpAndSettle();
    expect(controller.selection.start, 0);
    expect(controller.selection.end, controller.text.length);
    // Renewed for the selection, with Copy.
    expect(item('Copy'), findsOneWidget);
    await tester.tap(item('Copy'));
    await tester.pumpAndSettle();
    expect(find.byType(liquid.GlassEditMenu), findsNothing);
    semantics.dispose();
  });

  testWidgets('alert field shows the edit menu and the alert closes cleanly', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final name = TextEditingController(text: 'Album');
    late BuildContext ctx;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (c) {
            ctx = c;
            return const Scaffold();
          },
        ),
      ),
    );
    final done = showNeoAlert(
      context: ctx,
      title: 'Rename',
      fields: [NeoAlertField(controller: name)],
      actions: const [
        NeoAlertAction(label: 'Cancel', cancel: true),
        NeoAlertAction(label: 'Save'),
      ],
    );
    await tester.pumpAndSettle();
    await tester.longPress(find.byType(EditableText));
    await tester.pumpAndSettle();
    expect(item('Select All'), findsOneWidget);
    await tester.tap(item('Select All'));
    await tester.pumpAndSettle();
    expect(name.selection.end, name.text.length);
    // The menu sits over the buttons, as UIKit's; a tap elsewhere in the
    // field closes it first.
    await tester.tap(find.byType(EditableText));
    await tester.pumpAndSettle();
    expect(find.byType(liquid.GlassEditMenu), findsNothing);
    await tester.tap(find.bySemanticsLabel('Save'));
    await tester.pumpAndSettle();
    expect((await done)?.label, 'Save');
    expect(find.byType(liquid.GlassEditMenu), findsNothing);
    expect(find.byType(EditableText), findsNothing);
    name.dispose();
    semantics.dispose();
  });
}
