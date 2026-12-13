import 'package:material_ui/material_ui.dart';
import 'package:neoui/neoui.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;

class NavigationPage extends StatefulWidget {
  const NavigationPage({super.key, required this.glass});
  final bool glass;
  @override
  State<NavigationPage> createState() => _NavigationPageState();
}

class _NavigationPageState extends State<NavigationPage> {
  final controller = NeoTabController();
  bool standalone = false;
  static const destinations = [
    ('Explore', CupertinoIcons.compass, CupertinoIcons.compass_fill),
    ('Day', CupertinoIcons.sun_max, CupertinoIcons.sun_max_fill),
    ('Night', CupertinoIcons.moon, CupertinoIcons.moon_fill),
  ];
  @override
  void dispose() {
    selection.dispose();
    controller.dispose();
    super.dispose();
  }

  int count = 3, glassTint = 0, lensTint = 0;
  bool labels = true, alternate = false;
  final selection = ValueNotifier(0);
  int events = 0;
  void select(int i) {
    setState(() {
      events++;
      selection.value = i;
    });
  }

  static const tools = [
    ('Photo', CupertinoIcons.camera, CupertinoIcons.camera_fill),
    ('Video', CupertinoIcons.videocam, CupertinoIcons.videocam_fill),
    ('Audio', CupertinoIcons.mic, CupertinoIcons.mic_fill),
    ('Stars', CupertinoIcons.star, CupertinoIcons.star_fill),
    ('Places', CupertinoIcons.map, CupertinoIcons.map_fill),
  ];
  static const variants = [
    CupertinoIcons.photo_fill,
    CupertinoIcons.film_fill,
    CupertinoIcons.music_note,
    CupertinoIcons.heart_fill,
    CupertinoIcons.location_fill,
  ];
  static const tints = [
    null,
    Color(0xff0086ff),
    Color(0xff18ad88),
    Color(0xff9a59e6),
    Color(0xfff45470),
  ];
  static const names = ['Default', 'Blue', 'Mint', 'Violet', 'Rose'];
  Widget palette(String title, int current, ValueChanged<int> change) => Wrap(
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      SizedBox(width: 68, child: Text(title)),
      for (int i = 0; i < tints.length; i++)
        Semantics(
          button: true,
          selected: i == current,
          label: '$title ${names[i]}',
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => change(i),
            child: SizedBox.square(
              dimension: 44,
              child: Center(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  width: i == current ? 32 : 25,
                  height: i == current ? 32 : 25,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: tints[i] ?? Theme.of(context).dividerColor,
                    border: i == current
                        ? Border.all(
                            width: 2,
                            color: Theme.of(context).colorScheme.onSurface,
                          )
                        : null,
                  ),
                  child: i == 0 ? const Icon(Icons.block, size: 16) : null,
                ),
              ),
            ),
          ),
        ),
    ],
  );
  Widget options() {
    Widget toggle(String name, bool value, ValueChanged<bool> onChanged) =>
        SizedBox(
          height: 52,
          child: Row(
            children: [
              Expanded(child: Text(name)),
              NeoSwitch(value: value, onChanged: onChanged),
            ],
          ),
        );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Number of tabs'),
            const SizedBox(height: 10),
            NeoSegmentedControl(
              labels: const ['2', '3', '4', '5'],
              selectedIndex: count - 2,
              onChanged: (i) => setState(() {
                count = i + 2;
                if (selection.value >= count) selection.value = count - 1;
              }),
            ),
            const SizedBox(height: 10),
            toggle('Show labels', labels, (v) => setState(() => labels = v)),
            toggle(
              'Alternate icons',
              alternate,
              (v) => setState(() => alternate = v),
            ),
            const Divider(),
            palette('Glass', glassTint, (i) => setState(() => glassTint = i)),
            palette('Lens', lensTint, (i) => setState(() => lensTint = i)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final safe = MediaQuery.viewPaddingOf(context);
    final margin = EdgeInsets.fromLTRB(
      21 + safe.left,
      0,
      21 + safe.right,
      (safe.bottom - 13).clamp(21.0, double.infinity) + 6,
    );
    final items = tools.take(count).toList();
    Widget symbol(int i, IconData icon) => Transform.translate(
      offset: Offset(0, labels ? 0 : 7),
      child: Icon(alternate ? variants[i] : icon),
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Navigation')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: NeoSegmentedControl(
              labels: const ['Tab scaffold', 'Tab bar'],
              selectedIndex: standalone ? 1 : 0,
              onChanged: (i) => setState(() {
                standalone = i == 1;
              }),
            ),
          ),
          Expanded(
            child: standalone
                ? ListenableBuilder(
                    listenable: selection,
                    builder: (_, _) => Stack(
                      fit: StackFit.expand,
                      children: [
                        ListView(
                          padding: EdgeInsets.fromLTRB(
                            16,
                            6,
                            16,
                            margin.bottom + 84,
                          ),
                          children: [
                            const Text(
                              'Tab bar studio',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 14),
                            options(),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 180),
                                  child: Icon(
                                    alternate
                                        ? variants[selection.value]
                                        : items[selection.value].$3,
                                    key: ValueKey((selection.value, alternate)),
                                    size: 36,
                                    color:
                                        tints[lensTint] ??
                                        theme.colorScheme.primary,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    '${items[selection.value].$1}  ·  ${selection.value + 1} / $count\nSelections: $events',
                                  ),
                                ),
                                TextButton(
                                  onPressed: () => setState(() {
                                    selection.value = 0;
                                    events = 0;
                                    count = 3;
                                    glassTint = lensTint = 0;
                                    alternate = false;
                                    labels = true;
                                  }),
                                  child: const Text('Reset'),
                                ),
                              ],
                            ),
                          ],
                        ),
                        Positioned(
                          left: margin.left,
                          right: margin.right,
                          bottom: margin.bottom,
                          child: Center(
                            child: NeoTabBar(
                              key: ValueKey(count),
                              brightness: theme.brightness,
                              reduceTransparency: !widget.glass,
                              glassColor: tints[glassTint]?.withValues(
                                alpha: .28,
                              ),
                              lensColor: tints[lensTint]?.withValues(
                                alpha: .53,
                              ),
                              indicatorColor: tints[lensTint]?.withValues(
                                alpha: .24,
                              ),
                              selectedIndex: selection.value,
                              onSelected: select,
                              onReselected: select,
                              items: [
                                for (final (i, item) in items.indexed)
                                  NeoTabItem(
                                    icon: symbol(i, item.$2),
                                    selectedIcon: symbol(i, item.$3),
                                    label: item.$1,
                                    showLabel: labels,
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                : NeoTabScaffold(
                    controller: controller,
                    brightness: theme.brightness,
                    reduceTransparency: !widget.glass,
                    minimizeOnScroll: true,
                    barMargin: margin,
                    backgroundColor: theme.scaffoldBackgroundColor,
                    tabs: [
                      for (final (name, icon, filled) in destinations)
                        NeoTab(
                          label: name,
                          icon: icon,
                          selectedIcon: filled,
                          page: _Collection(name, filled),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _Collection extends StatelessWidget {
  const _Collection(this.name, this.icon);
  final String name;
  final IconData icon;
  static const palettes = [
    ('Lagoon', 0xff09426b, 0xff11cbad),
    ('Iris', 0xff43247d, 0xffdf83bc),
    ('Ember', 0xff85234c, 0xffff974c),
    ('Alpine', 0xff122555, 0xff529de8),
    ('Jade', 0xff054e4f, 0xff64bf81),
    ('Dusk', 0xff332259, 0xff827eff),
  ];
  @override
  Widget build(BuildContext context) => ListView.builder(
    key: PageStorageKey(name),
    padding: EdgeInsets.fromLTRB(
      16,
      8,
      16,
      100 + MediaQuery.viewPaddingOf(context).bottom,
    ),
    itemCount: palettes.length + 1,
    itemBuilder: (context, index) {
      if (index == 0)
        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Text(
            name,
            style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
          ),
        );
      final (title, a, b) = switch (name) {
        'Day' => const [
          ('Sunrise', 0xffad3750, 0xffffb84a),
          ('Coral', 0xffb63251, 0xfffe8561),
          ('Citrus', 0xff985914, 0xffffbf26),
          ('Sky', 0xff0063b9, 0xff61d7fd),
          ('Mint', 0xff00766d, 0xff72ddac),
          ('Peach', 0xffb4424e, 0xffffab82),
        ],
        'Night' => const [
          ('Midnight', 0xff070d30, 0xff433897),
          ('Orion', 0xff150b32, 0xff73378d),
          ('Eclipse', 0xff160826, 0xffad395d),
          ('Aurora', 0xff071432, 0xff009d95),
          ('Indigo', 0xff110933, 0xff573fa7),
          ('Luna', 0xff15172b, 0xff495c91),
        ],
        _ => palettes,
      }[index - 1];
      return GestureDetector(
        onTap: () => Navigator.of(context).push(
          PageRouteBuilder<void>(
            transitionsBuilder: (_, animation, _, child) =>
                FadeTransition(opacity: animation, child: child),
            pageBuilder: (page, _, _) => DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(a), Color(b)],
                ),
              ),
              child: Column(
                children: [
                  Align(
                    alignment: AlignmentDirectional.topStart,
                    child: IconButton(
                      tooltip: 'Back to $name',
                      color: Colors.white,
                      icon: const Icon(Icons.arrow_back),
                      onPressed: () => Navigator.pop(page),
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(icon, color: Colors.white, size: 56),
                          Text(
                            title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 34,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Tap $name again to return',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 104),
                ],
              ),
            ),
          ),
        ),
        child: Container(
          height: 156,
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(a), Color(b)],
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
              Icon(icon, color: Colors.white, size: 35),
            ],
          ),
        ),
      );
    },
  );
}
