import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

/// Visual styling overrides for [AppSnackBarHost].
///
/// Any omitted field automatically adapts to the app's active Light/Dark
/// [ThemeData] and [ColorScheme].
///
/// Can be registered either:
/// 1. Inside `ThemeData.extensions` (recommended for apps using Material themes), or
/// 2. Passed directly to `AppSnackBarHost(lightTheme: ..., darkTheme: ...)`.
@immutable
class AppSnackBarTheme extends ThemeExtension<AppSnackBarTheme> {
  final Color? surfaceColor;
  final Color? textColor;
  final Color? successColor;
  final Color? errorColor;
  final Color? warningColor;
  final Color? infoColor;
  final Color? shadowColor;
  final double? borderRadius;
  final double? maxWidth;

  const AppSnackBarTheme({
    this.surfaceColor,
    this.textColor,
    this.successColor,
    this.errorColor,
    this.warningColor,
    this.infoColor,
    this.shadowColor,
    this.borderRadius,
    this.maxWidth,
  });

  /// Merges [other] on top of this theme, overriding only non-null fields.
  AppSnackBarTheme merge(AppSnackBarTheme? other) {
    if (other == null) return this;
    return copyWith(
      surfaceColor: other.surfaceColor,
      textColor: other.textColor,
      successColor: other.successColor,
      errorColor: other.errorColor,
      warningColor: other.warningColor,
      infoColor: other.infoColor,
      shadowColor: other.shadowColor,
      borderRadius: other.borderRadius,
      maxWidth: other.maxWidth,
    );
  }

  @override
  AppSnackBarTheme copyWith({
    Color? surfaceColor,
    Color? textColor,
    Color? successColor,
    Color? errorColor,
    Color? warningColor,
    Color? infoColor,
    Color? shadowColor,
    double? borderRadius,
    double? maxWidth,
  }) {
    return AppSnackBarTheme(
      surfaceColor: surfaceColor ?? this.surfaceColor,
      textColor: textColor ?? this.textColor,
      successColor: successColor ?? this.successColor,
      errorColor: errorColor ?? this.errorColor,
      warningColor: warningColor ?? this.warningColor,
      infoColor: infoColor ?? this.infoColor,
      shadowColor: shadowColor ?? this.shadowColor,
      borderRadius: borderRadius ?? this.borderRadius,
      maxWidth: maxWidth ?? this.maxWidth,
    );
  }

  @override
  AppSnackBarTheme lerp(covariant ThemeExtension<AppSnackBarTheme>? other, double t) {
    if (other is! AppSnackBarTheme) return this;
    return AppSnackBarTheme(
      surfaceColor: Color.lerp(surfaceColor, other.surfaceColor, t),
      textColor: Color.lerp(textColor, other.textColor, t),
      successColor: Color.lerp(successColor, other.successColor, t),
      errorColor: Color.lerp(errorColor, other.errorColor, t),
      warningColor: Color.lerp(warningColor, other.warningColor, t),
      infoColor: Color.lerp(infoColor, other.infoColor, t),
      shadowColor: Color.lerp(shadowColor, other.shadowColor, t),
      borderRadius: lerpDouble(borderRadius, other.borderRadius, t),
      maxWidth: lerpDouble(maxWidth, other.maxWidth, t),
    );
  }

  /// Resolves effective colors for the current [ThemeData] by combining:
  /// 1. Automatic Light/Dark defaults from [ThemeData.colorScheme],
  /// 2. Any [AppSnackBarTheme] registered in `ThemeData.extensions`,
  /// 3. Optional explicit [hostOverride] from [AppSnackBarHost].
  static ResolvedAppSnackBarTheme resolve(
    BuildContext context, {
    AppSnackBarTheme? hostOverride,
  }) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool isDark = theme.brightness == Brightness.dark;
    final AppSnackBarTheme? ext = theme.extension<AppSnackBarTheme>();
    final AppSnackBarTheme merged = (ext ?? const AppSnackBarTheme()).merge(hostOverride);

    return ResolvedAppSnackBarTheme(
      isDark: isDark,
      surfaceColor: merged.surfaceColor ?? scheme.surfaceContainerHigh,
      textColor: merged.textColor ?? scheme.onSurface,
      successColor: merged.successColor ?? (isDark ? const Color(0xFF34D399) : const Color(0xFF15803D)),
      errorColor: merged.errorColor ?? (isDark ? const Color(0xFFF87171) : const Color(0xFFDC2626)),
      warningColor: merged.warningColor ?? (isDark ? const Color(0xFFFBBF24) : const Color(0xFFD97706)),
      infoColor: merged.infoColor ?? scheme.primary,
      shadowColor: merged.shadowColor ?? Colors.black.withValues(alpha: isDark ? 0.45 : 0.14),
      borderRadius: merged.borderRadius ?? 14.0,
      maxWidth: merged.maxWidth ?? 480.0,
    );
  }
}

@immutable
class ResolvedAppSnackBarTheme {
  final bool isDark;
  final Color surfaceColor;
  final Color textColor;
  final Color successColor;
  final Color errorColor;
  final Color warningColor;
  final Color infoColor;
  final Color shadowColor;
  final double borderRadius;
  final double maxWidth;

  const ResolvedAppSnackBarTheme({
    required this.isDark,
    required this.surfaceColor,
    required this.textColor,
    required this.successColor,
    required this.errorColor,
    required this.warningColor,
    required this.infoColor,
    required this.shadowColor,
    required this.borderRadius,
    required this.maxWidth,
  });
}
