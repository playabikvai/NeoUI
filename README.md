<p align="center"><img src="images/NeoUI.png" width="180" alt="NeoUI project icon"></p>
<h1 align="center">NeoUI</h1>
<p align="center"><strong>Adaptive glass and accessible controls for mobile, web and desktop</strong></p>
<p align="center">English · <a href="README.fa.md" lang="fa">فارسی</a> · <a href="LICENSE">MIT</a></p>

**Project kickoff · December 2026** — Research and design are underway. This repository documents the proposed first build. There is no installable SDK or runnable demo yet.

## What we’re building

NeoUI is an open-source project that brings existing UI libraries together under a shared design system. The aim is to let developers carry choices such as color, spacing, motion and contrast across platforms while keeping familiar controls and input behavior on each one.

Consider a navigation bar over a scrolling photo. On a capable device, its glass surface could refract the image. Elsewhere it could use a simple blur. When someone requests reduced transparency, the bar should become opaque. The labels, focus order and actions should stay consistent throughout.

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
