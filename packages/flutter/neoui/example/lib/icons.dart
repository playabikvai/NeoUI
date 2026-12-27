import 'package:material_ui/material_ui.dart';
import 'package:neoui/neoui.dart';

/// Every NeoIcon, searchable by name, in solid or regular style.
class IconsPage extends StatefulWidget {
  const IconsPage({super.key});
  @override
  State<IconsPage> createState() => _IconsPageState();
}

class _IconsPageState extends State<IconsPage> {
  final search = NeoSearchBarController();
  NeoIconStyle style = NeoIconStyle.solid;
  String query = '';
  NeoIconData selected = NeoIcons.house;

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  List<NeoIconData> get icons {
    final all = style == NeoIconStyle.solid ? NeoIcons.solid : NeoIcons.regular;
    final words = query.trim().toLowerCase().replaceAll(' ', '-');
    return words.isEmpty
        ? all
        : [
            for (final icon in all)
              if (icon.name.contains(words)) icon,
          ];
  }

  Duration get motion => MediaQuery.disableAnimationsOf(context)
      ? Duration.zero
      : const Duration(milliseconds: 180);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final shown = icons;
    return NeoColorBackdrop(
      child: Scaffold(
        appBar: const NeoNavigationBar(title: 'Icons'),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _Preview(icon: selected),
                      const SizedBox(height: 12),
                      NeoSearchBar(
                        controller: search,
                        placeholder: 'Search icons',
                        showMicrophone: false,
                        showClose: false,
                        onChanged: (v) => setState(() => query = v),
                      ),
                      const SizedBox(height: 12),
                      NeoSegmentedControl(
                        labels: const ['Solid', 'Regular'],
                        selectedIndex: style.index,
                        onChanged: (i) =>
                            setState(() => style = NeoIconStyle.values[i]),
                      ),
                      const SizedBox(height: 10),
                      AnimatedSwitcher(
                        duration: motion,
                        child: Text(
                          '${shown.length} icons',
                          key: ValueKey(shown.length),
                          textAlign: TextAlign.center,
                          style: TextStyle(color: scheme.onSurfaceVariant),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: motion,
                    switchInCurve: Curves.easeOut,
                    switchOutCurve: Curves.easeOut,
                    child: KeyedSubtree(
                      key: ValueKey((style, query.trim())),
                      child: shown.isEmpty
                          ? Center(
                              child: Text(
                                'No icons match “${query.trim()}”',
                                style: TextStyle(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            )
                          : GridView.builder(
                              padding: const EdgeInsets.all(12),
                              gridDelegate:
                                  const SliverGridDelegateWithMaxCrossAxisExtent(
                                    maxCrossAxisExtent: 88,
                                    mainAxisSpacing: 6,
                                    crossAxisSpacing: 6,
                                    childAspectRatio: .92,
                                  ),
                              itemCount: shown.length,
                              itemBuilder: (_, i) => _Cell(
                                icon: shown[i],
                                selected: shown[i] == selected,
                                onTap: () =>
                                    setState(() => selected = shown[i]),
                              ),
                            ),
                    ),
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

class _Preview extends StatelessWidget {
  const _Preview({required this.icon});
  final NeoIconData icon;
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            NeoIcon(icon, size: 44, color: scheme.primary),
            const SizedBox(width: 16),
            Expanded(
              child: AnimatedSwitcher(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 180),
                layoutBuilder: (current, old) => Stack(
                  alignment: AlignmentDirectional.centerStart,
                  children: [...old, ?current],
                ),
                child: Column(
                  key: ValueKey(icon),
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      icon.name,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      icon.style == NeoIconStyle.solid ? 'Solid' : 'Regular',
                      style: TextStyle(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({
    required this.icon,
    required this.selected,
    required this.onTap,
  });
  final NeoIconData icon;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: icon.name,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          decoration: BoxDecoration(
            color: selected
                ? scheme.primary.withValues(alpha: .12)
                : scheme.surface,
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.fromLTRB(4, 12, 4, 6),
          child: Column(
            children: [
              NeoIcon(
                icon,
                size: 28,
                color: selected ? scheme.primary : scheme.onSurface,
              ),
              const Spacer(),
              Text(
                icon.name,
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10.5,
                  height: 1.15,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
