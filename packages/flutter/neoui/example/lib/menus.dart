import 'package:material_ui/material_ui.dart';
import 'package:neoui/neoui.dart';

/// The same slide and fade the gallery pushes its pages with.
Route<void> galleryRoute(WidgetBuilder builder) => PageRouteBuilder<void>(
  transitionDuration: const Duration(milliseconds: 380),
  reverseTransitionDuration: const Duration(milliseconds: 260),
  transitionsBuilder: (_, a, _, child) => SlideTransition(
    position: a.drive(
      Tween(begin: const Offset(0.12, 0), end: Offset.zero).chain(
        CurveTween(curve: const Interval(0.12, 1, curve: Curves.easeOutCubic)),
      ),
    ),
    child: FadeTransition(
      opacity: a.drive(
        CurveTween(curve: const Interval(0.12, 0.8, curve: Curves.easeOut)),
      ),
      child: RepaintBoundary(child: child),
    ),
  ),
  pageBuilder: (context, _, _) => builder(context),
);

/// NeoContextMenu, NeoPopupMenuButton, NeoPopover, NeoBottomSheet,
/// NeoNativeSheet, NeoDatePicker, NeoScrollEdgeEffect and NeoToolbar, each
/// written with its defaults: the look and motion come from the package.
class MenusPage extends StatefulWidget {
  const MenusPage({super.key});
  @override
  State<MenusPage> createState() => _MenusState();
}

class _MenusState extends State<MenusPage> {
  String last = 'Nothing chosen yet';
  String sort = 'Name';
  bool favorite = false;
  DateTime date = DateTime(2026, 12, 18, 9, 30);
  final edge = ScrollController();

  @override
  void dispose() {
    edge.dispose();
    super.dispose();
  }

  void chose(String what) => setState(() => last = what);

  List<NeoMenuItem> get sortItems => [
    for (final s in const ['Name', 'Date', 'Size'])
      NeoMenuItem(
        label: s,
        checked: s == sort,
        onPressed: () {
          setState(() => sort = s);
          chose('Sorted by $s');
        },
      ),
  ];

  Future<void> popover(BuildContext from) async {
    final v = await showNeoPopover<String>(
      context: from,
      builder: (c) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Text size',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            NeoButtonSurface(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final s in const ['Small', 'Large']) ...[
                    NeoButton(
                      label: s,
                      onPressed: () => Navigator.of(c).pop(s),
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
    chose('Popover: ${v ?? 'dismissed'}');
  }

  Future<void> bottomSheet() async {
    final v = await showNeoBottomSheet<String>(
      context: context,
      showGrabber: true,
      builder: (c) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 36, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Sunrise',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            const Text('Drag between the medium and large detents.'),
            const SizedBox(height: 20),
            NeoButton(
              label: 'Add to album',
              style: NeoButtonStyle.prominentGlass,
              onPressed: () => Navigator.of(c).pop('Added'),
            ),
          ],
        ),
      ),
    );
    chose('Bottom sheet: ${v ?? 'dismissed'}');
  }

  Future<void> nativeSheet() async {
    final row = await NeoNativeSheet.show(
      context: context,
      title: 'Photo options',
      trailing: const [NeoSheetButton(label: 'Done', bold: true)],
      footer: 'Choose what happens to this photo.',
      rows: [
        NeoSheetRow(
          title: 'Favorite',
          icon: const NeoIcon(NeoIcons.heart),
          checked: favorite,
          onTap: () => setState(() => favorite = !favorite),
        ),
        NeoSheetRow(
          title: 'Share',
          subtitle: 'Messages, Mail and more',
          icon: const NeoIcon(NeoIcons.share),
          onTap: () {},
        ),
        NeoSheetRow(
          title: 'Delete',
          icon: const NeoIcon(NeoIcons.trashCan),
          destructive: true,
          onTap: () {},
        ),
      ],
    );
    chose('Native sheet: ${row?.title ?? 'closed'}');
  }

  void toolbarPage() => Navigator.of(context).push(
    galleryRoute(
      (_) => NeoTheme(
        glassEnabled: NeoTheme.of(context).glassEnabled,
        child: const ToolbarDemoPage(),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final motion = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 220);
    Widget heading(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(4, 20, 4, 10),
      child: Text(text, style: Theme.of(context).textTheme.titleMedium),
    );
    return RepaintBoundary(
      child: Scaffold(
        appBar: AppBar(title: const Text('Menus & sheets')),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                heading('Context menu'),
                Center(
                  child: NeoContextMenu(
                    items: [
                      NeoMenuItem(
                        label: 'Copy',
                        icon: const NeoIcon(NeoIcons.copy),
                        onPressed: () => chose('Context menu: Copy'),
                      ),
                      NeoMenuItem(
                        label: favorite ? 'Unfavorite' : 'Favorite',
                        icon: NeoIcon(
                          favorite ? NeoIcons.heart : NeoIcons.heartRegular,
                        ),
                        onPressed: () {
                          setState(() => favorite = !favorite);
                          chose(favorite ? 'Favorited' : 'Unfavorited');
                        },
                      ),
                      NeoMenuItem.submenu(
                        label: 'Sort by',
                        icon: const NeoIcon(NeoIcons.sort),
                        items: sortItems,
                      ),
                      const NeoMenuItem.divider(),
                      NeoMenuItem(
                        label: 'Delete',
                        icon: const NeoIcon(NeoIcons.trashCan),
                        destructive: true,
                        onPressed: () => chose('Context menu: Delete'),
                      ),
                    ],
                    child: Container(
                      key: const ValueKey('context-card'),
                      width: 220,
                      height: 140,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(13),
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFFFF9F0A), Color(0xFFFF375F)],
                        ),
                      ),
                      alignment: Alignment.bottomLeft,
                      padding: const EdgeInsets.all(14),
                      child: const Text(
                        'Hold me',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
                heading('Menu buttons'),
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    NeoPopupMenuButton(label: 'Sort', items: sortItems),
                    NeoPopupMenuButton(
                      label: 'Add',
                      icon: Icons.add,
                      style: NeoPopupMenuStyle.prominentGlass,
                      items: [
                        NeoMenuItem(
                          label: 'Photo',
                          icon: const NeoIcon(NeoIcons.image),
                          onPressed: () => chose('Add: Photo'),
                        ),
                        NeoMenuItem(
                          label: 'Folder',
                          icon: const NeoIcon(NeoIcons.folder),
                          onPressed: () => chose('Add: Folder'),
                        ),
                      ],
                    ),
                    NeoPopupMenuButton.icon(
                      icon: Icons.more_horiz,
                      semanticLabel: 'More',
                      items: [
                        NeoMenuItem(
                          label: 'Share',
                          icon: const NeoIcon(NeoIcons.share),
                          onPressed: () => chose('More: Share'),
                        ),
                        NeoMenuItem(
                          label: 'Bookmark',
                          icon: const NeoIcon(NeoIcons.bookmark),
                          onPressed: () => chose('More: Bookmark'),
                        ),
                      ],
                    ),
                    NeoPopUpButton<String>(
                      items: const {
                        'Name': 'Name',
                        'Date': 'Date',
                        'Size': 'Size',
                      },
                      value: sort,
                      semanticLabel: 'Sort order',
                      onChanged: (v) {
                        setState(() => sort = v);
                        chose('Sorted by $v');
                      },
                    ),
                  ],
                ),
                heading('Popover & sheets'),
                NeoButtonSurface(
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      Builder(
                        builder: (b) => NeoButton(
                          label: 'Popover',
                          onPressed: () => popover(b),
                        ),
                      ),
                      NeoButton(label: 'Bottom sheet', onPressed: bottomSheet),
                      NeoButton(label: 'Native sheet', onPressed: nativeSheet),
                      NeoButton(label: 'Toolbar page', onPressed: toolbarPage),
                    ],
                  ),
                ),
                heading('Date picker'),
                Row(
                  children: [
                    const Expanded(child: Text('Starts')),
                    NeoDatePicker(
                      value: date,
                      semanticLabel: 'Start date',
                      onChanged: (d) {
                        setState(() => date = d);
                        chose('Date: ${d.year}-${d.month}-${d.day}');
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Expanded(child: Text('Time')),
                    NeoDatePicker(
                      value: date,
                      mode: NeoDatePickerMode.time,
                      semanticLabel: 'Start time',
                      onChanged: (d) {
                        setState(() => date = d);
                        chose(
                          'Time: ${d.hour}:${d.minute.toString().padLeft(2, '0')}',
                        );
                      },
                    ),
                  ],
                ),
                heading('Scroll edge effect'),
                ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: SizedBox(
                    height: 240,
                    child: ColoredBox(
                      color: scheme.surface,
                      child: Stack(
                        children: [
                          ListView.builder(
                            key: const ValueKey('edge-list'),
                            controller: edge,
                            padding: const EdgeInsets.only(top: 52, bottom: 8),
                            itemCount: 24,
                            itemBuilder: (_, i) => SizedBox(
                              height: 44,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text('Photo ${i + 1}'),
                                ),
                              ),
                            ),
                          ),
                          NeoScrollEdgeEffect(
                            controller: edge,
                            extent: 48,
                            backgroundColor: scheme.surface,
                          ),
                          NeoScrollEdgeEffect(
                            edge: NeoScrollEdge.bottom,
                            controller: edge,
                            extent: 0,
                            backgroundColor: scheme.surface,
                          ),
                          const Positioned(
                            left: 16,
                            top: 14,
                            child: Text(
                              'Library',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Center(
                  child: AnimatedSwitcher(
                    duration: motion,
                    transitionBuilder: (child, a) => FadeTransition(
                      opacity: a,
                      child: SizeTransition(
                        sizeFactor: a,
                        alignment: Alignment.topCenter,
                        child: child,
                      ),
                    ),
                    child: Text(last, key: ValueKey(last)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// NeoToolbar: a page with glass bars at the top and bottom.
class ToolbarDemoPage extends StatefulWidget {
  const ToolbarDemoPage({super.key});
  @override
  State<ToolbarDemoPage> createState() => _ToolbarDemoState();
}

class _ToolbarDemoState extends State<ToolbarDemoPage> {
  int notes = 24;
  bool grid = false;

  @override
  Widget build(BuildContext context) => NeoToolbar(
    title: 'Notes',
    largeTitle: true,
    onBack: () => Navigator.of(context).maybePop(),
    actions: [
      NeoBarItem(
        icon: Icons.more_horiz,
        semanticLabel: 'More',
        menu: [
          NeoMenuItem(
            label: grid ? 'View as list' : 'View as grid',
            onPressed: () => setState(() => grid = !grid),
          ),
          NeoMenuItem(
            label: 'Select all',
            icon: const NeoIcon(NeoIcons.check),
            onPressed: () {},
          ),
        ],
      ),
    ],
    items: [
      NeoBarItem(
        icon: Icons.delete_outline,
        semanticLabel: 'Delete',
        onPressed: notes > 0 ? () => setState(() => notes--) : null,
      ),
      const NeoBarItem.space(),
      NeoBarItem(
        label: 'New note',
        prominent: true,
        onPressed: () => setState(() => notes++),
      ),
    ],
    child: ListView.builder(
      itemCount: notes,
      itemBuilder: (context, i) => Padding(
        key: ValueKey(i),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Note ${i + 1}', style: Theme.of(context).textTheme.bodyLarge),
            Text(
              'Scrolls under the glass bars',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
