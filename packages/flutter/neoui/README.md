# NeoUI for Flutter · Android preview

Use Flutter 3.50.3 and an Android SDK with platform 36. From this directory, run

```sh
flutter pub get
flutter test
cd example
flutter pub get
flutter test
flutter run
```

For a local app, add this directory as a path dependency named `neoui`.
Import `package:neoui/neoui.dart`. Call `await NeoCore.initialize()` before
`runApp` to preload shaders. Place `NeoTheme` inside your MaterialApp.
Use the same Material library as the [gallery](example/lib/main.dart) to share theme data.

```dart
NeoTheme(
  glassEnabled: true,
  child: NeoGlassCard(
    child: NeoButton(label: 'Save', onPressed: save),
  ),
)
```

The host owns state. Pass a value and update it in `onChanged` for
`NeoSlider` and `NeoSwitch`. A null callback disables a control.
For `NeoButton.icon`, supply an IconData and an accessible label.

## Rendering

Cupertino Native Better handles text and icon buttons. Its Android fallback
supplies the switch, slider and segmented control when glass is off. A local
Material bridge keeps those controls compatible with the host theme.

On Android the upstream native glass container passes its child through.
Adaptive Liquid Glass supplies the glass surface and the moving lenses for
those three controls in glass mode. Real refraction depends on the renderer.
Visual reference: [Display settings](https://github.com/gunumdogdu/cupertino_native_better/blob/main/screenshots/display.gif).
The test runner cannot verify hardware refraction, native typography or haptics.

Before marking Android support stable, compare the gallery on a physical
device with glass on and off, test TalkBack and large text, and measure
frame times and memory in profile mode. See the [license inventory](../../../THIRD_PARTY_LICENSES).
