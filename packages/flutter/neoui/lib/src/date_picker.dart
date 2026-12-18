import 'package:liquidum/liquidum.dart' as liquid;
import 'package:material_ui/material_ui.dart';

import 'accessibility.dart' show neoFontScope;

/// What a [NeoDatePicker] shows and edits.
enum NeoDatePickerMode {
  /// The date: a tap opens the calendar.
  date,

  /// The time of day: a tap opens the time wheels.
  time,

  /// Both, side by side.
  dateAndTime,
}

/// NeoUI's date picker, built as Liquidum's (UIKit's compact `UIDatePicker`
/// on iOS 26): the date, the time or both on gray capsules. A tap opens the
/// calendar (or the time wheels) on a platter of glass grown out of the
/// label on UIKit's spring, and folded back into it when a tap lands
/// anywhere else. The calendar has the month with arrows (or a swipe),
/// today in the accent and the chosen day on a circle, and the month and
/// year on wheels from a tap on its title.
///
/// ```dart
/// NeoDatePicker(
///   value: date,
///   onChanged: (d) => setState(() => date = d),
/// )
/// ```
class NeoDatePicker extends StatelessWidget {
  const NeoDatePicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.mode = NeoDatePickerMode.date,
    this.firstDate,
    this.lastDate,
    this.semanticLabel,
  });

  /// The date and time shown.
  final DateTime value;

  /// Called with the new date and time; null disables the picker.
  final ValueChanged<DateTime>? onChanged;
  final NeoDatePickerMode mode;

  /// The earliest day that can be chosen (any, by default).
  final DateTime? firstDate;

  /// The latest day that can be chosen (any, by default).
  final DateTime? lastDate;

  /// What screen readers call the picker, read before its value.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    // Its label and wheels are drawn in the inherited family: the theme's.
    final Widget picker = neoFontScope(
      context,
      liquid.GlassDatePicker(
        value: value,
        onChanged: onChanged,
        mode: liquid.GlassDatePickerMode.values[mode.index],
        firstDate: firstDate,
        lastDate: lastDate,
      ),
    );
    return semanticLabel == null
        ? picker
        : Semantics(label: semanticLabel, container: true, child: picker);
  }
}
