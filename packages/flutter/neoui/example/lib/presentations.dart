import 'package:material_ui/material_ui.dart';
import 'package:neoui/neoui.dart';

/// NeoSearchBar, NeoAlert and NeoActionSheet, each written with its
/// defaults: the look and motion come from the package.
class PresentationsPage extends StatefulWidget {
  const PresentationsPage({super.key});
  @override
  State<PresentationsPage> createState() => _PresentationsState();
}

class _PresentationsState extends State<PresentationsPage> {
  static const photos = [
    'Iris',
    'Sunrise',
    'Harbor',
    'Desert',
    'Forest',
    'Glacier',
  ];
  final search = NeoSearchBarController();
  String query = '';
  String last = 'Nothing chosen yet';
  final GlobalKey shareKey = GlobalKey();

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  void chose(String what) => setState(() => last = what);

  Future<void> simpleAlert() async {
    final a = await showNeoAlert(
      context: context,
      title: 'Saved',
      message: 'Your photo was added to the album.',
    );
    if (a != null) chose('Alert: ${a.label}');
  }

  Future<void> deleteAlert() async {
    final a = await showNeoAlert(
      context: context,
      title: 'Delete photo?',
      message: "This can't be undone.",
      actions: const [
        NeoAlertAction(label: 'Cancel', cancel: true),
        NeoAlertAction(label: 'Delete', destructive: true),
      ],
    );
    chose('Delete alert: ${a?.label ?? 'dismissed'}');
  }

  Future<void> renameAlert() async {
    final name = TextEditingController(text: 'Sunrise');
    final a = await showNeoAlert(
      context: context,
      title: 'Rename album',
      fields: [NeoAlertField(controller: name, placeholder: 'Name')],
      actions: const [
        NeoAlertAction(label: 'Cancel', cancel: true),
        NeoAlertAction(label: 'Save'),
      ],
    );
    final text = name.text;
    // Disposed once the alert's field is gone from the screen.
    WidgetsBinding.instance.addPostFrameCallback((_) => name.dispose());
    chose(a?.label == 'Save' ? 'Renamed to "$text"' : 'Rename cancelled');
  }

  Future<void> sheet({BuildContext? from}) async {
    final a = await showNeoActionSheet(
      context: context,
      title: 'Share photo',
      message: from == null ? null : 'Opened from its button',
      source: from,
      actions: const [
        NeoAlertAction(label: 'Copy link'),
        NeoAlertAction(label: 'Save to Files'),
        NeoAlertAction(label: 'Delete', destructive: true),
        NeoAlertAction(label: 'Cancel', cancel: true),
      ],
    );
    chose('Action sheet: ${a?.label ?? 'dismissed'}');
  }

  @override
  Widget build(BuildContext context) {
    final shown = [
      for (final p in photos)
        if (p.toLowerCase().contains(query.toLowerCase())) p,
    ];
    final motion = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 220);
    return RepaintBoundary(
      child: Scaffold(
        appBar: AppBar(title: const Text('Search & alerts')),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                NeoSearchBar(
                  key: const ValueKey('demo-search'),
                  controller: search,
                  placeholder: 'Search photos',
                  onChanged: (v) => setState(() => query = v),
                ),
                const SizedBox(height: 12),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  // Every row stays in place and folds away or back, so
                  // filtering never jumps.
                  child: Column(
                    children: [
                      for (final p in photos)
                        _Fold(
                          key: ValueKey(p),
                          shown: shown.contains(p),
                          duration: motion,
                          child: RepaintBoundary(
                            child: ListTile(title: Text(p)),
                          ),
                        ),
                      _Fold(
                        shown: shown.isEmpty,
                        duration: motion,
                        child: const Padding(
                          padding: EdgeInsets.all(20),
                          child: Text('No photos match'),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                NeoButtonSurface(
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      NeoButton(label: 'Alert', onPressed: simpleAlert),
                      NeoButton(label: 'Delete alert', onPressed: deleteAlert),
                      NeoButton(
                        label: 'Alert with field',
                        onPressed: renameAlert,
                      ),
                      NeoButton(label: 'Action sheet', onPressed: sheet),
                      Builder(
                        key: shareKey,
                        builder: (b) => NeoButton.icon(
                          icon: Icons.ios_share,
                          label: 'Share',
                          onPressed: () => sheet(from: b),
                        ),
                      ),
                    ],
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

class _Fold extends StatelessWidget {
  const _Fold({
    super.key,
    required this.shown,
    required this.duration,
    required this.child,
  });
  final bool shown;
  final Duration duration;
  final Widget child;

  @override
  Widget build(BuildContext context) => ClipRect(
    child: AnimatedAlign(
      alignment: Alignment.topCenter,
      heightFactor: shown ? 1 : 0,
      duration: duration,
      curve: Curves.easeOutCubic,
      child: AnimatedOpacity(
        opacity: shown ? 1 : 0,
        duration: duration,
        child: IgnorePointer(ignoring: !shown, child: child),
      ),
    ),
  );
}
