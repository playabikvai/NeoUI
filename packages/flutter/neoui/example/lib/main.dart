import 'package:material_ui/material_ui.dart';
import 'package:neoui/neoui.dart';

Future<void> main() async {
  await NeoCore.initialize();
  runApp(const Gallery());
}

class Gallery extends StatefulWidget {
  const Gallery({super.key});
  @override
  State<Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<Gallery> {
  bool glass = true;
  double scale = 36;
  ThemeMode mode = ThemeMode.light;
  static const modes = [ThemeMode.light, ThemeMode.dark, ThemeMode.system];

  ThemeData palette(Brightness brightness) => ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xff007aff),
      brightness: brightness,
      primary: const Color(0xff087cff),
    ),
    scaffoldBackgroundColor: brightness == Brightness.light
        ? const Color(0xfff1f1f6)
        : const Color(0xff101117),
  );

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: palette(Brightness.light),
    darkTheme: palette(Brightness.dark),
    themeMode: mode,
    home: NeoTheme(
      glassEnabled: glass,
      child: Scaffold(
        body: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 24,
                ),
                children: [
                  Center(
                    child: Text(
                      'NeoUI',
                      style: TextStyle(
                        fontSize: scale,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const _Heading('Appearance'),
                  NeoGlassContainer(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        NeoSegmentedControl(
                          labels: const ['Light', 'Dark', 'Auto'],
                          selectedIndex: modes.indexOf(mode),
                          onChanged: (i) => setState(() => mode = modes[i]),
                        ),
                        const SizedBox(height: 12),
                        const Divider(height: 16),
                        MergeSemantics(
                          child: Row(
                            children: [
                              const Expanded(child: Text('Liquid Glass')),
                              NeoSwitch(
                                value: glass,
                                onChanged: (v) => setState(() => glass = v),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  _Heading('Title size · ${scale.round()}'),
                  NeoGlassContainer(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 4,
                    ),
                    child: Row(
                      children: [
                        const Text('A', style: TextStyle(fontSize: 12)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: NeoSlider(
                            min: 24,
                            max: 48,
                            value: scale,
                            semanticLabel: 'Title size',
                            onChanged: (v) => setState(() => scale = v),
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Text('A', style: TextStyle(fontSize: 22)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  NeoGlassCard(
                    child: Column(
                      children: [
                        const Text(
                          'Display settings',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 12),
                        NeoButton(
                          label: 'Restore defaults',
                          onPressed: () => setState(() {
                            glass = true;
                            scale = 36;
                            mode = ThemeMode.light;
                          }),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(start: 14, bottom: 8),
    child: Text(
      text,
      style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
    ),
  );
}
