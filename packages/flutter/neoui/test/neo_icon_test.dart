import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neoui/neoui.dart';

void main() {
  Widget host(Widget child, {IconThemeData? theme}) => Directionality(
    textDirection: TextDirection.ltr,
    child: IconTheme(
      data: theme ?? const IconThemeData(color: Color(0xff000000)),
      child: Center(child: child),
    ),
  );

  test('ships solid and regular icons, and no brands', () {
    expect(NeoIcons.solid.length, greaterThan(1000));
    expect(NeoIcons.regular.length, greaterThan(100));
    expect(NeoIcons.solid.every((i) => i.style == NeoIconStyle.solid), isTrue);
    expect(
      NeoIcons.regular.every((i) => i.style == NeoIconStyle.regular),
      isTrue,
    );
    final names = {for (final i in NeoIcons.solid) i.name};
    expect(names, isNot(contains('github')));
    expect(names, contains('house'));
    expect(NeoIcons.heartRegular.name, 'heart');
    // Every outline decodes and lies on its grid.
    for (final icon in [...NeoIcons.solid, ...NeoIcons.regular]) {
      final b = icon.path.getBounds();
      expect(b.isEmpty, isFalse, reason: icon.name);
      expect(b.left, greaterThan(-icon.width * .1), reason: icon.name);
      expect(b.right, lessThan(icon.width * 1.1), reason: icon.name);
    }
    // Built once and shared.
    expect(identical(NeoIcons.house.path, NeoIcons.house.path), isTrue);
  });

  testWidgets('renders at the given size, else the theme size, else 24', (
    tester,
  ) async {
    await tester.pumpWidget(host(const NeoIcon(NeoIcons.house)));
    expect(tester.getSize(find.byType(NeoIcon)), const Size(24, 24));
    await tester.pumpWidget(
      host(
        const NeoIcon(NeoIcons.house),
        theme: const IconThemeData(size: 30, color: Color(0xff000000)),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(NeoIcon)), const Size(30, 30));
    await tester.pumpWidget(host(const NeoIcon(NeoIcons.house, size: 48)));
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(NeoIcon)), const Size(48, 48));
  });

  testWidgets('size and color changes move smoothly, never jump', (
    tester,
  ) async {
    await tester.pumpWidget(host(const NeoIcon(NeoIcons.heart, size: 20)));
    await tester.pumpWidget(
      host(
        const NeoIcon(
          NeoIcons.heartRegular,
          size: 40,
          color: Color(0xffff0000),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    final mid = tester.getSize(find.byType(NeoIcon)).width;
    expect(mid, greaterThan(20));
    expect(mid, lessThan(40));
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(NeoIcon)).width, 40);
  });

  testWidgets('a semantic label is read; without one the icon is silent', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      host(const NeoIcon(NeoIcons.bell, semanticLabel: 'Notifications')),
    );
    expect(find.bySemanticsLabel('Notifications'), findsOneWidget);
    await tester.pumpWidget(host(const NeoIcon(NeoIcons.bell)));
    expect(find.bySemanticsLabel('Notifications'), findsNothing);
    handle.dispose();
  });
}
