import 'package:flutter/material.dart';
import 'package:flutter_core_ui/src/core_ui_theme.dart';

/// Rounded loading placeholder block adapted to Light/Dark themes (or [CoreUiTheme.skeletonColor]).
///
/// Pair with [AppShimmer] for an animated loading skeleton. When [child] is
/// provided, its laid-out size is preserved invisibly inside the skeleton box.
class Skeleton extends StatelessWidget {
  final double? height;
  final double? width;
  final BorderRadius? radius;
  final Color? color;
  final EdgeInsets? margin;
  final Widget? child;

  const Skeleton({
    super.key,
    this.height,
    this.width,
    this.radius = const BorderRadius.all(Radius.circular(8)),
    this.color,
    this.margin,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    final Color resolvedColor = color ?? CoreUiTheme.resolve(context).skeletonColor;
    return Container(
      height: height,
      width: width,
      margin: margin,
      decoration: BoxDecoration(
        color: resolvedColor,
        borderRadius: radius,
      ),
      child: child == null
          ? null
          : Visibility(
              visible: false,
              maintainSize: true,
              maintainAnimation: true,
              maintainState: true,
              child: child!,
            ),
    );
  }
}
