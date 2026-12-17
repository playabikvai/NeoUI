import 'package:liquidum/liquidum.dart' as liquid;
import 'package:material_ui/material_ui.dart';

import 'style.dart';

/// A button of a [showNeoAlert] or [showNeoActionSheet]: plain values, so
/// the same description carries over to any platform.
@immutable
class NeoAlertAction {
  const NeoAlertAction({
    required this.label,
    this.onPressed,
    this.destructive = false,
    this.cancel = false,
  });

  /// The button's text.
  final String label;

  /// Called when this button is chosen, as the alert goes away.
  final VoidCallback? onPressed;

  /// Drawn in red: something that deletes or can't be undone.
  final bool destructive;

  /// Dismisses without doing anything. It goes last (an action sheet's
  /// stands apart below the others), and a tap outside an action sheet
  /// chooses it.
  final bool cancel;

  /// The single OK button an alert has when none is given.
  static const NeoAlertAction ok = NeoAlertAction(label: 'OK');
}

/// A text field of a [showNeoAlert], between its text and its buttons.
@immutable
class NeoAlertField {
  const NeoAlertField({
    this.controller,
    this.placeholder,
    this.obscureText = false,
    this.keyboardType,
    this.autofocus = false,
  });

  final TextEditingController? controller;

  /// Whether the keyboard comes up as the alert opens. Off by default: it
  /// comes up once the field is tapped.
  final bool autofocus;
  final String? placeholder;
  final bool obscureText;
  final TextInputType? keyboardType;
}

liquid.GlassAlertAction _glass(NeoAlertAction a) => liquid.GlassAlertAction(
  label: a.label,
  onPressed: a.onPressed,
  destructive: a.destructive,
  cancel: a.cancel,
);

NeoAlertAction? _back(
  liquid.GlassAlertAction? chosen,
  List<liquid.GlassAlertAction> shown,
  List<NeoAlertAction> actions,
) {
  if (chosen == null) return null;
  final int i = shown.indexOf(chosen);
  return i < 0 ? null : actions[i];
}

/// NeoUI's alert: a panel of Liquid Glass in the middle of a dimmed screen
/// with a [title], a [message] and its [actions], growing in from a little
/// larger as it fades in and fading out once a button is chosen. Two
/// buttons sit side by side; one, or more than two, stack. A finger can
/// slide between buttons before letting go.
///
/// Completes with the button chosen. With [fields], the keyboard comes up
/// when a field is tapped and the alert keeps to the space it leaves.
/// Its text is in [NeoTheme]'s fonts.
///
/// ```dart
/// final choice = await showNeoAlert(
///   context: context,
///   title: 'Delete photo?',
///   message: 'This can't be undone.',
///   actions: const [
///     NeoAlertAction(label: 'Cancel', cancel: true),
///     NeoAlertAction(label: 'Delete', destructive: true),
///   ],
/// );
/// ```
Future<NeoAlertAction?> showNeoAlert({
  required BuildContext context,
  String? title,
  String? message,
  List<NeoAlertAction> actions = const <NeoAlertAction>[NeoAlertAction.ok],
  List<NeoAlertField> fields = const <NeoAlertField>[],
}) async {
  final List<NeoAlertAction> given = actions.isEmpty
      ? const <NeoAlertAction>[NeoAlertAction.ok]
      : actions;
  final shown = <liquid.GlassAlertAction>[for (final a in given) _glass(a)];
  final NeoFonts fonts = NeoTheme.of(context).fonts;
  final chosen = await liquid.showGlassAlert(
    context: context,
    title: title,
    message: message,
    actions: shown,
    textFields: <liquid.GlassAlertTextField>[
      for (final f in fields)
        liquid.GlassAlertTextField(
          controller: f.controller,
          placeholder: f.placeholder,
          obscureText: f.obscureText,
          keyboardType: f.keyboardType,
          autofocus: f.autofocus,
        ),
    ],
    fontFamily: fonts.family,
    fontFamilyFallback: fonts.fallback,
  );
  return _back(chosen, shown, given);
}

/// NeoUI's action sheet: a choice of [actions] on Liquid Glass, with the
/// alert's motion. A tap outside dismisses it, choosing its cancel button
/// (or nothing, without one).
///
/// Given [source] (the context of the button it comes from), it opens as a
/// popover by that button instead, without its cancel button.
Future<NeoAlertAction?> showNeoActionSheet({
  required BuildContext context,
  required List<NeoAlertAction> actions,
  String? title,
  String? message,
  BuildContext? source,
}) async {
  assert(actions.isNotEmpty, 'An action sheet needs an action.');
  final shown = <liquid.GlassAlertAction>[for (final a in actions) _glass(a)];
  final NeoFonts fonts = NeoTheme.of(context).fonts;
  final chosen = await liquid.showGlassActionSheet(
    context: context,
    title: title,
    message: message,
    actions: shown,
    source: source,
    fontFamily: fonts.family,
    fontFamilyFallback: fonts.fallback,
  );
  return _back(chosen, shown, actions);
}

/// [showNeoAlert] by its component name: `NeoAlert.show(...)`.
abstract final class NeoAlert {
  static Future<NeoAlertAction?> show({
    required BuildContext context,
    String? title,
    String? message,
    List<NeoAlertAction> actions = const <NeoAlertAction>[NeoAlertAction.ok],
    List<NeoAlertField> fields = const <NeoAlertField>[],
  }) => showNeoAlert(
    context: context,
    title: title,
    message: message,
    actions: actions,
    fields: fields,
  );
}

/// [showNeoActionSheet] by its component name: `NeoActionSheet.show(...)`.
abstract final class NeoActionSheet {
  static Future<NeoAlertAction?> show({
    required BuildContext context,
    required List<NeoAlertAction> actions,
    String? title,
    String? message,
    BuildContext? source,
  }) => showNeoActionSheet(
    context: context,
    actions: actions,
    title: title,
    message: message,
    source: source,
  );
}
