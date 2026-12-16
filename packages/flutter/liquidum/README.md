Liquidum 1.1.0 (MIT) from https://pub.dev/packages/liquidum/versions/1.1.0.
NeoUI uses the upstream Dart runtime and shaders. Local changes in glass_menu.dart
connect the pull-down anchor to route history, semantics and app brightness.
The dependency stays local because the upstream menu controller is private.

NeoUI also enables sliding selection for text anchors, supplies custom
button content with host-managed input, propagates sheet brightness, and
preserves tinted glass in the blur fallback. Other menus use stock motion.

Small Android groups use isolated Liquidum shader passes, refresh during scrolling and fall back to local frost during opacity transitions. Floating sheets can supply their own surface. Text anchors fade back after dismissal.

The tab bar lays out again when its text direction changes (upstream only
repainted), so the platter and the search circle swap ends when an app flips
between left-to-right and right-to-left without rebuilding the bar.
