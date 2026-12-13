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
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pages = [
      for (final (name, _, icon) in destinations) _Collection(name, icon),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Navigation')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: NeoSegmentedControl(
              labels: const ['Tab scaffold', 'Tab bar'],
              selectedIndex: standalone ? 1 : 0,
              onChanged: (i) => setState(() => standalone = i == 1),
            ),
          ),
          Expanded(
            child: standalone
                ? ListenableBuilder(
                    listenable: controller,
                    builder: (_, _) => Stack(
                      fit: StackFit.expand,
                      children: [
                        IndexedStack(index: controller.index, children: pages),
                        Positioned(
                          left: 20,
                          right: 20,
                          bottom: MediaQuery.paddingOf(context).bottom + 12,
                          child: Center(
                            child: NeoTabBar(
                              brightness: theme.brightness,
                              reduceTransparency: !widget.glass,
                              selectedIndex: controller.index,
                              onSelected: (i) => controller.index = i,
                              items: [
                                for (final (name, icon, filled) in destinations)
                                  NeoTabItem(
                                    icon: Icon(icon),
                                    selectedIcon: Icon(filled),
                                    label: name,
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
                    backgroundColor: theme.scaffoldBackgroundColor,
                    tabs: [
                      for (final (i, item) in destinations.indexed)
                        NeoTab(
                          label: item.$1,
                          icon: item.$2,
                          selectedIcon: item.$3,
                          page: pages[i],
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
      return Container(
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
      );
    },
  );
}
