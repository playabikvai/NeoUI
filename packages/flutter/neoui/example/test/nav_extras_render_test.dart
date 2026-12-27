// Renders the Navigation extras page as the phone shows it (412x915 at
// 2.625, with the gallery's fonts) and drives it, in light and dark, left
// to right and right to left. With --dart-define=NAVX_PNG=<dir> it writes
// screenshots there.
//
// flutter test test/nav_extras_render_test.dart

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neoui/neoui.dart';
import 'package:neoui_gallery/main.dart';
import 'package:neoui_gallery/nav_extras.dart';

import 'audit_test.dart' show loadGalleryFonts;

const _png = String.fromEnvironment('NAVX_PNG');

Future<void> _shot(WidgetTester tester, String name) async {
  if (_png.isEmpty) return;
  final view = tester.binding.renderViews.first;
  final layer = view.debugLayer! as OffsetLayer;
  await tester.runAsync(() async {
    final ui.Image image = await layer.toImage(
      Offset.zero & tester.view.physicalSize,
      pixelRatio: 0.5,
    );
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    Directory(_png).createSync(recursive: true);
    File('$_png/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
    image.dispose();
  });
}

Future<void> _wait(WidgetTester tester, [int ms = 1200]) async {
  for (var t = 0; t < ms; t += 100) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  setUpAll(loadGalleryFonts);
  for (final (dark, rtl) in [
    (false, false),
    (false, true),
    (true, false),
    (true, true),
  ]) {
    final tag = '${dark ? 'dark' : 'light'}_${rtl ? 'rtl' : 'ltr'}';
    testWidgets('navigation extras $tag', (tester) async {
      tester.view.physicalSize = const Size(412, 915) * 2.625;
      tester.view.devicePixelRatio = 2.625;
      tester.view.padding = const FakeViewPadding(top: 63, bottom: 63);
      tester.view.viewPadding = const FakeViewPadding(top: 63, bottom: 63);
      addTearDown(tester.view.reset);
      final semantics = tester.ensureSemantics();
      final errors = <FlutterErrorDetails>[];
      final original = FlutterError.onError;
      FlutterError.onError = errors.add;
      try {
        await tester.pumpWidget(
          Gallery(textDirection: rtl ? TextDirection.rtl : null),
        );
        await _wait(tester, 1500);
        if (dark) {
          await tester.tap(find.text('Dark'));
          await _wait(tester, 1000);
        }
        final open = find.ancestor(
          of: find.text('Navigation extras'),
          matching: find.byType(NeoButton),
        );
        await tester.ensureVisible(open);
        await _wait(tester, 400);
        await tester.tap(open);
        await _wait(tester, 1500);
        expect(find.byType(NavExtrasPage), findsOneWidget);
        await _shot(tester, '${tag}_1_top');

        final page = find.byType(NavExtrasPage);
        Finder inPage(Finder f) => find.descendant(of: page, matching: f);
        final scroll = tester
            .stateList<ScrollableState>(inPage(find.byType(Scrollable)))
            .first;

        // Every sidebar row.
        for (final label in ['Flagged', 'Sent', 'Archive', 'Inbox']) {
          await tester.tap(inPage(find.text(label)).first);
          await _wait(tester, 600);
        }
        await _shot(tester, '${tag}_2_sidebar');

        // To the rail, and every stop on it.
        await tester.tap(inPage(find.text('Rail')));
        await _wait(tester, 160);
        await _shot(tester, '${tag}_3_switching');
        await _wait(tester, 800);
        for (final label in ['Flagged', 'Sent', 'Archive', 'Inbox']) {
          await tester.tap(inPage(find.text(label)).first);
          await _wait(tester, 600);
        }
        await _shot(tester, '${tag}_4_rail');
        await tester.tap(inPage(find.text('Sent')).first);
        await _wait(tester, 800);
        await _shot(tester, '${tag}_5_rail_sent');
        await tester.tap(inPage(find.text('Sidebar')));
        await _wait(tester, 800);

        // The tab bars.
        scroll.position.jumpTo(320);
        await _wait(tester, 600);
        await _shot(tester, '${tag}_6_scrolled');
        scroll.position.jumpTo(scroll.position.maxScrollExtent);
        await _wait(tester, 600);
        await _shot(tester, '${tag}_7_end');
        // Every tab of both bars, by where the bar draws it.
        for (final bar in inPage(find.byType(NeoTabBar)).evaluate().toList()) {
          final box = bar.renderObject! as RenderBox;
          final rect = box.localToGlobal(Offset.zero) & box.size;
          for (final i in [1, 2, 0]) {
            final x = rect.left + rect.width * (i + .5) / 3;
            if (rect.center.dy > 0 && rect.center.dy < 915) {
              await tester.tapAt(Offset(x, rect.center.dy));
              await _wait(tester, 500);
            }
          }
        }
        await _shot(tester, '${tag}_7b_tabs');
        await tester.tap(inPage(find.text('Open detail')));
        await _wait(tester, 700);
        await _shot(tester, '${tag}_8_detail');
        await tester.tap(inPage(find.text('Back')).last);
        await _wait(tester, 900);
        await _shot(tester, '${tag}_9_back');
        scroll.position.jumpTo(0);
        await _wait(tester, 600);
        await tester.binding.handlePopRoute();
        await _wait(tester, 1200);
        expect(find.byType(NavExtrasPage), findsNothing);
      } finally {
        FlutterError.onError = original;
        semantics.dispose();
      }
      expect(
        errors.map((e) => e.exceptionAsString()).toList(),
        isEmpty,
        reason: tag,
      );
    }, timeout: const Timeout(Duration(minutes: 4)));
  }
}
