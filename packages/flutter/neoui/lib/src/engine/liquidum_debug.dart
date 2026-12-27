// Part of NeoUI's glass engine, adapted from Liquidum 1.1.0
// (https://github.com/mohamedalsamrai/liquidum).
// Copyright (c) 2026 Mohammed AL-Samarraie. MIT License; see
// LICENSES/Liquidum-MIT.txt at the repository root.

/// Measurement and debugging hooks for Liquidum's comparison harness: the
/// tab bar's debug views and optical stages, its physics and its adaptive
/// appearance, with the hooks that log them.
///
/// This library is not covered by semantic versioning. Anything in it may
/// change or go away in any release. Internal to NeoUI.
library;

export 'tab_bar/appearance.dart' show GlassAppearance;
export 'tab_bar/debug.dart'
    show
        GlassTabBarDebug,
        GlassTabBarDebugOptions,
        GlassTabBarDebugView,
        GlassTabBarOptics;
export 'tab_bar/physics.dart' show GlassTabBarPhysics;
