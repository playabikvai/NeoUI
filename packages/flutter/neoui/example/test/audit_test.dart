// The gallery audit: opens every page from the home list and drives every
// control on it (taps, toggles twice, drags sliders, long presses, types
// into and clears search fields, opens every menu, sheet, alert, popover
// and picker and closes it both with Back and by choosing), on phone sizes
// in light and dark, with glass on and off, left to right and right to
// left, at text scale 1.0 and 1.3, with and without reduced motion. The
// combinations are an orthogonal array: every pair of settings is seen.
//
// It fails on any error Flutter reports (exceptions, overflow, assertions,
// setState after dispose, tickers left running), on a visible control a tap
// at its center doesn't reach, on a page that never settles, and on a state
// change that shows with no animation running (with motion on).
//
// flutter test test/audit_test.dart
// flutter test test/audit_test.dart --plain-name 'audit 3'
// --dart-define=AUDIT_OUT=/some/dir writes a report per combination.

import 'dart:io';
import 'dart:ui' as ui;
import 'dart:ui' show Tristate;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neoui/neoui.dart';
import 'package:neoui_gallery/main.dart';

const _out = String.fromEnvironment('AUDIT_OUT');
const _verbose = bool.fromEnvironment('AUDIT_VERBOSE');
// A directory: screenshots of key pages and overlays are written there.
const _png = String.fromEnvironment('AUDIT_PNG');

const sections = [
  'Buttons',
  'Controls',
  'Navigation',
  'Search & alerts',
  'Menus & sheets',
  'Feedback & progress',
  'Navigation extras',
  'Icons',
];

class AuditConfig {
  const AuditConfig(
    this.id, {
    required this.wide,
    required this.dark,
    required this.glass,
    required this.rtl,
    required this.largeText,
    required this.reduceMotion,
  });
  final int id;
  final bool wide, dark, glass, rtl, largeText, reduceMotion;
  Size get size => wide ? const Size(412, 915) : const Size(360, 780);
  @override
  String toString() =>
      'audit $id (${size.width.toInt()}x${size.height.toInt()}'
      '${dark ? ' dark' : ' light'}${glass ? ' glass' : ' no-glass'}'
      '${rtl ? ' rtl' : ' ltr'}${largeText ? ' text1.3' : ''}'
      '${reduceMotion ? ' reduce-motion' : ''})';
}

// An L8 orthogonal array over the six settings.
const configs = [
  AuditConfig(
    1,
    wide: false,
    dark: false,
    glass: true,
    rtl: false,
    largeText: false,
    reduceMotion: false,
  ), // ignore: lines_longer_than_80_chars
  AuditConfig(
    2,
    wide: false,
    dark: false,
    glass: true,
    rtl: true,
    largeText: true,
    reduceMotion: true,
  ), // ignore: lines_longer_than_80_chars
  AuditConfig(
    3,
    wide: false,
    dark: true,
    glass: false,
    rtl: false,
    largeText: false,
    reduceMotion: true,
  ), // ignore: lines_longer_than_80_chars
  AuditConfig(
    4,
    wide: false,
    dark: true,
    glass: false,
    rtl: true,
    largeText: true,
    reduceMotion: false,
  ), // ignore: lines_longer_than_80_chars
  AuditConfig(
    5,
    wide: true,
    dark: false,
    glass: false,
    rtl: false,
    largeText: true,
    reduceMotion: false,
  ), // ignore: lines_longer_than_80_chars
  AuditConfig(
    6,
    wide: true,
    dark: false,
    glass: false,
    rtl: true,
    largeText: false,
    reduceMotion: true,
  ), // ignore: lines_longer_than_80_chars
  AuditConfig(
    7,
    wide: true,
    dark: true,
    glass: true,
    rtl: false,
    largeText: true,
    reduceMotion: true,
  ), // ignore: lines_longer_than_80_chars
  AuditConfig(
    8,
    wide: true,
    dark: true,
    glass: true,
    rtl: true,
    largeText: false,
    reduceMotion: false,
  ), // ignore: lines_longer_than_80_chars
];

Future<void> loadGalleryFonts() async {
  Future<void> load(String family, List<String> files) async {
    final loader = FontLoader(family);
    for (final f in files) {
      final file = File(f);
      if (!file.existsSync()) return;
      final bytes = file.readAsBytesSync();
      loader.addFont(Future.value(ByteData.sublistView(bytes)));
    }
    await loader.load();
  }

  const dir = 'assets/fonts';
  await load('SFDisplay', [
    for (final w in ['Regular', 'Medium', 'Semibold', 'Bold', 'Heavy', 'Black'])
      '$dir/SFProDisplay-$w.ttf',
  ]);
  await load('SFRounded', ['$dir/SF-Pro-Rounded-Bold.ttf']);
  await load('SFArabic', ['$dir/Sf-Arabic-Text.ttf']);
  // Icon fonts of the packages the app depends on.
  final config = File('.dart_tool/package_config.json');
  if (config.existsSync()) {
    final match = RegExp(
      r'"name":\s*"cupertino_icons",\s*"rootUri":\s*"([^"]+)"',
    ).firstMatch(config.readAsStringSync());
    if (match != null) {
      final root = Uri.parse(match.group(1)!).toFilePath();
      await load('packages/cupertino_icons/CupertinoIcons', [
        '$root/assets/CupertinoIcons.ttf',
      ]);
    }
  }
  final flutterRoot = Platform.environment['FLUTTER_ROOT'];
  if (flutterRoot != null) {
    await load('MaterialIcons', [
      '$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    ]);
  }
}

class Auditor {
  Auditor(this.tester, this.config);
  final WidgetTester tester;
  final AuditConfig config;
  final findings = <String>{};
  String where = 'home';

  void note(String what) => findings.add('[$where] $what');

  // --- semantics ---------------------------------------------------------

  SemanticsNode get root => tester
      .binding
      .renderViews
      .first
      .owner!
      .semanticsOwner!
      .rootSemanticsNode!;

  double get dpr => tester.view.devicePixelRatio;

  Rect rectOf(SemanticsNode n) {
    Rect r = n.rect;
    SemanticsNode? x = n;
    while (x != null) {
      if (x.transform != null) r = MatrixUtils.transformRect(x.transform!, r);
      x = x.parent;
    }
    return Rect.fromLTRB(
      r.left / dpr,
      r.top / dpr,
      r.right / dpr,
      r.bottom / dpr,
    );
  }

  List<SemanticsNode> all() {
    final out = <SemanticsNode>[];
    void walk(SemanticsNode n) {
      out.add(n);
      n.visitChildren((c) {
        walk(c);
        return true;
      });
    }

    walk(root);
    return out;
  }

  static bool actionable(SemanticsNode n) {
    final d = n.getSemanticsData();
    return d.hasAction(SemanticsAction.tap) ||
        d.hasAction(SemanticsAction.longPress) ||
        d.hasAction(SemanticsAction.increase) ||
        d.flagsCollection.isTextField;
  }

  String describe(SemanticsNode n) {
    final d = n.getSemanticsData();
    final label = d.label.isNotEmpty
        ? d.label
        : d.tooltip.isNotEmpty
        ? d.tooltip
        : d.value.isNotEmpty
        ? 'value ${d.value}'
        : '(unlabelled ${rectOf(n).center.dx.round()},${rectOf(n).center.dy.round()})';
    return label.replaceAll('\n', ' ');
  }

  // A control's identity across rebuilds: its label and its actions, not
  // its state.
  String identity(SemanticsNode n) {
    final d = n.getSemanticsData();
    return '${describe(n)}|${d.hint}|${d.actions}|${d.flagsCollection.isTextField}';
  }

  // Everything that shows state.
  String snapshot() => [
    for (final n in all())
      if (!n.getSemanticsData().flagsCollection.isHidden)
        () {
          final d = n.getSemanticsData();
          return '${d.label}|${d.value}|${d.flagsCollection}';
        }(),
  ].join('\n');

  Rect get screen => Offset.zero & config.size;

  List<SemanticsNode> visibleControls({double top = 0}) {
    final s = screen;
    final out = <SemanticsNode>[];
    for (final n in all()) {
      if (!actionable(n)) continue;
      final d = n.getSemanticsData();
      if (d.flagsCollection.isHidden) continue;
      final r = rectOf(n);
      if (r.isEmpty) continue;
      if (r.top < top || r.bottom > s.bottom - 2) continue;
      if (r.left < -1 || r.right > s.right + 1) continue;
      final label = describe(n);
      if (label == 'Back' || label == 'Dismiss') continue;
      out.add(n);
    }
    return out;
  }

  // The render object behind [n]: its own, or (for nodes a render object
  // makes for its parts, like a tab bar's tabs) the nearest ancestor's.
  bool hits(SemanticsNode n) {
    final owned = <int>{};
    void visit(RenderObject o) {
      final s = o.debugSemantics;
      if (s != null) owned.add(s.id);
      o.visitChildren(visit);
    }

    visit(tester.binding.renderViews.first);
    SemanticsNode? owner = n;
    while (owner != null && !owned.contains(owner.id)) {
      owner = owner.parent;
    }
    final ids = <int>{};
    void walk(SemanticsNode x) {
      ids.add(x.id);
      x.visitChildren((y) {
        walk(y);
        return true;
      });
    }

    walk(owner ?? n);
    final result = HitTestResult();
    tester.binding.hitTestInView(result, rectOf(n).center, tester.view.viewId);
    for (final e in result.path) {
      final t = e.target;
      if (t is RenderObject && t.debugSemantics != null) {
        if (ids.contains(t.debugSemantics!.id)) return true;
        // A render object that takes its parts' touches itself (a tab bar,
        // a sheet's rows) and describes each part as a child node.
        SemanticsNode? up = n.parent;
        for (var i = 0; i < 3 && up != null; i++, up = up.parent) {
          if (up.id == t.debugSemantics!.id) return true;
        }
        return false;
      }
    }
    return false;
  }

  int get toasts => find
      .byWidgetPredicate((w) => w.runtimeType.toString() == '_ToastHost')
      .evaluate()
      .length;

  int get overlays => find
      .byWidgetPredicate(
        (w) => w.runtimeType.toString() == '_OverlayEntryWidget',
      )
      .evaluate()
      .length;

  String hitInfo(SemanticsNode n) {
    final result = HitTestResult();
    final c = rectOf(n).center;
    tester.binding.hitTestInView(result, c, tester.view.viewId);
    final first = result.path
        .map((e) => e.target)
        .whereType<RenderObject>()
        .take(1)
        .map((o) => '${o.runtimeType} ${o.debugCreator}'.split('\n').first)
        .join();
    return ' (at ${c.dx.round()},${c.dy.round()}, hits $first)';
  }

  // --- routes ------------------------------------------------------------

  // The app's navigator, found from the home page (pages may hold their
  // own navigators).
  NavigatorState? _nav;
  NavigatorState get navigator {
    if (_nav != null && !_nav!.mounted) {
      note('the app was remounted: its navigation stack was lost');
      _nav = null;
    }
    return _nav ??= Navigator.of(
      tester.element(find.text('Appearance')),
      rootNavigator: true,
    );
  }

  Route<dynamic> get top {
    late Route<dynamic> r;
    navigator.popUntil((route) {
      r = route;
      return true;
    });
    return r;
  }

  Future<void> wait([int ms = 1200]) async {
    for (var t = 0; t < ms; t += 100) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> back() async {
    await tester.binding.handlePopRoute();
    await wait(900);
  }

  Future<void> closeTo(Route<dynamic> route) async {
    for (var i = 0; i < 4 && top != route; i++) {
      await back();
    }
    if (top != route) note('cannot get back to the page: $top stays open');
  }

  // --- driving -----------------------------------------------------------

  Future<void> settle() async {
    try {
      await tester.pumpAndSettle(
        const Duration(milliseconds: 100),
        EnginePhase.sendSemanticsUpdate,
        const Duration(seconds: 20),
      );
    } on FlutterError catch (e) {
      if (e.message.contains('pumpAndSettle timed out')) {
        note('never settles (an animation keeps running)');
      } else {
        rethrow;
      }
    }
  }

  ScrollableState? mainScrollable() {
    ScrollableState? best;
    double area = 0;
    for (final e in find.byType(Scrollable).evaluate()) {
      final s = (e as StatefulElement).state as ScrollableState;
      if (s.position.axis != Axis.vertical) continue;
      final box = e.renderObject as RenderBox?;
      if (box == null || !box.hasSize || !box.attached) continue;
      final r = box.localToGlobal(Offset.zero) & box.size;
      final a = r.intersect(screen).size;
      if (a.isEmpty) continue;
      // Only scrollables of the route on top.
      if (ModalRoute.of(e)?.isCurrent != true) continue;
      if (a.width * a.height > area) {
        area = a.width * a.height;
        best = s;
      }
    }
    return best;
  }

  Future<void> drivePage(int depth) async {
    final route = top;
    final visited = <String>{};
    var actions = 0;
    final double barBottom =
        MediaQuery.paddingOf(tester.element(find.byType(Navigator).first)).top +
        kToolbarHeight;
    for (var pass = 0; pass < 30 && actions < 120; pass++) {
      while (actions < 120) {
        final counts = <String, int>{};
        SemanticsNode? next;
        String? nextId;
        for (final n in visibleControls(top: barBottom)) {
          final base = identity(n);
          final k = counts[base] = (counts[base] ?? 0) + 1;
          final id = '$base#$k';
          if (!visited.contains(id)) {
            next = n;
            nextId = id;
            break;
          }
        }
        if (next == null) break;
        visited.add(nextId!);
        actions++;
        await act(next, route, depth);
        if (!route.isActive) {
          note('the page went away after "$nextId"');
          return;
        }
      }
      final scroll = mainScrollable();
      if (scroll == null) break;
      final p = scroll.position;
      if (p.pixels >= p.maxScrollExtent - 1) break;
      // Not awaited: the animation runs as the test pumps.
      p.animateTo(
        (p.pixels + p.viewportDimension * .6).clamp(0, p.maxScrollExtent),
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
      await wait(400);
    }
    if (actions >= 120) note('stopped after 120 actions');
    await settle();
  }

  Future<void> act(SemanticsNode n, Route<dynamic> route, int depth) async {
    final d = n.getSemanticsData();
    final label = describe(n);
    final center = rectOf(n).center;
    if (_verbose) {
      // ignore: avoid_print
      print('  $where: $label');
    }
    if (!hits(n))
      note('a tap at the center of "$label" misses it${hitInfo(n)}');
    final before = snapshot();
    final from = top;

    if (d.flagsCollection.isTextField) {
      await tester.tapAt(center);
      await wait(600);
      await tester.enterText(find.byType(EditableText).last, 'ir');
      await wait(600);
      await tester.enterText(find.byType(EditableText).last, '');
      await wait(400);
      final cancel = find.text('Cancel').hitTestable();
      if (cancel.evaluate().isNotEmpty) {
        await tester.tap(cancel.first);
      } else {
        FocusManager.instance.primaryFocus?.unfocus();
      }
      await wait(900);
      if (top != from) await closeTo(from);
      return;
    }

    if (d.hasAction(SemanticsAction.increase) &&
        !d.hasAction(SemanticsAction.tap)) {
      final g = await tester.startGesture(center);
      await tester.pump(const Duration(milliseconds: 120));
      for (var i = 0; i < 8; i++) {
        await g.moveBy(const Offset(10, 0));
        await tester.pump(const Duration(milliseconds: 16));
      }
      for (var i = 0; i < 4; i++) {
        await g.moveBy(const Offset(-10, 0));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await g.up();
      await wait(800);
      return;
    }

    final longOnly =
        d.hasAction(SemanticsAction.longPress) &&
        !d.hasAction(SemanticsAction.tap);
    final entries = overlays;
    Future<void> press() async {
      if (longOnly) {
        await tester.longPressAt(center);
      } else {
        await tester.tapAt(center);
      }
    }

    await press();
    await checkAnimates(before, label);
    await wait(1100);

    bool open() => top != from || overlays > entries;
    final opened = top;
    if (opened != from && opened is PageRoute && opened.opaque) {
      if (depth == 0) {
        final old = where;
        where = '$where > $label';
        await drivePage(depth + 1);
        where = old;
      }
      await closeTo(from);
      return;
    }
    // A toast isn't modal: it goes on its own.
    if (top == from && overlays > entries && toasts > 0) {
      for (var i = 0; i < 10 && overlays > entries; i++) {
        await wait(1000);
      }
      if (overlays > entries) note('the toast from "$label" stays');
      return;
    }
    if (open()) {
      // A menu, sheet, alert, popover or picker: Back closes it, and only
      // it.
      final toastLike = top == from;
      await back();
      if (!route.isActive || (top != from && !route.isCurrent)) {
        if (!route.isActive) {
          note('Back closes the page under what "$label" opened');
          return;
        }
      }
      if (open() && toastLike) await wait(5000);
      if (open()) {
        note('Back does not close what "$label" opened ($opened)');
        await closeTo(from);
      }
      // Open it again and choose its first control.
      final known = {for (final x in visibleControls()) identity(x)};
      await press();
      await wait(1100);
      if (open()) {
        final fresh = [
          for (final x in visibleControls())
            if (!known.contains(identity(x))) x,
        ];
        if (fresh.isNotEmpty) {
          // Overlays often take touches on a whole panel and find the row
          // by position, so whether the tap landed shows in whether the
          // overlay closes (checked below), not in the hit test.
          final pick = fresh.first;
          await tester.tapAt(rectOf(pick).center);
          await wait(1200);
        }
        if (top != from) await closeTo(from);
        if (overlays > entries) {
          await back();
          if (!route.isActive) {
            note('Back closes the page under what "$label" opened');
            return;
          }
          if (overlays > entries) await wait(5000);
          if (overlays > entries) note('"$label" leaves an overlay open');
        }
      }
      return;
    }

    // A toggle goes back the way it was.
    if (d.flagsCollection.isToggled != Tristate.none &&
        route.isCurrent &&
        hits(n)) {
      await tester.tapAt(center);
      await wait(1100);
    }
  }

  Future<void> checkAnimates(String before, String label) async {
    var running = false;
    for (final ms in [0, 16, 16, 16]) {
      await tester.pump(Duration(milliseconds: ms));
      if (tester.binding.transientCallbackCount > 0) running = true;
    }
    await tester.pump(const Duration(milliseconds: 50));
    if (tester.binding.transientCallbackCount > 0) running = true;
    if (!config.reduceMotion && !running && snapshot() != before) {
      note('"$label" changes state with no animation running');
    }
  }
}

void main() {
  setUpAll(loadGalleryFonts);
  if (_png.isNotEmpty) {
    renderScreens();
    return;
  }

  for (final config in configs) {
    testWidgets('$config', (tester) async {
      tester.view.physicalSize = config.size * 2.625;
      tester.view.devicePixelRatio = 2.625;
      tester.view.padding = FakeViewPadding(
        top: 24 * 2.625,
        bottom: 16 * 2.625,
      );
      tester.view.viewPadding = FakeViewPadding(
        top: 24 * 2.625,
        bottom: 16 * 2.625,
      );
      tester.platformDispatcher.textScaleFactorTestValue = config.largeText
          ? 1.3
          : 1.0;
      if (config.reduceMotion) {
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures(disableAnimations: true);
      }
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      final semantics = tester.ensureSemantics();
      final audit = Auditor(tester, config);
      final original = FlutterError.onError;
      FlutterError.onError = (details) {
        final first = details.exceptionAsString().split('\n').first;
        final at = details
            .toString()
            .split('\n')
            .where(
              (l) =>
                  l.contains('file:///') ||
                  l.contains('package:neoui') ||
                  l.contains('creator:'),
            )
            .take(3)
            .map((l) => l.trim())
            .join(' ; ');
        audit.note('ERROR $first ${at.isEmpty ? '' : '@ $at'}');
      };
      try {
        await tester.pumpWidget(
          Gallery(textDirection: config.rtl ? TextDirection.rtl : null),
        );
        await audit.wait(1500);
        if (config.dark) {
          await tester.tap(find.text('Dark'));
          await audit.wait(800);
        }
        if (!config.glass) {
          await tester.tap(find.byType(NeoSwitch).first);
          await audit.wait(1500);
        }
        final home = audit.top;
        for (final section in sections) {
          audit.where = section;
          // ignore: avoid_print
          print('${config.id}: $section');
          final button = find.ancestor(
            of: find.text(section),
            matching: find.byType(NeoButton),
          );
          await tester.ensureVisible(button);
          await audit.wait(400);
          await tester.tap(button);
          await audit.wait(1500);
          if (audit.top == home) {
            audit.note('the home button does not open the page');
            continue;
          }
          await audit.drivePage(0);
          await audit.closeTo(home);
          await audit.wait(600);
        }
        audit.where = 'home';
        await audit.drivePage(1);
        // Toasts and anything else time-limited run out.
        await audit.wait(8000);
        await audit.settle();
      } finally {
        FlutterError.onError = original;
        semantics.dispose();
      }
      final report = audit.findings.join('\n');
      if (_out.isNotEmpty) {
        File('$_out/audit_${config.id}.txt')
            .writeAsStringSync('$config\n$report\n');
      }
      expect(audit.findings, isEmpty, reason: '$config\n$report');
    }, timeout: const Timeout(Duration(minutes: 15)));
  }
}

Future<void> screenshot(WidgetTester tester, String name) async {
  final view = tester.binding.renderViews.first;
  final layer = view.debugLayer! as OffsetLayer;
  final physical = tester.view.physicalSize;
  await tester.runAsync(() async {
    final ui.Image image = await layer.toImage(
      Offset.zero & physical,
      pixelRatio: 0.4,
    );
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File('$_png/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
    image.dispose();
  });
}

void renderScreens() {
  for (final (dark, rtl) in [(false, false), (true, true)]) {
    final tag = '${dark ? 'dark' : 'light'}_${rtl ? 'rtl' : 'ltr'}';
    testWidgets('render $tag', (tester) async {
      tester.view.physicalSize = const Size(412, 915) * 2.625;
      tester.view.devicePixelRatio = 2.625;
      tester.view.padding = const FakeViewPadding(top: 63, bottom: 42);
      tester.view.viewPadding = const FakeViewPadding(top: 63, bottom: 42);
      addTearDown(tester.view.reset);
      final semantics = tester.ensureSemantics();
      final audit = Auditor(
        tester,
        AuditConfig(
          0,
          wide: true,
          dark: dark,
          glass: true,
          rtl: rtl,
          largeText: false,
          reduceMotion: false,
        ),
      );
      await tester.pumpWidget(
        Gallery(textDirection: rtl ? TextDirection.rtl : null),
      );
      await audit.wait(1500);
      if (dark) {
        await tester.tap(find.text('Dark'));
        await audit.wait(1000);
      }
      await screenshot(tester, '${tag}_home');
      final home = audit.top;
      Future<void> open(String section) async {
        final button = find.ancestor(
          of: find.text(section),
          matching: find.byType(NeoButton),
        );
        await tester.ensureVisible(button);
        await audit.wait(400);
        await tester.tap(button);
        await audit.wait(1500);
      }

      Future<void> tapText(
        String text,
        String shot, {
        bool long = false,
      }) async {
        SemanticsNode? node() {
          for (final n in audit.visibleControls()) {
            if (audit.describe(n) == text ||
                audit.describe(n).startsWith('$text ')) {
              return n;
            }
          }
          return null;
        }

        if (node() == null) {
          await tester.ensureVisible(find.text(text).first);
          await audit.wait(500);
        }
        final at = audit.rectOf(node()!).center;
        if (long) {
          // Held with frames in between, as a finger would: the context
          // menu lifts its preview while it is held.
          final hold = await tester.startGesture(at);
          await audit.wait(900);
          await hold.up();
        } else {
          await tester.tapAt(at);
        }
        await audit.wait(1200);
        await screenshot(tester, '${tag}_$shot');
        await audit.back();
        await audit.wait(600);
      }

      for (final section in sections) {
        await open(section);
        final name = section.toLowerCase().replaceAll(RegExp('[^a-z]+'), '_');
        await screenshot(tester, '${tag}_$name');
        if (section == 'Search & alerts') {
          await tapText('Delete alert', 'alert');
          await tapText('Action sheet', 'action_sheet');
          await tapText('Share', 'share_sheet');
        }
        if (section == 'Menus & sheets') {
          await tapText('Sort', 'menu');
          await tapText('Popover', 'popover');
          await tapText('Bottom sheet', 'bottom_sheet');
          await tapText('Native sheet', 'native_sheet');
          await tapText('Hold me', 'context_menu', long: true);
          // The date rows sit below the fold, not built until scrolled to.
          await tester.scrollUntilVisible(
            find.text('Starts'),
            200,
            scrollable: find.byWidget(audit.mainScrollable()!.widget),
          );
          await audit.wait(500);
          await tapText('Start date', 'date_picker');
        }
        if (section == 'Feedback & progress') {
          await tester.tap(find.text('With action'));
          await audit.wait(900);
          await screenshot(tester, '${tag}_toast');
          await audit.wait(5000);
          final scroll = audit.mainScrollable()!;
          scroll.position.jumpTo(scroll.position.maxScrollExtent);
          await audit.wait(600);
          await screenshot(tester, '${tag}_feedback_end');
        }
        if (section != 'Navigation') {
          final scroll = audit.mainScrollable();
          if (scroll != null && section != 'Feedback & progress') {
            scroll.position.jumpTo(scroll.position.maxScrollExtent);
            await audit.wait(600);
            await screenshot(tester, '${tag}_${name}_end');
          }
        }
        await audit.closeTo(home);
        await audit.wait(600);
      }
      // Persian labels on the controls.
      await tester.pumpWidget(
        MaterialApp(
          theme: NeoTheme.appTheme(
            dark ? Brightness.dark : Brightness.light,
            fonts: galleryFonts,
          ),
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: NeoTheme(
              fonts: galleryFonts,
              child: Scaffold(
                appBar: const NeoNavigationBar(title: 'نئو یو‌آی'),
                body: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    NeoSegmentedControl(
                      labels: const ['روشن', 'تیره', 'خودکار'],
                      selectedIndex: 1,
                      onChanged: (_) {},
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        const Expanded(child: Text('شیشهٔ مایع')),
                        NeoSwitch(value: true, onChanged: (_) {}),
                      ],
                    ),
                    NeoSlider(value: .3, onChanged: (_) {}),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        NeoButton(label: 'ذخیره', onPressed: () {}),
                        NeoButton(
                          label: 'اشتراک‌گذاری',
                          icon: Icons.ios_share,
                          style: NeoButtonStyle.prominentGlass,
                          onPressed: () {},
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const NeoToast(
                      message: 'در کلیپ‌بورد کپی شد',
                      icon: NeoIcon(NeoIcons.copy),
                    ),
                    const SizedBox(height: 16),
                    const NeoProgressIndicator(value: .6),
                    const SizedBox(height: 16),
                    NeoSearchBar(
                      placeholder: 'جستجوی عکس‌ها',
                      onChanged: (_) {},
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await audit.wait(1500);
      await screenshot(tester, '${tag}_persian');
      semantics.dispose();
    }, timeout: const Timeout(Duration(minutes: 10)));
  }
}
