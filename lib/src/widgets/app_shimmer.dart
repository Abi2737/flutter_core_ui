import 'package:flutter/material.dart';

/// Modern diagonal glass-sheen shimmer adapted to the active Light/Dark theme.
///
/// Uses `BlendMode.srcATop` so skeleton shapes preserve their base color while
/// a soft diagonal specular highlight sweeps smoothly across them. Automatically
/// respects system reduced-motion (`MediaQuery.maybeDisableAnimationsOf`).
class AppShimmer extends StatefulWidget {
  final Widget child;
  final bool enabled;
  final Duration period;

  const AppShimmer({
    super.key,
    required this.child,
    this.enabled = true,
    this.period = const Duration(milliseconds: 1350),
  });

  @override
  State<AppShimmer> createState() => _AppShimmerState();
}

class _AppShimmerState extends State<AppShimmer> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.period);
    if (widget.enabled) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant AppShimmer oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.period != widget.period) {
      _controller.duration = widget.period;
    }

    if (widget.enabled && !oldWidget.enabled) {
      _controller.repeat();
    } else if (!widget.enabled && oldWidget.enabled) {
      _controller.stop();
      _controller.reset();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool disableAnimations = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (!widget.enabled || disableAnimations) {
      return widget.child;
    }

    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final List<Color> sheenColors = isDark
        ? [
            Colors.transparent,
            Colors.white.withValues(alpha: 0.08),
            Colors.white.withValues(alpha: 0.24),
            Colors.white.withValues(alpha: 0.08),
            Colors.transparent,
          ]
        : [
            Colors.transparent,
            Colors.white.withValues(alpha: 0.35),
            Colors.white.withValues(alpha: 0.80),
            Colors.white.withValues(alpha: 0.35),
            Colors.transparent,
          ];

    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (BuildContext context, Widget? child) {
        final double slide = -1.0 + (3.0 * _controller.value);
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (Rect bounds) {
            return LinearGradient(
              begin: const Alignment(-1.0, -0.35),
              end: const Alignment(1.0, 0.35),
              colors: sheenColors,
              stops: const [0.0, 0.30, 0.50, 0.70, 1.0],
              transform: _SlidingGradientTransform(slidePercent: slide),
            ).createShader(bounds);
          },
          child: child,
        );
      },
    );
  }
}

class _SlidingGradientTransform extends GradientTransform {
  final double slidePercent;

  const _SlidingGradientTransform({required this.slidePercent});

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) {
    return Matrix4.translationValues(bounds.width * slidePercent, 0.0, 0.0);
  }
}
