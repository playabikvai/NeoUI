import 'package:material_ui/material_ui.dart';
import 'package:neoui/neoui.dart';

class ControlsPage extends StatefulWidget {
  const ControlsPage({super.key});
  @override
  State<ControlsPage> createState() => _ControlsState();
}

class _ControlsState extends State<ControlsPage> {
  static const colors = Color(0xff087cff);
  static const repeat = {0: 'Never', 1: 'Daily', 2: 'Weekly', 3: 'Monthly'};
  final reminder = NeoSwitchController(value: true);
  final minutes = NeoSliderController(min: 0, max: 60, value: 15);
  double guests = 2;
  int cycle = 0;
  final backdrop = SnapshotController();
  final color = ValueNotifier(colors);
  @override
  void dispose() {
    backdrop.dispose();
    color.dispose();
    minutes.dispose();
    reminder.dispose();
    super.dispose();
  }

  void reset() {
    reminder.setValue(true);
    minutes.setValue(15);
    setState(() {
      guests = 2;
      cycle = 0;
      color.value = colors;
    });
  }

  Duration get motion => MediaQuery.disableAnimationsOf(context)
      ? Duration.zero
      : const Duration(milliseconds: 190);
  Widget line(String label, Widget control) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    child: Row(
      children: [
        Expanded(
          child: AnimatedSwitcher(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 120),
            layoutBuilder: (current, old) => Stack(
              alignment: AlignmentDirectional.centerStart,
              children: [...old, ?current],
            ),
            child: Text(label, key: ValueKey(label)),
          ),
        ),
        control,
      ],
    ),
  );
  @override
  Widget build(BuildContext context) => SnapshotWidget(
    controller: backdrop,
    mode: SnapshotMode.permissive,
    child: Scaffold(
      appBar: AppBar(title: const Text('Controls')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'Event preview',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 16),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Column(
                  children: [
                    line(
                      'Guests · ${guests.toInt()}',
                      NeoStepper(
                        value: guests,
                        min: 1,
                        max: 20,
                        onChanged: (v) => setState(() => guests = v),
                      ),
                    ),
                    const Divider(height: 1),
                    ValueListenableBuilder(
                      valueListenable: color,
                      builder: (_, current, _) => NeoColorWell(
                        label: 'Event color',
                        onPanelVisibility: (visible) {
                          if (mounted) backdrop.allowSnapshotting = visible;
                        },
                        color: current,
                        onChanged: (v) => color.value = v,
                      ),
                    ),
                    const Divider(height: 1),
                    line(
                      'Repeat',
                      NeoPopUpButton<int>(
                        items: repeat,
                        value: cycle,
                        onChanged: (v) => setState(() => cycle = v),
                      ),
                    ),
                    const Divider(height: 1),
                    line(
                      'Reminder',
                      NeoSwitch.controlled(
                        controller: reminder,
                        semanticLabel: 'Reminder',
                      ),
                    ),
                    ListenableBuilder(
                      listenable: reminder,
                      builder: (_, _) => AnimatedSize(
                        duration: MediaQuery.disableAnimationsOf(context)
                            ? Duration.zero
                            : const Duration(milliseconds: 200),
                        curve: Curves.easeInOut,
                        child: reminder.value
                            ? Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                child: NeoSlider.controlled(
                                  controller: minutes,
                                  divisions: 4,
                                  semanticLabel: 'Minutes before event',
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  ValueListenableBuilder(
                    valueListenable: color,
                    builder: (_, current, _) => AnimatedContainer(
                      duration: motion,
                      height: 46,
                      width: 6,
                      decoration: BoxDecoration(
                        color: current,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ListenableBuilder(
                      listenable: Listenable.merge([minutes, reminder]),
                      builder: (_, _) => Text(
                        'Team meeting · ${guests.toInt()} guests\nRepeat: ${repeat[cycle]} · ${reminder.value ? "${minutes.value.round()} min before" : "No reminder"}',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Center(
                child: NeoButtonSurface(
                  lightGlass: true,
                  child: NeoButton(label: 'Reset event', onPressed: reset),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
