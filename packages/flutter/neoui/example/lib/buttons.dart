import 'package:flutter/physics.dart';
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
    'Prominent',
    'Clear glass',
  ];
  int size = 2;
  bool enabled = true;
  final selected = ValueNotifier<NeoButtonStyle>(NeoButtonStyle.glass);
  final result = ValueNotifier<String>('Try a button');
  void choose(NeoButtonStyle style) {
    selected.value = style;
    result.value = 'Pressed · ${names[style.index]}';
  }

  @override
  void dispose() {
    selected.dispose();
    result.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scale = NeoButtonSize.values[size];
    return NeoButtonSurface(
      lightGlass: true,
      child: MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(
            MediaQuery.textScalerOf(context).scale(16) / 16 + 1 / 16,
          ),
        ),
        child: Scaffold(
          appBar: const NeoNavigationBar(title: 'Buttons'),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 36),
                children: [
                  const _PaletteCard(),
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
                    child: ValueListenableBuilder<String>(
                      valueListenable: result,
                      builder: (_, text, _) => AnimatedSwitcher(
                        duration: MediaQuery.disableAnimationsOf(context)
                            ? Duration.zero
                            : const Duration(milliseconds: 180),
                        child: Text(
                          text,
                          key: ValueKey(text),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _TestCard(
                    selected: selected,
                    scale: scale,
                    enabled: enabled,
                    onTap: choose,
                  ),
                  const SizedBox(height: 14),
                  _PanelButtons(enabled: enabled, scale: scale, onTap: choose),
                ],
              ),
            ),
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
  final ValueChanged<NeoButtonStyle> onTap;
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
                tint: style == NeoButtonStyle.prominentGlass
                    ? const Color(0xff178afa)
                    : null,
                onPressed: enabled ? () => onTap(style) : null,
              ),
            ),
        ],
      ),
    ),
  );
}

class _PaletteCard extends StatefulWidget {
  const _PaletteCard();
  @override
  State<_PaletteCard> createState() => _PaletteCardState();
}

class _PaletteCardState extends State<_PaletteCard> {
  static const palettes = [
    [Color(0xff113454), Color(0xff00a89a), Color(0xffacecbf)],
    [Color(0xff4b2159), Color(0xffcb535a), Color(0xffffb665)],
    [Color(0xff142150), Color(0xff6651be), Color(0xfff7b7de)],
  ];
  int page = 0;

  final favorites = <int>{};

  void turn(int by) => setState(() => page = (page + by) % palettes.length);
  @override
  Widget build(BuildContext context) {
    final liked = favorites.contains(page);
    return RepaintBoundary(
      child: AnimatedContainer(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 320),
        curve: Curves.easeInOut,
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
                  key: ValueKey(page),
                  style: NeoButtonStyle.clearGlass,
                  foregroundColor: Colors.white,
                  label: liked ? 'Remove favorite' : 'Favorite',
                  icon: liked ? Icons.favorite : Icons.favorite_border,
                  onPressed: () => setState(() {
                    if (!favorites.add(page)) favorites.remove(page);
                  }),
                ),
              ),
              AnimatedSwitcher(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 220),
                child: Text(
                  ['Lagoon', 'Sunset', 'Iris'][page],
                  key: ValueKey(page),
                  style: const TextStyle(
                    fontSize: 31,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 22),
              _SpringGroup(turn: turn),
            ],
          ),
        ),
      ),
    );
  }
}

class _SpringGroup extends StatefulWidget {
  const _SpringGroup({required this.turn});
  final ValueChanged<int> turn;
  @override
  State<_SpringGroup> createState() => _SpringGroupState();
}

class _SpringGroupState extends State<_SpringGroup>
    with SingleTickerProviderStateMixin {
  late final gap = AnimationController.unbounded(vsync: this, value: 5);
  bool apart = false;
  void toggle() {
    setState(() => apart = !apart);
    final target = apart ? 30.0 : 5.0;
    if (MediaQuery.disableAnimationsOf(context)) {
      gap.value = target;
      return;
    }
    final speed = gap.velocity;
    gap.animateWith(
      SpringSimulation(
        const SpringDescription(mass: 1, stiffness: 315, damping: 19),
        gap.value,
        target,
        speed,
        snapToEnd: true,
      ),
    );
  }

  @override
  void dispose() {
    gap.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final buttons = [
      NeoButton.icon(
        size: NeoButtonSize.large,
        icon: Icons.chevron_left,
        label: 'Previous',
        onPressed: () => widget.turn(-1),
      ),
      NeoButton.icon(
        size: NeoButtonSize.large,
        icon: apart ? Icons.unfold_less : Icons.unfold_more,
        label: apart ? 'Merge buttons' : 'Separate buttons',
        onPressed: toggle,
      ),
      NeoButton.icon(
        size: NeoButtonSize.large,
        icon: Icons.chevron_right,
        label: 'Next',
        onPressed: () => widget.turn(1),
      ),
    ];
    return AnimatedBuilder(
      animation: gap,
      builder: (_, _) {
        final stretch = (gap.velocity.abs() / 300).clamp(0.0, 1.0);
        return Transform.scale(
          scaleX: 1 + .035 * stretch,
          scaleY: 1 - .055 * stretch,
          transformHitTests: false,
          child: NeoGlassButtonGroup(
            gap: gap.value.clamp(0.0, 36.0),
            spacing: 16,
            children: buttons,
          ),
        );
      },
    );
  }
}

class _TestCard extends StatefulWidget {
  const _TestCard({
    required this.selected,
    required this.enabled,
    required this.scale,
    required this.onTap,
  });
  final ValueNotifier<NeoButtonStyle> selected;
  final bool enabled;
  final NeoButtonSize scale;
  final ValueChanged<NeoButtonStyle> onTap;
  @override
  State<_TestCard> createState() => _TestCardState();
}

class _TestCardState extends State<_TestCard> {
  static const palettes = [
    [Color(0xff3945aa), Color(0xffa667ce), Color(0xffffa585)],
    [Color(0xff07324a), Color(0xff087581), Color(0xff47daca)],
    [Color(0xff5d2038), Color(0xffd34456), Color(0xffffc964)],
    [Color(0xff161c37), Color(0xff343956), Color(0xff717bbd)],
  ];
  int palette = 0;
  @override
  Widget build(BuildContext context) {
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 230);
    return RepaintBoundary(
      child: AnimatedContainer(
        key: const ValueKey('button-preview'),
        duration: duration,
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: palettes[palette],
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedSwitcher(
                  duration: duration,
                  layoutBuilder: (current, old) =>
                      Stack(fit: StackFit.expand, children: [...old, ?current]),
                  child: CustomPaint(
                    key: ValueKey(palette),
                    painter: _Orbs(palette),
                  ),
                ),
              ),
            ),
            Column(
              children: [
                SizedBox(
                  height: 90,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: NeoButtonSurface(
                        lightGlass: true,
                        overGradient: true,
                        child: ValueListenableBuilder(
                          valueListenable: widget.selected,
                          builder: (_, style, _) =>
                              TweenAnimationBuilder<double>(
                                key: ValueKey(style),
                                duration: duration,
                                tween: Tween(begin: .94, end: 1),
                                curve: Curves.easeOutBack,
                                builder: (_, scale, child) =>
                                    Transform.scale(scale: scale, child: child),
                                child: NeoButton(
                                  key: ValueKey(style),
                                  style: style,
                                  label: _ButtonsPageState.names[style.index],
                                  size: widget.scale,
                                  foregroundColor:
                                      style == NeoButtonStyle.plain ||
                                          style == NeoButtonStyle.glass ||
                                          style == NeoButtonStyle.clearGlass
                                      ? Colors.white
                                      : null,
                                  tint: style == NeoButtonStyle.prominentGlass
                                      ? const Color(0xff178afa)
                                      : null,
                                  onPressed: widget.enabled
                                      ? () => widget.onTap(style)
                                      : null,
                                ),
                              ),
                        ),
                      ),
                    ),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < palettes.length; i++)
                      Semantics(
                        button: true,
                        selected: i == palette,
                        label: 'Gradient ${i + 1}',
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => setState(() => palette = i),
                          child: SizedBox.square(
                            dimension: 44,
                            child: Center(
                              child: AnimatedContainer(
                                duration: duration,
                                width: i == palette ? 27 : 21,
                                height: i == palette ? 27 : 21,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: palettes[i],
                                  ),
                                  border: Border.all(
                                    color: i == palette
                                        ? Colors.white
                                        : Colors.white54,
                                    width: i == palette ? 2 : 1,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Orbs extends CustomPainter {
  const _Orbs(this.palette);
  final int palette;
  static const colors = [
    [Color(0xff5affde), Color(0xff0064cf)],
    [Color(0xffffcb50), Color(0xffd70a64)],
    [Color(0xffe89cff), Color(0xff4920ab)],
    [Color(0xff44ceff), Color(0xff15317b)],
    [Color(0xfff99269), Color(0xffaa214e)],
    [Color(0xffb7f959), Color(0xff028770)],
  ];
  @override
  void paint(Canvas canvas, Size size) {
    final center = size.width / 2;
    void orb(double x, double y, double radius, int index) {
      final pos = Offset(x, y);
      final gradient = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: colors[(index + palette) % colors.length],
      );
      canvas.drawCircle(
        pos,
        radius,
        Paint()
          ..shader = gradient.createShader(
            Rect.fromCircle(center: pos, radius: radius),
          ),
      );
    }

    orb(5, 96, 47, 3);
    orb(size.width - 18, 18, 54, 1);
    orb(center - 55, 23, 40, 0);
    orb(center + 47, 59, 34, 2);
    orb(center - 8, 64, 18, 4);
    orb(center - 98, 72, 10, 5);
    orb(center + 91, 20, 9, 5);
  }

  @override
  bool shouldRepaint(_Orbs old) => palette != old.palette;
}
