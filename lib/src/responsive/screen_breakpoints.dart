import 'dart:math' as math;
import 'dart:ui' show FlutterView, PlatformDispatcher;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Centralized responsive breakpoints, layout bounds, and tablet scaling helpers
/// across compact phones, standard phones, tablets, and desktop/wide panes.
abstract final class ScreenBreakpoints {
  /// Screens narrower than this logical width prefer concise labels and tighter spacing.
  static const double compactPhoneMaxWidth = 360.0;

  /// Tablet / foldable breakpoint (Material 3 medium window class).
  static const double tabletMinWidth = 600.0;

  /// Wide landscape tablet / expanded breakpoint (e.g. iPad Landscape >= 1000dp).
  static const double expandedMinWidth = 1000.0;

  /// Alias preserved for apps checking expanded/desktop drawer breakpoints.
  static const double desktopDrawerMinWidth = expandedMinWidth;

  /// System text scale factor above which long button labels benefit from compact variants.
  static const double largeTextScaleThreshold = 1.15;

  static const double drawerWidth = 304.0;

  /// Max widths for centered tablet surfaces so cards, forms, and reading lines stay comfortable.
  static const double miniplayerMaxWidth = 600.0;
  static const double bottomNavMaxWidth = 600.0;
  static const double dialogMaxWidth = 460.0;
  static const double sheetMaxWidth = 560.0;
  static const double authFormMaxWidth = 480.0;
  static const double formMaxWidth = 640.0;
  static const double readingMaxWidth = 740.0;
  static const double feedMaxWidth = 1040.0;

  static const Size phoneDesignSize = Size(375.0, 812.0);

  /// Computes a `ScreenUtil`-compatible designSize that preserves exact `375x812`
  /// scaling on phones (`width < 600dp`) while capping uniform scaling on tablets
  /// (`<= 1.12x` in portrait, `~1.0x` in landscape) so UI never inflates or distorts.
  static Size computeScreenUtilDesignSize(Size viewportSize) {
    if (viewportSize.width <= 0 || viewportSize.height <= 0) {
      return phoneDesignSize;
    }
    if (viewportSize.width < tabletMinWidth) {
      return phoneDesignSize;
    }

    const double maxTabletScale = 1.12;
    final double effectiveH = math.max(viewportSize.height, 700.0);
    final double rawHeightScale = effectiveH / phoneDesignSize.height;
    final double targetScale = rawHeightScale.clamp(0.95, maxTabletScale);

    return Size(
      viewportSize.width / targetScale,
      effectiveH / targetScale,
    );
  }

  /// Applies portrait-only lock on phones (`shortestSide < 600dp`) and unlocks
  /// Portrait + Landscape on tablets (`shortestSide >= 600dp`).
  static Future<void> applyPreferredOrientationsForShortestSide(double shortestSide) {
    if (shortestSide >= tabletMinWidth) {
      return SystemChrome.setPreferredOrientations(const <DeviceOrientation>[
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
    }
    return SystemChrome.setPreferredOrientations(const <DeviceOrientation>[
      DeviceOrientation.portraitUp,
    ]);
  }

  /// Detects device shortestSide from the current [FlutterView] at app startup
  /// (before a [BuildContext] exists) and sets the matching preferred orientations.
  static Future<void> applyPreferredOrientationsForCurrentView() {
    final FlutterView? view = PlatformDispatcher.instance.views.isNotEmpty
        ? PlatformDispatcher.instance.views.first
        : null;
    if (view == null || view.devicePixelRatio <= 0) {
      return applyPreferredOrientationsForShortestSide(0);
    }
    final Size logicalSize = view.physicalSize / view.devicePixelRatio;
    return applyPreferredOrientationsForShortestSide(logicalSize.shortestSide);
  }
}

enum ScreenSizeClass {
  /// Small phones (`width < 360`).
  compactPhone,

  /// Standard phones (`360 <= width < 600`).
  phone,

  /// Tablets / foldables (`600 <= width < 1000`).
  tablet,

  /// Wide tablets / desktop (`width >= 1000`).
  expanded,
}

extension ResponsiveContext on BuildContext {
  Size get screenSize => MediaQuery.sizeOf(this);

  double get screenWidth => screenSize.width;

  double get screenHeight => screenSize.height;

  /// Effective text scale factor relative to a baseline 14sp body size.
  double get effectiveTextScale => MediaQuery.textScalerOf(this).scale(14.0) / 14.0;

  bool get isCompactWidth => screenWidth < ScreenBreakpoints.compactPhoneMaxWidth;

  bool get hasLargeTextScale => effectiveTextScale >= ScreenBreakpoints.largeTextScaleThreshold;

  /// True on small phones OR when the user increased system font size enough that
  /// compact labels read cleaner than shrunk long labels.
  bool get isCompactScreen => isCompactWidth || hasLargeTextScale;

  /// True when the viewport width is at least tablet size (`>= 600dp`).
  bool get isTablet => screenWidth >= ScreenBreakpoints.tabletMinWidth;

  /// True when the physical device is a tablet (`shortestSide >= 600dp`), regardless of orientation.
  bool get isTabletDevice => screenSize.shortestSide >= ScreenBreakpoints.tabletMinWidth;

  /// True on wide landscape tablets / expanded viewports (`>= 1000dp`).
  bool get isWideTablet => screenWidth >= ScreenBreakpoints.expandedMinWidth;

  /// Adaptive outer horizontal padding: more generous breathing room on tablets/foldables.
  double get adaptiveHorizontalPadding => isTablet ? 24.0 : 16.0;

  /// Legacy compatibility helper (returns `false` for mobile-first centered bottom nav layouts).
  bool get isDesktopLayout => false;

  /// Logical width available to the main content pane.
  double get contentPaneWidth => screenWidth;

  ScreenSizeClass get screenSizeClass {
    final double width = screenWidth;
    if (width < ScreenBreakpoints.compactPhoneMaxWidth) {
      return ScreenSizeClass.compactPhone;
    }
    if (width < ScreenBreakpoints.tabletMinWidth) {
      return ScreenSizeClass.phone;
    }
    if (width < ScreenBreakpoints.expandedMinWidth) {
      return ScreenSizeClass.tablet;
    }
    return ScreenSizeClass.expanded;
  }

  /// Computes a responsive grid column count for catalog screens.
  int gridColumnCount({double minItemWidth = 310.0, int maxColumns = 2}) {
    if (!isTablet) return 1;
    final int computed = (contentPaneWidth / minItemWidth).floor();
    return computed.clamp(2, maxColumns);
  }

  /// Picks a responsive value based on the current screen width/scale class.
  T responsiveValue<T>({
    required T regular,
    T? compact,
    T? tablet,
    T? expanded,
  }) {
    if (isWideTablet && expanded != null) return expanded;
    if (isTablet && tablet != null) return tablet;
    if (isCompactScreen && compact != null) return compact;
    return regular;
  }

  /// Restores the default device orientations (portrait-only on phone, all orientations on tablet).
  Future<void> restoreDefaultOrientations() {
    return ScreenBreakpoints.applyPreferredOrientationsForShortestSide(screenSize.shortestSide);
  }
}
