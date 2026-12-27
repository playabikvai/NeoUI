import 'dart:ui' as ui;

import 'package:neoui/src/group_surface.dart';
import "package:flutter/rendering.dart" show RenderRepaintBoundary;
import "package:neoui/src/moving_lens.dart";
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neoui/neoui.dart';

void main() {
  test('all three fills survive separation and rejoining', () async {
    for (final gap in [5.0, 8.125, 15.99, 16.0, 30.0, 13.2, 5.0]) {
      final recorder = ui.PictureRecorder();
      GroupSurface(3, gap, 16).paint(Canvas(recorder), Size(144 + gap * 2, 38));
      final picture = recorder.endRecording();
      final image = await picture.toImage(210, 38);
      final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      for (int i = 0; i < 3; i++) {
        final x = (24 + i * (48 + gap)).round();
        expect(data!.getUint8((19 * 210 + x) * 4 + 3), greaterThan(120));
      }
      image.dispose();
      picture.dispose();
    }
  });
  testWidgets(
    'short taps fade both ways, repeat and held buttons keep moving',
    (tester) async {
      var hits = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: NeoTheme(
            child: Scaffold(
              body: Center(
                child: NeoButton(label: 'Tap', onPressed: () => hits++),
              ),
            ),
          ),
        ),
      );
      final button = find.byType(NeoButton);
      final visual = find
          .descendant(of: button, matching: find.byType(DecoratedBox))
          .first;
      double alpha() {
        final d =
            tester.widget<DecoratedBox>(visual).decoration as ShapeDecoration;
        return d.gradient?.colors.first.a ?? 0;
      }

      double scale() => tester
          .widget<Transform>(
            find.descendant(of: button, matching: find.byType(Transform)).first,
          )
          .transform
          .storage[0];
      await tester.tapAt(
        tester.getRect(button).centerLeft + const Offset(4, 0),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      final middle = alpha();
      final decoration =
          tester.widget<DecoratedBox>(visual).decoration as ShapeDecoration;
      final light = decoration.gradient! as RadialGradient;
      expect((light.center as Alignment).x, lessThan(0));
      expect(light.colors.every((c) => c.r == c.b && c.g == c.b), isTrue);
      expect(middle, inExclusiveRange(0, .34));
      await tester.pump(const Duration(milliseconds: 60));
      expect(alpha(), greaterThan(middle));
      await tester.pump(const Duration(milliseconds: 110));
      expect(alpha(), inExclusiveRange(0, .34));
      for (var i = 0; i < 5; i++) {
        await tester.tap(button);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 90));
        expect(scale(), greaterThan(1));
      }
      expect(hits, 6);
      await tester.pumpAndSettle();
      expect(alpha(), 0);
      final g = await tester.startGesture(tester.getCenter(button));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      final held = scale();
      await tester.pump(const Duration(milliseconds: 420));
      expect(scale(), isNot(held));
      await g.cancel();
      await tester.pumpAndSettle();
      expect(scale(), 1);
      expect(hits, 6);
    },
  );
  testWidgets('track stays full height beyond the lens while closing', (
    tester,
  ) async {
    final key = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        home: NeoTheme(
          child: Center(
            child: RepaintBoundary(
              key: key,
              child: ColoredBox(
                color: const Color(0xffffffff),
                child: NeoSwitch(value: true, onChanged: (_) {}),
              ),
            ),
          ),
        ),
      ),
    );
    final finger = await tester.startGesture(
      tester.getCenter(find.byType(NeoSwitch)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await finger.cancel();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 95));
    final boundary =
        key.currentContext!.findRenderObject() as RenderRepaintBoundary;
    await tester.runAsync(() async {
      final image = await boundary.toImage(pixelRatio: 5);
      try {
        final bytes = (await image.toByteData())!;
        // Both shoulders at x=26 are outside the partially collapsed lens.
        for (final y in [1, image.height - 2]) {
          final offset = (y * image.width + 130) * 4;
          expect(
            bytes.getUint8(offset + 1) - bytes.getUint8(offset),
            greaterThan(65),
          );
        }
      } finally {
        image.dispose();
      }
    });
    await tester.pumpAndSettle();
  });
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
    await tester.tap(find.byType(NeoButton));
    await tester.tap(find.byType(NeoSwitch));
    await tester.pumpAndSettle();
    expect(count, 1);
    expect(value, isTrue);
    await tester.pumpWidget(scene(enabled: false));
    await tester.tap(find.byType(NeoButton), warnIfMissed: false);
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
