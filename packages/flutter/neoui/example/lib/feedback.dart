import 'package:material_ui/material_ui.dart';
import 'package:neoui/neoui.dart';

/// NeoToast, NeoProgressIndicator, NeoGauge, NeoPageControl,
/// NeoFloatingIsland and NeoAccessibility, each written with its defaults:
/// the look and motion come from the package.
class FeedbackPage extends StatefulWidget {
  const FeedbackPage({super.key});
  @override
  State<FeedbackPage> createState() => _FeedbackState();
}

class _FeedbackState extends State<FeedbackPage> {
  double progress = .35;
  bool loading = false;
  double storage = .62;
  int page = 0;
  bool island = false;
  bool playing = false;
  bool reduceMotion = false;
  bool reduceTransparency = false;
  bool boldText = false;
  final pages = PageController();
  int toasts = 0;

  static const cards = [
    (Color(0xFF5E5CE6), Color(0xFF64D2FF), 'Sunrise'),
    (Color(0xFFFF9F0A), Color(0xFFFF375F), 'Desert'),
    (Color(0xFF30D158), Color(0xFF0A84FF), 'Lagoon'),
    (Color(0xFFBF5AF2), Color(0xFFFF2D55), 'Dusk'),
  ];

  @override
  void dispose() {
    pages.dispose();
    super.dispose();
  }

  Widget heading(String text) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 22, 4, 10),
    child: Text(text, style: Theme.of(context).textTheme.titleMedium),
  );

  Widget toggle(String label, bool value, ValueChanged<bool> changed) =>
      MergeSemantics(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              Expanded(child: Text(label)),
              NeoSwitch(value: value, onChanged: changed),
            ],
          ),
        ),
      );

  void toast(BuildContext c) {
    toasts++;
    showNeoToast(
      c,
      message: 'Copied to clipboard',
      icon: const NeoIcon(NeoIcons.copy),
    );
  }

  void undoToast(BuildContext c) => showNeoToast(
    c,
    message: 'Photo deleted',
    icon: const NeoIcon(NeoIcons.trashCan),
    actionLabel: 'Undo',
    onAction: () {},
  );

  void queue(BuildContext c) {
    for (final m in const ['Uploading…', 'Uploaded', 'Shared with 3 people']) {
      showNeoToast(c, message: m, duration: const Duration(milliseconds: 1400));
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return RepaintBoundary(
      child: Scaffold(
        appBar: const NeoNavigationBar(title: 'Feedback & progress'),
        body: NeoAccessibility(
          reduceMotion: reduceMotion ? true : null,
          reduceTransparency: reduceTransparency ? true : null,
          boldText: boldText ? true : null,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  heading('Toast'),
                  Builder(
                    builder: (b) => Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        NeoButton(
                          label: 'Show toast',
                          onPressed: () => toast(b),
                        ),
                        NeoButton(
                          label: 'With action',
                          onPressed: () => undoToast(b),
                        ),
                        NeoButton(
                          label: 'Queue three',
                          onPressed: () => queue(b),
                        ),
                      ],
                    ),
                  ),
                  heading('Progress'),
                  NeoProgressIndicator(
                    value: loading ? null : progress,
                    semanticLabel: 'Download',
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      NeoProgressIndicator.circular(
                        value: loading ? null : progress,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: NeoSlider(
                          value: progress,
                          semanticLabel: 'Progress',
                          onChanged: (v) => setState(() => progress = v),
                        ),
                      ),
                    ],
                  ),
                  toggle(
                    'Indeterminate',
                    loading,
                    (v) => setState(() => loading = v),
                  ),
                  Center(
                    child: NeoButton(
                      label: 'Advance 20%',
                      onPressed: () => setState(
                        () => progress = progress >= 1
                            ? 0
                            : (progress + .2).clamp(0, 1),
                      ),
                    ),
                  ),
                  heading('Gauge'),
                  NeoGauge(
                    value: storage,
                    label: 'Storage',
                    currentValueLabel: '${(storage * 128).round()} GB',
                    minLabel: '0',
                    maxLabel: '128 GB',
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      NeoGauge(
                        value: storage * 100,
                        max: 100,
                        style: NeoGaugeStyle.accessoryCircular,
                        currentValueLabel: '${(storage * 100).round()}',
                        minLabel: '0',
                        maxLabel: '100',
                        colors: const [
                          Color(0xFF30D158),
                          Color(0xFFFFD60A),
                          Color(0xFFFF453A),
                        ],
                        semanticLabel: 'Air quality',
                      ),
                      NeoGauge(
                        value: storage,
                        style: NeoGaugeStyle.accessoryCircularCapacity,
                        currentValueLabel: '${(storage * 100).round()}%',
                        semanticLabel: 'Battery',
                      ),
                    ],
                  ),
                  NeoSlider(
                    value: storage,
                    semanticLabel: 'Storage used',
                    onChanged: (v) => setState(() => storage = v),
                  ),
                  heading('Page control'),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: SizedBox(
                      height: 190,
                      child: Stack(
                        children: [
                          PageView(
                            key: const ValueKey('pages'),
                            controller: pages,
                            onPageChanged: (p) => setState(() => page = p),
                            children: [
                              for (final (a, b, name) in cards)
                                DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [a, b],
                                    ),
                                  ),
                                  child: Center(
                                    child: Text(
                                      name,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 28,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: 12,
                            child: Center(
                              child: NeoPageControl(
                                count: cards.length,
                                currentPage: page,
                                controller: pages,
                                glass: true,
                                activeColor: Colors.white,
                                onPageChanged: (p) => pages.animateToPage(
                                  p,
                                  duration: const Duration(milliseconds: 380),
                                  curve: Curves.easeInOutCubic,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: NeoPageControl(
                      count: cards.length,
                      currentPage: page,
                      onPageChanged: (p) => pages.animateToPage(
                        p,
                        duration: const Duration(milliseconds: 380),
                        curve: Curves.easeInOutCubic,
                      ),
                    ),
                  ),
                  heading('Floating island'),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: Container(
                      height: 260,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0xFF0A84FF), Color(0xFF5E5CE6)],
                        ),
                      ),
                      padding: const EdgeInsets.all(14),
                      alignment: Alignment.topCenter,
                      child: NeoFloatingIsland(
                        key: const ValueKey('island'),
                        expanded: island,
                        onExpandedChanged: (v) => setState(() => island = v),
                        accessory: NeoIcon(
                          playing ? NeoIcons.pause : NeoIcons.play,
                          size: 18,
                        ),
                        onAccessoryTap: () =>
                            setState(() => playing = !playing),
                        expandedChild: Padding(
                          // Room for the accessory at the trailing corner.
                          padding: const EdgeInsetsDirectional.fromSTEB(
                            20,
                            18,
                            64,
                            16,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Midnight City',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const Text('M83 · Hurry Up, We\'re Dreaming'),
                              const Spacer(),
                              NeoProgressIndicator(value: playing ? .42 : .4),
                              const SizedBox(height: 10),
                              GestureDetector(
                                onTap: () => setState(() => island = false),
                                child: const Text(
                                  'Collapse',
                                  style: TextStyle(fontWeight: FontWeight.w600),
                                ),
                              ),
                            ],
                          ),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            NeoIcon(NeoIcons.music, size: 16),
                            SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                'Now Playing',
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  heading('Accessibility'),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: scheme.surface,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      child: Column(
                        children: [
                          toggle(
                            'Reduce motion',
                            reduceMotion,
                            (v) => setState(() => reduceMotion = v),
                          ),
                          toggle(
                            'Reduce transparency',
                            reduceTransparency,
                            (v) => setState(() => reduceTransparency = v),
                          ),
                          toggle(
                            'Bold text',
                            boldText,
                            (v) => setState(() => boldText = v),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
