Liquidum 1.1.0 (MIT) from https://pub.dev/packages/liquidum/versions/1.1.0.
NeoUI uses the upstream Dart runtime and shaders. Local changes in glass_menu.dart
connect the pull-down anchor to route history, semantics and app brightness.
The dependency stays local because the upstream menu controller is private.

NeoUI also enables sliding selection for text anchors, supplies custom
button content with host-managed input, propagates sheet brightness, and
preserves tinted glass in the blur fallback. Other menus use stock motion.
