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

<p dir="ltr"><code>NeoTabBar</code> · <code>NeoTabBarNative</code> · <code>NeoSidebar</code> · <code>NeoTabRail</code> · <code>NeoTabScaffold</code> · <code>NeoToolbar</code> · <code>NeoPageControl</code></p>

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

These components are built on the vendored Liquidum package: its glass, layout and springs, measured against iOS 26. The public API is NeoUI's own (plain values, enums and callbacks), so it carries over to other platforms. Fonts and the accent come from `NeoTheme` where the component draws text of its own.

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

NeoUI is an independent project. Original code is covered by the [MIT License](LICENSE). Third-party work retains its own licenses and notices.
