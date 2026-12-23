import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

/// Optional [ThemeExtension] for customizing `flutter_core_ui` widgets across
/// Light and Dark themes.
///
/// Any omitted field automatically derives clean, high-contrast colors from
/// the active [ThemeData] and [ColorScheme].
@immutable
class CoreUiTheme extends ThemeExtension<CoreUiTheme> {
  final Color? accentColor;
  final Color? onSurfaceColor;
  final Color? cardSurfaceColor;
  final Color? cardBorderColor;
  final Color? dividerColor;
  final Color? iconContainerColor;
  final Color? skeletonColor;
  final double? pageHorizontalPadding;

  const CoreUiTheme({
    this.accentColor,
    this.onSurfaceColor,
    this.cardSurfaceColor,
    this.cardBorderColor,
    this.dividerColor,
    this.iconContainerColor,
    this.skeletonColor,
    this.pageHorizontalPadding,
  });

  @override
  CoreUiTheme copyWith({
    Color? accentColor,
    Color? onSurfaceColor,
    Color? cardSurfaceColor,
    Color? cardBorderColor,
    Color? dividerColor,
    Color? iconContainerColor,
    Color? skeletonColor,
    double? pageHorizontalPadding,
  }) {
    return CoreUiTheme(
      accentColor: accentColor ?? this.accentColor,
      onSurfaceColor: onSurfaceColor ?? this.onSurfaceColor,
      cardSurfaceColor: cardSurfaceColor ?? this.cardSurfaceColor,
      cardBorderColor: cardBorderColor ?? this.cardBorderColor,
      dividerColor: dividerColor ?? this.dividerColor,
      iconContainerColor: iconContainerColor ?? this.iconContainerColor,
      skeletonColor: skeletonColor ?? this.skeletonColor,
      pageHorizontalPadding: pageHorizontalPadding ?? this.pageHorizontalPadding,
    );
  }

  @override
  CoreUiTheme lerp(covariant ThemeExtension<CoreUiTheme>? other, double t) {
    if (other is! CoreUiTheme) return this;
    return CoreUiTheme(
      accentColor: Color.lerp(accentColor, other.accentColor, t),
      onSurfaceColor: Color.lerp(onSurfaceColor, other.onSurfaceColor, t),
      cardSurfaceColor: Color.lerp(cardSurfaceColor, other.cardSurfaceColor, t),
      cardBorderColor: Color.lerp(cardBorderColor, other.cardBorderColor, t),
      dividerColor: Color.lerp(dividerColor, other.dividerColor, t),
      iconContainerColor: Color.lerp(iconContainerColor, other.iconContainerColor, t),
      skeletonColor: Color.lerp(skeletonColor, other.skeletonColor, t),
      pageHorizontalPadding: lerpDouble(pageHorizontalPadding, other.pageHorizontalPadding, t),
    );
  }

  /// Resolves concrete Light/Dark colors by combining the active [ThemeData]
  /// with any registered [CoreUiTheme] extension.
  static ResolvedCoreUiTheme resolve(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool isDark = theme.brightness == Brightness.dark;
    final CoreUiTheme? ext = theme.extension<CoreUiTheme>();

    final Color onSurface = ext?.onSurfaceColor ?? scheme.onSurface;
    final Color accent = ext?.accentColor ?? scheme.primary;

    return ResolvedCoreUiTheme(
      isDark: isDark,
      accentColor: accent,
      onSurfaceColor: onSurface,
      cardSurfaceColor: ext?.cardSurfaceColor ??
          (isDark ? Colors.white.withValues(alpha: 0.06) : Colors.white.withValues(alpha: 0.80)),
      cardBorderColor: ext?.cardBorderColor ??
          onSurface.withValues(alpha: isDark ? 0.12 : 0.14),
      dividerColor: ext?.dividerColor ??
          onSurface.withValues(alpha: isDark ? 0.08 : 0.09),
      iconContainerColor: ext?.iconContainerColor ??
          (isDark ? Colors.white.withValues(alpha: 0.09) : Colors.black.withValues(alpha: 0.05)),
      skeletonColor: ext?.skeletonColor ??
          (isDark
              ? Colors.white.withValues(alpha: 0.12)
              : Colors.black.withValues(alpha: 0.09)),
      pageHorizontalPadding: ext?.pageHorizontalPadding ?? 16.0,
    );
  }
}

@immutable
class ResolvedCoreUiTheme {
  final bool isDark;
  final Color accentColor;
  final Color onSurfaceColor;
  final Color cardSurfaceColor;
  final Color cardBorderColor;
  final Color dividerColor;
  final Color iconContainerColor;
  final Color skeletonColor;
  final double pageHorizontalPadding;

  const ResolvedCoreUiTheme({
    required this.isDark,
    required this.accentColor,
    required this.onSurfaceColor,
    required this.cardSurfaceColor,
    required this.cardBorderColor,
    required this.dividerColor,
    required this.iconContainerColor,
    required this.skeletonColor,
    required this.pageHorizontalPadding,
  });
}
