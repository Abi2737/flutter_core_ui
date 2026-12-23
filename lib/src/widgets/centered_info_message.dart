import 'package:flutter/material.dart';
import 'package:flutter_core_ui/src/core_ui_theme.dart';

/// Centered glass card for empty states, offline states, and error screens.
///
/// Displays a layered circular icon emblem, headline [message], optional
/// [subtitle], optional primary CTA button (with optional [buttonIcon]), and
/// an optional subtle secondary action link (e.g. "Report problem", "Learn more").
class CenteredInfoMessage extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;
  final String message;
  final String? subtitle;
  final String? buttonText;
  final IconData? buttonIcon;
  final VoidCallback? onButtonPressed;
  final String? secondaryButtonText;
  final IconData? secondaryButtonIcon;
  final VoidCallback? onSecondaryButtonPressed;
  final EdgeInsetsGeometry? padding;
  final double maxWidth;

  const CenteredInfoMessage({
    super.key,
    required this.icon,
    this.iconColor,
    required this.message,
    this.subtitle,
    this.buttonText,
    this.buttonIcon,
    this.onButtonPressed,
    this.secondaryButtonText,
    this.secondaryButtonIcon,
    this.onSecondaryButtonPressed,
    this.padding,
    this.maxWidth = 360,
  });

  @override
  Widget build(BuildContext context) {
    final ResolvedCoreUiTheme ui = CoreUiTheme.resolve(context);
    final Color accentColor = iconColor ?? ui.accentColor;

    final ButtonStyle primaryButtonStyle = ElevatedButton.styleFrom(
      backgroundColor: ui.accentColor,
      foregroundColor: Colors.white,
      elevation: 0,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );

    final TextStyle? buttonLabelStyle = Theme.of(context).textTheme.labelLarge?.copyWith(
      color: Colors.white,
      fontWeight: FontWeight.w700,
    );

    return Center(
      child: Padding(
        padding: padding ??
            EdgeInsets.symmetric(horizontal: ui.pageHorizontalPadding, vertical: 20),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 26),
            decoration: BoxDecoration(
              color: ui.cardSurfaceColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: ui.isDark
                    ? Colors.white.withValues(alpha: 0.12)
                    : Colors.white.withValues(alpha: 0.85),
                width: 1.2,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Layered circular icon emblem
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: accentColor.withValues(alpha: ui.isDark ? 0.14 : 0.10),
                  ),
                  child: Center(
                    child: Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: accentColor.withValues(alpha: ui.isDark ? 0.22 : 0.15),
                      ),
                      child: Icon(icon, size: 28, color: accentColor),
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                Text(
                  message,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    height: 1.35,
                  ),
                  textAlign: TextAlign.center,
                ),

                if (subtitle != null && subtitle!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    subtitle!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: ui.onSurfaceColor.withValues(alpha: 0.72),
                      height: 1.4,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],

                if (buttonText != null && onButtonPressed != null) ...[
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    child: buttonIcon != null
                        ? ElevatedButton.icon(
                            onPressed: onButtonPressed,
                            style: primaryButtonStyle,
                            icon: Icon(buttonIcon, size: 18, color: Colors.white),
                            label: Text(buttonText!, style: buttonLabelStyle),
                          )
                        : ElevatedButton(
                            onPressed: onButtonPressed,
                            style: primaryButtonStyle,
                            child: Text(buttonText!, style: buttonLabelStyle),
                          ),
                  ),
                ],

                if (secondaryButtonText != null && onSecondaryButtonPressed != null) ...[
                  const SizedBox(height: 8),
                  secondaryButtonIcon != null
                      ? TextButton.icon(
                          onPressed: onSecondaryButtonPressed,
                          style: TextButton.styleFrom(
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            foregroundColor: ui.onSurfaceColor.withValues(alpha: 0.65),
                          ),
                          icon: Icon(
                            secondaryButtonIcon,
                            size: 15,
                            color: ui.onSurfaceColor.withValues(alpha: 0.62),
                          ),
                          label: Text(
                            secondaryButtonText!,
                            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: ui.onSurfaceColor.withValues(alpha: 0.68),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        )
                      : TextButton(
                          onPressed: onSecondaryButtonPressed,
                          style: TextButton.styleFrom(
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            foregroundColor: ui.onSurfaceColor.withValues(alpha: 0.65),
                          ),
                          child: Text(
                            secondaryButtonText!,
                            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: ui.onSurfaceColor.withValues(alpha: 0.68),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
