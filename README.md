# flutter_core_ui

Reusable Flutter UI essentials with zero external dependencies and automatic Light/Dark `ThemeData` support.

## Included Components

- **Floating SnackBar Overlay:** `AppSnackBar`, `AppSnackBarHost`, `AppSnackBarBottomBarMeasurer`, `AppSnackBarTheme`, `AppSnackBarType` (no `BuildContext` required, no queue backlog, swipe-down to dismiss, keyboard & bottom bar aware)
- **Grouped Settings (iOS/modern style):** `SettingsSectionHeader`, `SettingsSectionGroup`, `SettingsRowIcon`, `SettingsNavigationRow`, `SettingsToggleRow`
- **Empty / Offline / Error States:** `CenteredInfoMessage` (layered icon emblem, title, subtitle, primary CTA button with optional icon, subtle secondary action link)
- **Adaptive Text:** `AdaptiveLabel` (automatically switches from `label` to `compactLabel` on narrow screens, tight constraints, or large accessibility text scales)
- **Responsive Layout:** `ScreenBreakpoints`, `ScreenSizeClass`, `ResponsiveContext`, `ResponsiveContentContainer`
- **Loading Placeholders:** `AppShimmer` (diagonal glass-sheen `ShaderMask` respecting reduced motion) & `Skeleton`
- **Theming:** `CoreUiTheme` (`ThemeExtension`) — automatic `ColorScheme` defaults with optional Light/Dark overrides

## Installation

Add to your `pubspec.yaml`:

```yaml
dependencies:
  flutter_core_ui:
    git:
      url: https://github.com/Abi2737/flutter_core_ui.git
      ref: v0.2.0
```

## Quick Examples

### Floating SnackBar

```dart
MaterialApp(
  builder: (context, child) => AppSnackBarHost(
    child: child ?? const SizedBox.shrink(),
  ),
  home: Scaffold(
    body: ...,
    bottomNavigationBar: AppSnackBarBottomBarMeasurer(
      child: NavigationBar(...),
    ),
  ),
);

// Call from anywhere without BuildContext:
AppSnackBar.instance.showSuccess('Saved!');
AppSnackBar.instance.showError('Connection failed.');
AppSnackBar.instance.showInfo('Item added', actionLabel: 'View', onAction: () {});
```

### Grouped Settings

```dart
SettingsSectionHeader(title: 'APPEARANCE'),
SettingsSectionGroup(
  items: [
    SettingsNavigationRow(
      title: 'Theme',
      icon: Icons.palette_outlined,
      trailingValue: 'Dark',
      onTap: () {},
    ),
    SettingsToggleRow(
      title: 'Notifications',
      icon: Icons.notifications_outlined,
      value: true,
      onChanged: (v) {},
    ),
  ],
)
```

### Empty / Error State

```dart
CenteredInfoMessage(
  icon: Icons.wifi_off_rounded,
  message: 'No internet connection',
  subtitle: 'Check your Wi-Fi or mobile data and try again.',
  buttonText: 'Retry',
  buttonIcon: Icons.refresh_rounded,
  onButtonPressed: () {},
  secondaryButtonText: 'Report problem',
  secondaryButtonIcon: Icons.bug_report_outlined,
  onSecondaryButtonPressed: () {},
)
```

### Adaptive Label & Responsive Container

```dart
ResponsiveContentContainer(
  maxWidth: ScreenBreakpoints.readingMaxWidth,
  child: AdaptiveLabel(
    label: 'Recommended Episodes',
    compactLabel: 'Recommended',
  ),
)
```

### Glass-Sheen Shimmer & Skeleton

```dart
AppShimmer(
  child: Column(
    children: const [
      Skeleton(height: 160, width: double.infinity),
      SizedBox(height: 12),
      Skeleton(height: 16, width: 200),
    ],
  ),
)
```

### Optional Custom Theme (`CoreUiTheme`)

All widgets automatically follow `ThemeData.colorScheme` (Light & Dark). To customize colors per theme, register `CoreUiTheme` in `ThemeData.extensions`:

```dart
ThemeData.dark(useMaterial3: true).copyWith(
  extensions: const [
    CoreUiTheme(
      accentColor: Color(0xFFE91E63),
      skeletonColor: Color(0xFF283746),
    ),
  ],
)
```
