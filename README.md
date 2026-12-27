<p align="center"><strong>In the Name of God</strong></p>

<p align="center"><img src="images/NeoUI-Banner.webp" width="460" alt="NeoUI project banner"></p>
<h1 align="center">NeoUI</h1>
<p align="center"><strong>Adaptive glass and accessible controls for mobile, web and desktop</strong></p>
<p align="center">English · <a href="README.fa.md" lang="fa">فارسی</a> · <a href="LICENSE">MIT</a></p>

**Flutter preview for Android** · [Run the settings gallery and tests](packages/flutter/neoui/README.md). This is a local development build. No package has been published.

## What we’re building

NeoUI is an open-source project that brings existing UI libraries together under a shared design system. The aim is to let developers carry choices such as color, spacing, motion and contrast across platforms while keeping familiar controls and input behavior on each one.

Inspired by **SwiftUI**, we aim to recreate the depth, translucency and fluid motion of **Liquid Glass** in NeoUI’s own visual style.

Consider a navigation bar over a scrolling photo. On a capable device, its glass surface could refract the image. Elsewhere it could use a simple blur. When someone requests reduced transparency, the bar should become opaque. The labels, focus order and actions should stay consistent throughout.

## Planned components

Names are provisional. Platform availability will be documented after testing.

### Navigation & layout

<p align="center">
  <img src="assests/gifs/navigationlayouts.gif" width="640" alt="Tab navigation">
</p>

<p dir="ltr"><code>NeoTabBar</code> · <code>NeoTabBarNative</code> · <code>NeoSidebar</code> · <code>NeoTabRail</code> · <code>NeoTabScaffold</code> · <code>NeoToolbar</code> · <code>NeoNavigationBar</code> · <code>NeoPageControl</code></p>

### Buttons & controls

<p align="center">
  <img src="assests/gifs/switch.gif" width="360" alt="Toggle switch">
  <img src="assests/gifs/buttonscontrols.gif" width="320" alt="Brightness controls">
</p>

<p dir="ltr"><code>NeoButton</code> · <code>NeoButton.icon</code> · <code>NeoGlassButtonGroup</code> · <code>NeoSlider</code> · <code>NeoSliderController</code> · <code>NeoSwitch</code> · <code>NeoSwitchController</code> · <code>NeoSegmentedControl</code> · <code>NeoStepper</code> · <code>NeoColorWell</code> · <code>NeoPopUpButton</code> · <code>NeoIcon</code></p>

### Menus & interactions

<p align="center">
  <img src="assests/gifs/menus.gif" width="195" alt="Context menu">
  <img src="assests/gifs/alerts.gif" width="245" alt="Sign-out alert">
</p>

<p dir="ltr"><code>NeoPopupMenuButton</code> · <code>NeoPopupMenuButton.icon</code> · <code>NeoActionSheet</code> · <code>NeoAlert</code> · <code>NeoContextMenu</code> · <code>NeoPopover</code> · <code>NeoToast</code></p>

### Glass & presentation

<p align="center">
  <img src="assests/gifs/glass.gif" width="330" alt="Glass navigation over a map">
</p>

<p dir="ltr"><code>NeoLiquidGlassContainer</code> · <code>NeoGlassCard</code> · <code>NeoFloatingIsland</code> · <code>NeoBottomSheet</code> · <code>NeoNativeSheet</code></p>

### Search & indicators

<p align="center">
  <img src="assests/gifs/interactions.gif" width="235" alt="Exposure adjustment">
</p>

<p dir="ltr"><code>NeoSearchBar</code> · <code>NeoSearchBarController</code> · <code>NeoProgressIndicator</code> · <code>NeoGauge</code> · <code>NeoDatePicker</code> · <code>NeoScrollEdgeEffect</code></p>

### System integration & accessibility

<p align="center">
  <img src="assests/gifs/system.gif" width="390" alt="Notification onboarding">
</p>

<p dir="ltr"><code>NeoTabBarRouteObserver</code> · <code>NeoAccessibility</code></p>

## Menus, sheets & bars (Flutter API)

These components are built on NeoUI's own glass engine (adapted from Liquidum and bundled inside `neoui`, so apps import only `package:neoui/neoui.dart`): its glass, layout and springs, measured against iOS 26. The public API is NeoUI's own (plain values, enums and callbacks), so it carries over to other platforms. Fonts and the accent come from `NeoTheme` where the component draws text of its own.

### NeoMenuItem

One row of any NeoUI menu: `NeoMenuItem(label, icon, onPressed, destructive, checked)`, `NeoMenuItem.divider()` and `NeoMenuItem.submenu(label, icon, items)`. `icon` takes any widget (`NeoIcon(NeoIcons.copy)`, `Icon(...)`); it is drawn 21pt in the row's color.

### NeoContextMenu

A long press lifts `child` over the dimmed screen and grows a glass menu out of it; a finger can slide onto a row and lift to choose it. Short taps stay the child's own.

```dart
NeoContextMenu(
  items: [
    NeoMenuItem(label: 'Copy', icon: const NeoIcon(NeoIcons.copy), onPressed: copy),
    const NeoMenuItem.divider(),
    NeoMenuItem(label: 'Delete', destructive: true, onPressed: delete),
  ],
  child: photoCard,
)
```

### NeoPopupMenuButton · NeoPopupMenuButton.icon

A glass button whose primary action is a menu that morphs out of the button. Styles: `glass`, `clearGlass`, `prominentGlass`; sizes from `NeoButtonSize`. Its label is drawn vibrantly from the glass, so its icon is an `IconData`. `NeoPopUpButton` stays the value picker (a checked list of choices).

```dart
NeoPopupMenuButton(label: 'Sort', items: [
  NeoMenuItem(label: 'Name', checked: true, onPressed: byName),
  NeoMenuItem(label: 'Date', onPressed: byDate),
])
```

### NeoPopover

`showNeoPopover` / `NeoPopover.show(context:, builder:, size:)`: a glass panel beside the widget `context` belongs to, its arrow pointing at it; it grows out of the arrow, has no dim, and a tap outside dismisses it. Completes with the value it is popped with.

### NeoBottomSheet · NeoNativeSheet

`showNeoBottomSheet` / `NeoBottomSheet.show(context:, builder:, detents:, showGrabber:, brightness:)`: the iOS 26 sheet, glass below the large detent and opaque at it, dragged between `NeoSheetDetent.medium`, `.large` and `.height(points)`. `NeoNativeSheet.show(title:, leading:, trailing:, rows:, footer:)` is a ready-made sheet in UIKit's layout (title bar with `NeoSheetButton`s, an inset list of `NeoSheetRow`s) and completes with the row that closed it.

### NeoDatePicker

`NeoDatePicker(value:, onChanged:, mode: NeoDatePickerMode.date | time | dateAndTime, firstDate:, lastDate:)`: UIKit's compact picker; a tap opens the calendar or the time wheels on glass grown out of the label.

### NeoScrollEdgeEffect

iOS 26's soft edge where content scrolls under a bar. Put it in a `Stack` over the scroll view: `NeoScrollEdgeEffect(edge: NeoScrollEdge.top, controller:, extent:, style: NeoScrollEdgeStyle.soft | dim, backgroundColor:)`. With a controller it fades in while content is under the edge.

### NeoToolbar

A page with glass bars: a navigation bar (`title`, `largeTitle`, back button via `onBack`, `leading`, `actions`) and a bottom toolbar of `items` (`NeoBarItem(icon:, label:, onPressed:, menu:, prominent:)`, `NeoBarItem.space()`), with the content scrolling under both.

```dart
NeoToolbar(
  title: 'Notes',
  onBack: () => Navigator.pop(context),
  items: [
    NeoBarItem(icon: Icons.delete_outline, semanticLabel: 'Delete', onPressed: delete),
    const NeoBarItem.space(),
    NeoBarItem(label: 'Done', prominent: true, onPressed: done),
  ],
  child: ListView(children: rows),
)
```

### NeoNavigationBar

A page's navigation bar for a `Scaffold`'s `appBar`, as UIKit's: a centered `title`, a glass back button (a chevron that follows the text direction) shown when the page can be popped (it pops, or calls `onBack`), and `actions` at the trailing end. It keeps the page's background, so it never changes color; when content scrolls under it a hairline eases in, and its height never changes.

```dart
Scaffold(
  appBar: const NeoNavigationBar(title: 'Settings'),
  body: ListView(children: rows),
)
```

## Feedback, navigation extras & accessibility (Flutter API)

Built the same way: Liquidum's glass (and its glass groups, which melt neighboring glass together) under NeoUI's own API. Colors and fonts follow `NeoTheme`; every component honors `NeoAccessibility` (reduced motion cuts its motion, reduced transparency turns its glass into a frosted surface).

### NeoToast

`showNeoToast(context, message:, icon:, actionLabel:, onAction:, duration:)`: a glass capsule that slides and fades in from the top, leaves on its own after `duration` (3 s), and goes sooner when swiped up. Toasts shown while one is up wait their turn; `NeoToast.dismissAll(context)` clears them. Screen readers announce the message. `NeoToast(...)` is also a plain widget.

```dart
showNeoToast(context, message: 'Photo deleted', actionLabel: 'Undo', onAction: undo);
```

### NeoProgressIndicator

`NeoProgressIndicator(value:)` (linear, 4pt capsule) and `NeoProgressIndicator.circular(value:, size:)`. With a `value` (0–1) it eases to each new value; with `null` it is indeterminate: the bar sweeps a segment, the circle is iOS's eight-spoke spinner. Switching between the two crossfades. Only paint changes per frame.

### NeoGauge

SwiftUI's gauge: `NeoGauge(value:, min:, max:, style: NeoGaugeStyle.linearCapacity | accessoryCircular | accessoryCircularCapacity, label:, currentValueLabel:, minLabel:, maxLabel:, color:, colors:)`. `colors` draws a gradient along the track. A new value eases into place.

### NeoPageControl

`NeoPageControl(count:, currentPage:, onPageChanged:, controller:, glass:)`: iOS's dots. The current dot stretches toward the next page and lets go of the old one; tapping before or after it pages back or forward, and dragging along the dots scrubs. With a `PageController` it follows the scroll position between pages. `glass: true` puts the dots on a glass capsule.

### NeoFloatingIsland

`NeoFloatingIsland(expanded:, onExpandedChanged:, child:, expandedChild:, accessory:, onAccessoryTap:)`: a glass pill (a mini player, a live status) that springs open into a rounded panel and back, the two contents crossfading inside the glass. The optional `accessory` sits in its own glass circle beside the pill and melts into the panel as it opens. Sizes: `collapsedWidth`, `collapsedHeight`, `expandedWidth`, `expandedHeight`, `expandedRadius`.

### NeoSidebar · NeoTabRail

Navigation for wide screens on glass, taking the same `NeoTabItem`s as `NeoTabBar`. `NeoSidebar(title:, items:, selectedIndex:, onSelected:, header:, footer:, width:)` is iPadOS 26's floating sidebar; `NeoTabRail(items:, selectedIndex:, onSelected:, showLabels:, leading:, trailing:)` is a vertical capsule of tabs. In both the selection highlight slides to the new row; rows are buttons for screen readers and keyboards. Place them yourself beside the content; `NeoTabScaffold` keeps its bottom bar.

### NeoTabBarNative

`NeoTabBarNative(items:, selectedIndex:, onSelected:, selectedColor:)`: the system's own tab bar on iOS and macOS (UIKit's `UITabBar`, through cupertino_native_better; 2–5 items, labels in `NeoTheme`'s font) and `NeoTabBar` everywhere else. `NeoTabBarNative.isNative` tells which; `forceFallback: true` always draws `NeoTabBar`.

### NeoTabBarRouteObserver

Add it to a navigator's `observers` and pass it to `NeoTabBar(routeObserver:)` (or `NeoTabBarNative`): a bar placed above that navigator slides down out of the way while a page is pushed over the first one (`hideOnPush`) or a dialog or sheet is open (`hideOnModal`), and back when they are popped. On iOS and macOS it also feeds the native bar.

```dart
final tabRoutes = NeoTabBarRouteObserver();
MaterialApp(navigatorObservers: [tabRoutes], /* ... */);
NeoTabBar(items: tabs, selectedIndex: i, onSelected: select, routeObserver: tabRoutes);
```

### NeoAccessibility

`NeoAccessibility(reduceMotion:, reduceTransparency:, boldText:, highContrast:, textScale:, child:)`: settings for everything below; anything left null follows the system. They are written into `MediaQuery` (so Flutter's own widgets follow too) and reduced transparency turns `NeoTheme`'s glass off. `NeoAccessibility.of(context)` reads them (`reduceMotion`, `reduceTransparency`, `boldText`, `highContrast`, `textScaler`, `motion(duration)`).

Menus, the date picker and the toolbar's bars now draw their labels in `NeoTheme`'s font family too.

Defaults live in the package: `NeoButton`, `NeoSwitch`, `NeoSlider`, `NeoSegmentedControl`, `NeoStepper`, `NeoTabBar` and the rest look and move as in the gallery with no styling. `NeoTheme.appTheme(brightness, fonts:, colors:)` gives the app theme they are designed on (iOS system blue, grouped background, surfaces); the accent defaults to iOS system blue (`NeoColors.accentFor`), buttons and segmented controls draw in `NeoTheme`'s fonts, switches, sliders and segmented controls cross-fade when glass is turned on or off, and a nested `NeoTheme` keeps the outer one's glass setting unless it sets `glassEnabled`. Everything stays overridable per theme or per widget.

Light or dark follows the app, not only the phone: below the outermost `NeoTheme`, the glass, menus, alerts, sheets and pickers take their brightness from the app's `Theme` (`MaterialApp.theme`/`darkTheme`/`themeMode`), so an app shown dark on a phone set to light gets dark glass, and the other way round. Switching it only rebuilds; the app is not remounted and keeps its navigation stack.

On Android, `NeoSwitch`, `NeoSlider` and `NeoSegmentedControl` are always NeoUI's own controls, drawn with glass or without it as `NeoTheme.glassEnabled` says; the system controls (through cupertino_native_better) are used only on iOS and macOS when glass is off.

## First milestone proposal

Start with a small Flutter gallery on Android. A single screen should make it easy to compare the same controls under different rendering conditions.

1. **Define the theme.** Specify light and dark colors, spacing, corner radii and motion preferences as shared design tokens.
2. **Compare surfaces.** Show an opaque card, a blurred card and a shader-based glass card over the same moving background.
3. **Exercise the controls.** Add a button, switch and tab bar. Check Persian and English layouts, large text, screen reader labels and reduced motion.
4. **Publish the evidence.** Record device, OS, renderer, frame times and memory use for each mode. Verify that controls remain usable when shaders are unavailable.

The proposed architecture shares design values and behavior specifications. Each SDK would translate them into platform APIs and keep third-party rendering code behind an adapter.

## Platform roadmap

| Target | Proposed approach |
| --- | --- |
| Flutter · Dart | First Android gallery and rendering comparison |
| Android · Kotlin / Java | Native controls for Kotlin and Java |
| Web · JavaScript / TypeScript | CSS foundations with optional Web Components for advanced effects |
| React Native · JavaScript / TypeScript | Native controls with optional blur and animation libraries |
| Desktop · C# / C++ | Keyboard navigation and resizable layouts |

## Contributing

[Open an issue](https://github.com/playabikvai/NeoUI/issues) in English or Persian to suggest a component or library. Include the target platform, a concrete interaction and how it should behave when visual effects are disabled.

`NeoIcon` icons are [Font Awesome Free](https://fontawesome.com) 6.7.2 by Fonticons, Inc., licensed under [CC BY 4.0](https://fontawesome.com/license/free) (solid and regular styles only, no brand icons; full notice in [LICENSES/FontAwesome-Free.txt](LICENSES/FontAwesome-Free.txt)).

NeoUI's glass engine is adapted from [Liquidum](https://github.com/mohamedalsamrai/liquidum) 1.1.0 by Mohammed AL-Samarraie, licensed under the MIT License (full notice in [LICENSES/Liquidum-MIT.txt](LICENSES/Liquidum-MIT.txt)).

NeoUI is an independent project. Original code is covered by the [MIT License](LICENSE). Third-party work retains its own licenses and notices.
