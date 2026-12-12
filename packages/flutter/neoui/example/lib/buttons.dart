import 'package:material_ui/material_ui.dart';
import 'package:neoui/neoui.dart';

class ButtonsPage extends StatefulWidget {
  const ButtonsPage({super.key});
  @override
  State<ButtonsPage> createState() => _ButtonsPageState();
}

class _ButtonsPageState extends State<ButtonsPage> {
  static const names = [
    'Plain',
    'Gray',
    'Tinted',
    'Bordered',
    'Bordered prominent',
    'Filled',
    'Glass',
    'Prominent glass',
    'Clear glass',
  ];
  static const palettes = [
    [Color(0xff113454), Color(0xff00a89a), Color(0xffacecbf)],
    [Color(0xff4b2159), Color(0xffcb535a), Color(0xffffb665)],
    [Color(0xff142150), Color(0xff6651be), Color(0xfff7b7de)],
  ];
  int page = 0;
  bool apart = false;
  final favorites = <int>{};
  int size = 2;
  bool enabled = true;
  String result = 'Try a button';
  void turn(int by) => setState(() => page = (page + by) % palettes.length);
  @override
  Widget build(BuildContext context) {
    final liked = favorites.contains(page);
    final scale = NeoButtonSize.values[size];
    return Scaffold(
      appBar: AppBar(title: const Text('Buttons')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 36),
            children: [
              RepaintBoundary(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(26),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: palettes[page],
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      children: [
                        Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: NeoButton.icon(
                            style: NeoButtonStyle.clearGlass,
                            foregroundColor: Colors.white,
                            label: liked ? 'Remove favorite' : 'Favorite',
                            icon: liked
                                ? Icons.favorite
                                : Icons.favorite_border,
                            onPressed: () => setState(() {
                              if (!favorites.add(page)) favorites.remove(page);
                            }),
                          ),
                        ),
                        Text(
                          ['Lagoon', 'Sunset', 'Iris'][page],
                          style: const TextStyle(
                            fontSize: 31,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 22),
                        TweenAnimationBuilder<double>(
                          tween: Tween(end: apart ? 30.0 : 1.0),
                          duration: MediaQuery.disableAnimationsOf(context)
                              ? Duration.zero
                              : const Duration(milliseconds: 360),
                          curve: Curves.easeInOutCubic,
                          builder: (context, gap, _) => NeoGlassButtonGroup(
                            gap: gap,
                            spacing: 16,
                            children: [
                              NeoButton.icon(
                                size: NeoButtonSize.large,
                                icon: Icons.chevron_left,
                                label: 'Previous',
                                onPressed: () => turn(-1),
                              ),
                              NeoButton.icon(
                                size: NeoButtonSize.large,
                                icon: apart
                                    ? Icons.unfold_less
                                    : Icons.unfold_more,
                                label: apart
                                    ? "Merge buttons"
                                    : "Separate buttons",
                                onPressed: () => setState(() => apart = !apart),
                              ),
                              NeoButton.icon(
                                size: NeoButtonSize.large,
                                icon: Icons.chevron_right,
                                label: 'Next',
                                onPressed: () => turn(1),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              NeoSegmentedControl(
                labels: const ['XS', 'S', 'M', 'L', 'XL'],
                selectedIndex: size,
                onChanged: (v) => setState(() => size = v),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Expanded(child: Text('Enabled')),
                  NeoSwitch(
                    value: enabled,
                    onChanged: (v) => setState(() => enabled = v),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Semantics(
                liveRegion: true,
                child: Text(result, textAlign: TextAlign.center),
              ),
              const SizedBox(height: 12),
              _PanelButtons(
                enabled: enabled,
                scale: scale,
                onTap: (name) => setState(() => result = 'Pressed · $name'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PanelButtons extends StatelessWidget {
  const _PanelButtons({
    required this.enabled,
    required this.scale,
    required this.onTap,
  });
  final bool enabled;
  final NeoButtonSize scale;
  final ValueChanged<String> onTap;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(24),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      child: Column(
        children: [
          for (final style in NeoButtonStyle.values)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 7),
              child: NeoButton(
                label: _ButtonsPageState.names[style.index],
                style: style,
                size: scale,
                icon: style == NeoButtonStyle.prominentGlass ? Icons.add : null,
                onPressed: enabled
                    ? () => onTap(_ButtonsPageState.names[style.index])
                    : null,
              ),
            ),
        ],
      ),
    ),
  );
}
