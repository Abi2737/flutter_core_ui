import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_core_ui/src/snackbar/app_snackbar_theme.dart';

/// Semantic variants supported by [AppSnackBar].
enum AppSnackBarType {
  success,
  error,
  info,
  warning,
}

class _AppSnackBarEntry {
  final int id;
  final String message;
  final AppSnackBarType type;
  final IconData? icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _AppSnackBarEntry({
    required this.id,
    required this.message,
    required this.type,
    this.icon,
    this.actionLabel,
    this.onAction,
  });
}

/// Controller for showing floating, theme-matched SnackBars anywhere in a
/// Flutter app without requiring a [BuildContext].
///
/// Use [AppSnackBar.instance] for app-wide notifications, or construct a
/// dedicated [AppSnackBar] instance for isolated scopes/tests.
///
/// Rendered by [AppSnackBarHost] (typically attached in `MaterialApp.builder`):
/// - Only the latest SnackBar is ever active (rapid calls replace cleanly, no queue).
/// - Position animates smoothly above bottom chrome, keyboard, and optional
///   floating elements (e.g. miniplayers) while never blocking touches below.
/// - Works above pages, dialogs, and modal bottom sheets.
class AppSnackBar extends ChangeNotifier {
  /// Creates an isolated [AppSnackBar] controller (useful for tests or scoped hosts).
  AppSnackBar();

  /// Shared singleton instance used by default across the app.
  static final AppSnackBar instance = AppSnackBar();

  static const Duration defaultShortDuration = Duration(milliseconds: 2600);
  static const Duration defaultLongDuration = Duration(milliseconds: 3600);
  static const Duration defaultActionDuration = Duration(seconds: 5);
  static const Duration _exitAnimationDuration = Duration(milliseconds: 210);

  final ValueNotifier<double> _bottomBarHeightNotifier = ValueNotifier<double>(0.0);
  ValueListenable<double>? _extraBottomOffsetListenable;

  _AppSnackBarEntry? _currentEntry;
  bool _isVisible = false;
  int _nextId = 0;
  Timer? _dismissTimer;
  Timer? _removeTimer;

  ValueListenable<double> get bottomBarHeightListenable => _bottomBarHeightNotifier;
  ValueListenable<double>? get extraBottomOffsetListenable => _extraBottomOffsetListenable;

  /// Attaches an optional listenable reporting extra vertical lift in logical
  /// pixels (for example, a floating miniplayer or persistent status bar).
  void attachExtraBottomOffset(ValueListenable<double>? offsetListenable) {
    _extraBottomOffsetListenable = offsetListenable;
    notifyListeners();
  }

  /// Reports the laid-out height of the app's bottom navigation bar so
  /// SnackBars float cleanly above it.
  void updateBottomBarHeight(double height) {
    final double clamped = height < 0 ? 0.0 : height;
    if ((_bottomBarHeightNotifier.value - clamped).abs() >= 0.5) {
      _bottomBarHeightNotifier.value = clamped;
    }
  }

  void showSuccess(
    String message, {
    Duration? duration,
    String? actionLabel,
    VoidCallback? onAction,
    IconData? icon,
  }) {
    show(
      message: message,
      type: AppSnackBarType.success,
      duration: duration,
      actionLabel: actionLabel,
      onAction: onAction,
      icon: icon,
    );
  }

  void showError(
    String message, {
    Duration? duration,
    String? actionLabel,
    VoidCallback? onAction,
    IconData? icon,
  }) {
    show(
      message: message,
      type: AppSnackBarType.error,
      duration: duration,
      actionLabel: actionLabel,
      onAction: onAction,
      icon: icon,
    );
  }

  void showInfo(
    String message, {
    Duration? duration,
    String? actionLabel,
    VoidCallback? onAction,
    IconData? icon,
  }) {
    show(
      message: message,
      type: AppSnackBarType.info,
      duration: duration,
      actionLabel: actionLabel,
      onAction: onAction,
      icon: icon,
    );
  }

  void showWarning(
    String message, {
    Duration? duration,
    String? actionLabel,
    VoidCallback? onAction,
    IconData? icon,
  }) {
    show(
      message: message,
      type: AppSnackBarType.warning,
      duration: duration,
      actionLabel: actionLabel,
      onAction: onAction,
      icon: icon,
    );
  }

  void show({
    required String message,
    AppSnackBarType type = AppSnackBarType.info,
    Duration? duration,
    String? actionLabel,
    VoidCallback? onAction,
    IconData? icon,
  }) {
    final String trimmed = message.trim();
    if (trimmed.isEmpty) return;

    final bool hasAction =
        actionLabel != null && actionLabel.trim().isNotEmpty && onAction != null;
    final Duration resolvedDuration = duration ??
        (hasAction
            ? defaultActionDuration
            : (type == AppSnackBarType.error || type == AppSnackBarType.warning)
                ? defaultLongDuration
                : defaultShortDuration);

    _dismissTimer?.cancel();
    _removeTimer?.cancel();

    _currentEntry = _AppSnackBarEntry(
      id: ++_nextId,
      message: trimmed,
      type: type,
      icon: icon,
      actionLabel: hasAction ? actionLabel.trim() : null,
      onAction: hasAction
          ? () {
              clear();
              onAction();
            }
          : null,
    );
    _isVisible = true;
    notifyListeners();

    _dismissTimer = Timer(resolvedDuration, clear);
  }

  /// Smoothly animates out and clears the active SnackBar.
  void clear() {
    _dismissTimer?.cancel();
    _dismissTimer = null;
    if (_currentEntry == null && !_isVisible) return;

    _isVisible = false;
    notifyListeners();

    _removeTimer?.cancel();
    _removeTimer = Timer(_exitAnimationDuration, () {
      if (!_isVisible) {
        _currentEntry = null;
        notifyListeners();
      }
    });
  }

  /// Immediately removes the active SnackBar without waiting for exit fade
  /// (used after swipe-to-dismiss already moved it offscreen).
  void _clearImmediately() {
    _dismissTimer?.cancel();
    _dismissTimer = null;
    _removeTimer?.cancel();
    _removeTimer = null;
    _isVisible = false;
    _currentEntry = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _dismissTimer?.cancel();
    _removeTimer?.cancel();
    _bottomBarHeightNotifier.dispose();
    super.dispose();
  }
}

/// Root overlay host mounted in `MaterialApp.builder` that renders the active
/// [AppSnackBar] and smoothly animates its vertical position.
class AppSnackBarHost extends StatefulWidget {
  final Widget child;
  final AppSnackBar? controller;

  /// Optional theme overrides used when `Theme.of(context).brightness` is light.
  final AppSnackBarTheme? lightTheme;

  /// Optional theme overrides used when `Theme.of(context).brightness` is dark.
  final AppSnackBarTheme? darkTheme;

  /// Horizontal margin from screen edges (defaults to `16.0`).
  final double horizontalMargin;

  /// Vertical gap above the keyboard, bottom bar, or safe area (defaults to `16.0`).
  final double bottomGap;

  const AppSnackBarHost({
    super.key,
    required this.child,
    this.controller,
    this.lightTheme,
    this.darkTheme,
    this.horizontalMargin = 16.0,
    this.bottomGap = 16.0,
  });

  @override
  State<AppSnackBarHost> createState() => _AppSnackBarHostState();
}

class _AppSnackBarHostState extends State<AppSnackBarHost> {
  AppSnackBar get _controller => widget.controller ?? AppSnackBar.instance;

  bool _entered = false;
  int? _lastEntryId;

  double _computeBottomOffset(BuildContext context) {
    final double safeBottom = MediaQuery.paddingOf(context).bottom;
    final double keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
    final double bottomBarHeight = _controller.bottomBarHeightListenable.value;

    final double baseBottom = keyboardInset > 0
        ? keyboardInset
        : math.max(bottomBarHeight, safeBottom);

    final double extraLift = keyboardInset == 0
        ? (_controller.extraBottomOffsetListenable?.value ?? 0.0)
        : 0.0;

    return baseBottom + widget.bottomGap + math.max(0.0, extraLift);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final List<Listenable> positionListenables = <Listenable>[
          _controller.bottomBarHeightListenable,
          if (_controller.extraBottomOffsetListenable != null)
            _controller.extraBottomOffsetListenable!,
        ];

        final _AppSnackBarEntry? entry = _controller._currentEntry;
        final bool isVisible = _controller._isVisible && entry != null;

        if (entry == null) {
          _entered = false;
          _lastEntryId = null;
        } else if (_lastEntryId == null) {
          _lastEntryId = entry.id;
          _entered = false;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted &&
                _controller._currentEntry != null &&
                _controller._isVisible &&
                !_entered) {
              setState(() => _entered = true);
            }
          });
        } else {
          _lastEntryId = entry.id;
        }

        final bool showAnimatedIn = isVisible && _entered;
        final bool isDark = Theme.of(context).brightness == Brightness.dark;
        final AppSnackBarTheme? hostOverride = isDark ? widget.darkTheme : widget.lightTheme;

        return Stack(
          children: [
            widget.child,
            if (entry != null)
              ListenableBuilder(
                listenable: Listenable.merge(positionListenables),
                builder: (context, _) {
                  final double bottomOffset = _computeBottomOffset(context);
                  return AnimatedPositioned(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                    left: widget.horizontalMargin,
                    right: widget.horizontalMargin,
                    bottom: bottomOffset,
                    child: IgnorePointer(
                      ignoring: !isVisible,
                      child: AnimatedSlide(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutCubic,
                        offset: showAnimatedIn ? Offset.zero : const Offset(0, 0.35),
                        child: AnimatedOpacity(
                          duration: const Duration(milliseconds: 200),
                          opacity: showAnimatedIn ? 1.0 : 0.0,
                          child: Dismissible(
                            key: const ValueKey('app_snackbar_dismissible'),
                            direction: DismissDirection.down,
                            onDismissed: (_) => _controller._clearImmediately(),
                            child: Material(
                              color: Colors.transparent,
                              child: _AppSnackBarCard(
                                key: ValueKey<int>(entry.id),
                                message: entry.message,
                                type: entry.type,
                                icon: entry.icon,
                                actionLabel: entry.actionLabel,
                                onAction: entry.onAction,
                                hostThemeOverride: hostOverride,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
          ],
        );
      },
    );
  }
}

/// Wraps a `Scaffold.bottomNavigationBar` (or custom bottom bar) to report its
/// rendered height to [AppSnackBar] so floating SnackBars sit cleanly above it.
class AppSnackBarBottomBarMeasurer extends StatefulWidget {
  final Widget child;
  final AppSnackBar? controller;

  const AppSnackBarBottomBarMeasurer({
    super.key,
    required this.child,
    this.controller,
  });

  @override
  State<AppSnackBarBottomBarMeasurer> createState() => _AppSnackBarBottomBarMeasurerState();
}

class _AppSnackBarBottomBarMeasurerState extends State<AppSnackBarBottomBarMeasurer> {
  final GlobalKey _measureKey = GlobalKey();

  AppSnackBar get _controller => widget.controller ?? AppSnackBar.instance;

  void _reportHeight() {
    if (!mounted) return;
    final RenderObject? renderObject = _measureKey.currentContext?.findRenderObject();
    if (renderObject is RenderBox && renderObject.hasSize) {
      _controller.updateBottomBarHeight(renderObject.size.height);
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _reportHeight());
  }

  @override
  void didUpdateWidget(covariant AppSnackBarBottomBarMeasurer oldWidget) {
    super.didUpdateWidget(oldWidget);
    WidgetsBinding.instance.addPostFrameCallback((_) => _reportHeight());
  }

  @override
  void dispose() {
    _controller.updateBottomBarHeight(0.0);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) => _reportHeight());
    return KeyedSubtree(
      key: _measureKey,
      child: widget.child,
    );
  }
}

class _AppSnackBarCard extends StatelessWidget {
  final String message;
  final AppSnackBarType type;
  final IconData? icon;
  final String? actionLabel;
  final VoidCallback? onAction;
  final AppSnackBarTheme? hostThemeOverride;

  const _AppSnackBarCard({
    super.key,
    required this.message,
    required this.type,
    this.icon,
    this.actionLabel,
    this.onAction,
    this.hostThemeOverride,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ResolvedAppSnackBarTheme resolved = AppSnackBarTheme.resolve(
      context,
      hostOverride: hostThemeOverride,
    );
    final _SnackBarVisualStyle style = _styleFor(type, resolved);

    return Align(
      alignment: Alignment.bottomCenter,
      heightFactor: 1.0,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: resolved.maxWidth),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: resolved.surfaceColor,
            borderRadius: BorderRadius.circular(resolved.borderRadius),
            border: Border.all(
              color: style.accent.withValues(alpha: resolved.isDark ? 0.42 : 0.32),
              width: 1.1,
            ),
            boxShadow: [
              BoxShadow(
                color: resolved.shadowColor,
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: style.accent.withValues(alpha: resolved.isDark ? 0.18 : 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon ?? style.defaultIcon,
                  color: style.accent,
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  message,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: resolved.textColor,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                    height: 1.32,
                  ),
                ),
              ),
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(width: 10),
                Material(
                  color: style.accent.withValues(alpha: resolved.isDark ? 0.18 : 0.11),
                  borderRadius: BorderRadius.circular(9),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(9),
                    onTap: onAction,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                      child: Text(
                        actionLabel!,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: style.accent,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  _SnackBarVisualStyle _styleFor(
    AppSnackBarType type,
    ResolvedAppSnackBarTheme theme,
  ) {
    switch (type) {
      case AppSnackBarType.success:
        return _SnackBarVisualStyle(
          accent: theme.successColor,
          defaultIcon: Icons.check_circle_rounded,
        );
      case AppSnackBarType.error:
        return _SnackBarVisualStyle(
          accent: theme.errorColor,
          defaultIcon: Icons.error_rounded,
        );
      case AppSnackBarType.warning:
        return _SnackBarVisualStyle(
          accent: theme.warningColor,
          defaultIcon: Icons.warning_amber_rounded,
        );
      case AppSnackBarType.info:
        return _SnackBarVisualStyle(
          accent: theme.infoColor,
          defaultIcon: Icons.info_rounded,
        );
    }
  }
}

class _SnackBarVisualStyle {
  final Color accent;
  final IconData defaultIcon;

  const _SnackBarVisualStyle({
    required this.accent,
    required this.defaultIcon,
  });
}
