import 'package:flutter/widgets.dart';
import 'package:flutter_core_ui/src/responsive/screen_breakpoints.dart';

/// Centers [child] inside a bounded [maxWidth] on tablets and wide viewports,
/// while letting it span full width transparently on phones.
class ResponsiveContentContainer extends StatelessWidget {
  const ResponsiveContentContainer({
    super.key,
    required this.child,
    this.maxWidth = ScreenBreakpoints.readingMaxWidth,
    this.padding,
    this.alignment = Alignment.topCenter,
  });

  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry? padding;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    Widget content = child;
    if (padding != null) {
      content = Padding(padding: padding!, child: content);
    }
    return Align(
      alignment: alignment,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: SizedBox(width: double.infinity, child: content),
      ),
    );
  }
}
