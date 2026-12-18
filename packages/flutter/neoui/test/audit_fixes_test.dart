// Regression tests for the bugs the gallery audit found (v0.1.0-dev.45).
// ignore_for_file: implementation_imports
import 'package:cupertino_native_better/cupertino_native_better.dart' as cn;
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neoui/neoui.dart';

Future<void> _frames(WidgetTester tester, [int ms = 1200]) async {
  for (var t = 0; t < ms; t += 50) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

/// A page pushed over a home page, so that Back has something to pop.
Future<void> _pushPage(WidgetTester tester, Widget page) async {
  await tester.pumpWidget(
    MaterialApp(
      home: NeoTheme(
        child: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => Scaffold(body: Center(child: page)),
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await _frames(tester);
}

void main() {
  testWidgets('a toast let go after a short drag springs back without error', (
    tester,
  ) async {
    late BuildContext ctx;
    await tester.pumpWidget(
      MaterialApp(
        home: NeoTheme(
          child: Builder(
            builder: (c) {
              ctx = c;
              return const Scaffold();
            },
          ),
        ),
      ),
    );
    showNeoToast(ctx, message: 'Copied', duration: const Duration(seconds: 2));
    await _frames(tester, 800);
    // Twice: each let-go springs back (it used to make a second ticker in
    // a SingleTickerProviderStateMixin, which throws).
    for (var i = 0; i < 2; i++) {
      final g = await tester.startGesture(
        tester.getCenter(find.text('Copied')),
      );
      await g.moveBy(const Offset(0, 10));
      await tester.pump(const Duration(milliseconds: 16));
      await g.moveBy(const Offset(0, 6));
      await tester.pump(const Duration(milliseconds: 16));
      await g.up();
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull);
    }
    await _frames(tester, 4000);
    expect(find.text('Copied'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('queued toasts still show after the page that queued them left', (
    tester,
  ) async {
    late BuildContext page;
    await _pushPage(
      tester,
      Builder(
        builder: (c) {
          page = c;
          return const Text('page');
        },
      ),
    );
    for (final m in ['One', 'Two']) {
      showNeoToast(
        page,
        message: m,
        duration: const Duration(milliseconds: 600),
      );
    }
    await _frames(tester, 300);
    await tester.binding.handlePopRoute();
    await _frames(tester, 3000);
    expect(tester.takeException(), isNull);
    expect(find.text('Two'), findsNothing);
  });

  testWidgets('Back closes an open context menu, not the page under it', (
    tester,
  ) async {
    await _pushPage(
      tester,
      NeoContextMenu(
        items: [NeoMenuItem(label: 'Copy', onPressed: () {})],
        child: const SizedBox(
          width: 120,
          height: 80,
          child: ColoredBox(color: Color(0xFF3366FF)),
        ),
      ),
    );
    final hold = await tester.startGesture(
      tester.getCenter(find.byType(NeoContextMenu)),
    );
    await tester.pump(const Duration(milliseconds: 900));
    await hold.up();
    await _frames(tester);
    expect(find.text('Copy'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await _frames(tester);
    expect(find.text('Copy'), findsNothing);
    expect(find.byType(NeoContextMenu), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Back closes an open date picker, not the page under it', (
    tester,
  ) async {
    await _pushPage(
      tester,
      NeoDatePicker(value: DateTime(2026, 12, 18), onChanged: (_) {}),
    );
    await tester.tap(find.byType(NeoDatePicker));
    await _frames(tester);
    expect(find.text('December 2026'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await _frames(tester);
    expect(find.text('December 2026'), findsNothing);
    expect(find.byType(NeoDatePicker), findsOneWidget);
    // The page goes with the next Back.
    await tester.binding.handlePopRoute();
    await _frames(tester);
    expect(find.byType(NeoDatePicker), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('sheet and popover content gets a real text style', (
    tester,
  ) async {
    late BuildContext ctx;
    await tester.pumpWidget(
      MaterialApp(
        theme: NeoTheme.appTheme(Brightness.light),
        home: NeoTheme(
          child: Scaffold(
            body: Center(
              child: Builder(
                builder: (c) {
                  ctx = c;
                  return const SizedBox(width: 44, height: 44);
                },
              ),
            ),
          ),
        ),
      ),
    );
    void expectBody(String text) {
      final style = DefaultTextStyle.of(tester.element(find.text(text))).style;
      expect(style.decoration, TextDecoration.none, reason: text);
      expect(style.fontSize, lessThan(30), reason: text);
      expect(style.color, const Color(0xFF000000), reason: text);
    }

    showNeoBottomSheet<void>(context: ctx, builder: (_) => const Text('Sheet'));
    await _frames(tester);
    expectBody('Sheet');
    await tester.binding.handlePopRoute();
    await _frames(tester);

    showNeoPopover<void>(context: ctx, builder: (_) => const Text('Popover'));
    await _frames(tester);
    expectBody('Popover');
    await tester.binding.handlePopRoute();
    await _frames(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('below a NeoTheme the glass follows the theme brightness', (
    tester,
  ) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    late Brightness seen;
    await tester.pumpWidget(
      MaterialApp(
        theme: NeoTheme.appTheme(Brightness.light),
        darkTheme: NeoTheme.appTheme(Brightness.dark),
        themeMode: ThemeMode.dark,
        builder: (context, child) => NeoTheme(child: child!),
        home: Builder(
          builder: (c) {
            seen = MediaQuery.platformBrightnessOf(c);
            return const SizedBox();
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(seen, Brightness.dark);
  });

  testWidgets('glass off on Android keeps NeoUI controls, never the bridge', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    try {
      await tester.pumpWidget(
        MaterialApp(
          home: NeoTheme(
            glassEnabled: false,
            child: Scaffold(
              body: Column(
                children: [
                  NeoSwitch(value: true, onChanged: (_) {}),
                  NeoSlider(value: .5, onChanged: (_) {}),
                  NeoSegmentedControl(
                    labels: const ['A', 'B'],
                    selectedIndex: 0,
                    onChanged: (_) {},
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await _frames(tester, 400);
      expect(find.byType(cn.CNSwitch), findsNothing);
      expect(find.byType(cn.CNSlider), findsNothing);
      expect(find.byType(cn.CNSegmentedControl), findsNothing);
      expect(tester.takeException(), isNull);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  testWidgets('a menu barrier is named for screen readers', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        home: NeoTheme(
          child: Scaffold(
            body: Center(
              child: NeoPopUpButton<int>(
                items: const {0: 'Never', 1: 'Daily'},
                value: 0,
                onChanged: (_) {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Never'));
    await _frames(tester);
    expect(find.bySemanticsLabel('Dismiss'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await _frames(tester);
    semantics.dispose();
  });

  testWidgets('the floating island mirrors right to left', (tester) async {
    Future<Offset> accessoryAt(TextDirection direction) async {
      await tester.pumpWidget(
        MaterialApp(
          home: NeoTheme(
            child: Scaffold(
              body: Directionality(
                textDirection: direction,
                child: Center(
                  child: SizedBox(
                    width: 360,
                    child: NeoFloatingIsland(
                      expanded: false,
                      accessory: const Icon(Icons.play_arrow),
                      onAccessoryTap: () {},
                      child: const Text('Now Playing'),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await _frames(tester, 300);
      return tester.getCenter(find.byIcon(Icons.play_arrow)) -
          tester.getCenter(find.text('Now Playing'));
    }

    expect((await accessoryAt(TextDirection.ltr)).dx, greaterThan(0));
    expect((await accessoryAt(TextDirection.rtl)).dx, lessThan(0));
  });

  testWidgets('a gauge only animates when its value changes', (tester) async {
    Widget gauge(double v, String text) => MaterialApp(
      home: NeoTheme(
        child: Center(
          child: SizedBox(
            width: 240,
            child: NeoGauge(
              value: v,
              label: 'Storage',
              currentValueLabel: text,
            ),
          ),
        ),
      ),
    );
    await tester.pumpWidget(gauge(.3, 'a'));
    await _frames(tester, 600);
    await tester.pumpWidget(gauge(.8, 'a'));
    await tester.pump(const Duration(milliseconds: 240));
    // An unrelated rebuild halfway must not restart the 480 ms ease.
    await tester.pumpWidget(gauge(.8, 'b'));
    await tester.pump(const Duration(milliseconds: 260));
    expect(tester.hasRunningAnimations, isFalse);
    // A rebuild at rest schedules nothing.
    await tester.pumpWidget(gauge(.8, 'c'));
    expect(tester.hasRunningAnimations, isFalse);
  });
}
