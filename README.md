<p align="center"><strong>In the Name of God</strong></p>

<p align="center"><img src="images/NeoUI-Banner.webp" width="460" alt="NeoUI project banner"></p>
<h1 align="center">NeoUI</h1>
<p align="center"><strong>Adaptive glass and accessible controls for mobile, web and desktop</strong></p>
<p align="center">English · <a href="README.fa.md" lang="fa">فارسی</a> · <a href="LICENSE">MIT</a></p>

**Project kickoff · December 2026** — Research and design are underway. This repository documents the proposed first build. There is no installable SDK or runnable demo yet.

## What we’re building

NeoUI is an open-source project that brings existing UI libraries together under a shared design system. The aim is to let developers carry choices such as color, spacing, motion and contrast across platforms while keeping familiar controls and input behavior on each one.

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
  <img src="assests/gifs/buttonscontrols.gif" width="320" alt="Brightness controls">
  <img src="assests/gifs/switch.gif" width="360" alt="Toggle switch">
</p>

<p dir="ltr"><code>NeoButton</code> · <code>NeoButton.icon</code> · <code>NeoGlassButtonGroup</code> · <code>NeoSlider</code> · <code>NeoSliderController</code> · <code>NeoSwitch</code> · <code>NeoSwitchController</code> · <code>NeoSegmentedControl</code> · <code>NeoStepper</code> · <code>NeoColorWell</code> · <code>NeoPopUpButton</code> · <code>NeoIcon</code></p>

### Menus & interactions

<p align="center">
  <img src="assests/gifs/menus.gif" width="195" alt="Context menu">
  <img src="assests/gifs/alerts.gif" width="245" alt="Sign-out alert">
  <img src="assests/gifs/interactions.gif" width="235" alt="Exposure adjustment">
</p>

<p dir="ltr"><code>NeoPopupMenuButton</code> · <code>NeoPopupMenuButton.icon</code> · <code>NeoActionSheet</code> · <code>NeoAlert</code> · <code>NeoContextMenu</code> · <code>NeoPopover</code> · <code>NeoToast</code></p>

### Glass & presentation

<p align="center">
  <img src="assests/gifs/glass.gif" width="330" alt="Glass navigation over a map">
</p>

<p dir="ltr"><code>NeoLiquidGlassContainer</code> · <code>NeoGlassCard</code> · <code>NeoFloatingIsland</code> · <code>NeoBottomSheet</code> · <code>NeoNativeSheet</code></p>

### Search & indicators

<!-- ![Search & indicators](assests/gifs/search.gif) -->

<p dir="ltr"><code>NeoSearchBar</code> · <code>NeoSearchBarController</code> · <code>NeoProgressIndicator</code> · <code>NeoGauge</code> · <code>NeoDatePicker</code> · <code>NeoScrollEdgeEffect</code></p>

### System integration & accessibility

<p align="center">
  <img src="assests/gifs/system.gif" width="390" alt="Notification onboarding">
</p>

<p dir="ltr"><code>NeoTabBarRouteObserver</code> · <code>NeoAccessibility</code></p>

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
| Android · Kotlin / Java | Compose controls and interoperability with Android Views |
| Web · JavaScript / TypeScript | CSS foundations with optional Web Components for advanced effects |
| React Native · JavaScript / TypeScript | Native controls with optional blur and animation libraries |
| Desktop · C# / C++ | Evaluate Avalonia and Qt Quick independently |

iOS app development is outside the current scope.

## Research and participation

We’re evaluating [Adaptive Liquid Glass](https://pub.dev/packages/adaptive_liquid_glass) for Android rendering, [Cupertino Native Better](https://pub.dev/packages/cupertino_native_better) for fallback patterns and [LiquidGlass.dev](https://liquidglass.dev/) for web effects. These are research candidates. Adoption depends on performance, accessibility, compatibility and license review.

[Open an issue](https://github.com/playabikvai/NeoUI/issues) in English or Persian to suggest a component or library. Include the target platform, a concrete interaction and how it should behave when visual effects are disabled.

NeoUI is an independent project. Original code is covered by the [MIT License](LICENSE). Third-party work retains its own licenses and notices.
