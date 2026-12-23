import 'package:flutter/widgets.dart';
import 'package:flutter_core_ui/src/responsive/screen_breakpoints.dart';

/// Displays [label] when it fits cleanly at full font size inside the available width,
/// and automatically switches to [compactLabel] on small screens, large accessibility
/// font scales, or tight widget constraints — avoiding awkward per-button text shrinking.
class AdaptiveLabel extends StatelessWidget {
  const AdaptiveLabel({
    super.key,
    required this.label,
    this.compactLabel,
    this.style,
    this.textAlign,
    this.preferCompactOnSmallScreen = true,
  });

  final String label;
  final String? compactLabel;
  final TextStyle? style;
  final TextAlign? textAlign;

  /// When true, also switches to [compactLabel] whenever `context.isCompactScreen` is true
  /// (narrow phone `< 360dp` or system text scale `>= 1.15x`).
  final bool preferCompactOnSmallScreen;

  static bool _fitsOnSingleLine({
    required String text,
    required TextStyle style,
    required double maxWidth,
    required TextDirection textDirection,
    required TextScaler textScaler,
  }) {
    if (!maxWidth.isFinite || maxWidth <= 0) {
      return true;
    }
    final TextPainter painter = TextPainter(
      text: TextSpan(text: text, style: style),
      maxLines: 1,
      textDirection: textDirection,
      textScaler: textScaler,
    )..layout(maxWidth: maxWidth);
    return !painter.didExceedMaxLines;
  }

  @override
  Widget build(BuildContext context) {
    final TextStyle effectiveStyle = style ?? DefaultTextStyle.of(context).style;
    final String? shortText = compactLabel?.trim();
    if (shortText == null || shortText.isEmpty || shortText == label) {
      return Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: textAlign,
        style: effectiveStyle,
      );
    }

    if (preferCompactOnSmallScreen && context.isCompactScreen) {
      return Text(
        shortText,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: textAlign,
        style: effectiveStyle,
      );
    }

    final TextDirection direction = Directionality.of(context);
    final TextScaler scaler = MediaQuery.textScalerOf(context);

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool fullFits = _fitsOnSingleLine(
          text: label,
          style: effectiveStyle,
          maxWidth: constraints.maxWidth,
          textDirection: direction,
          textScaler: scaler,
        );
        return Text(
          fullFits ? label : shortText,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: textAlign,
          style: effectiveStyle,
        );
      },
    );
  }
}
