import 'package:flutter/material.dart';
import 'package:flutter_core_ui/flutter_core_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget buildHost({
    ThemeMode themeMode = ThemeMode.dark,
    ThemeData? lightThemeData,
    ThemeData? darkThemeData,
    AppSnackBarTheme? hostLightTheme,
    AppSnackBarTheme? hostDarkTheme,
    Widget? bottomNavigationBar,
    AppSnackBar? controller,
  }) {
    return MaterialApp(
      theme: lightThemeData ?? ThemeData.light(useMaterial3: true),
      darkTheme: darkThemeData ?? ThemeData.dark(useMaterial3: true),
      themeMode: themeMode,
      builder: (context, child) => AppSnackBarHost(
        controller: controller,
        lightTheme: hostLightTheme,
        darkTheme: hostDarkTheme,
        child: child ?? const SizedBox.shrink(),
      ),
      home: Scaffold(
        body: const Center(child: Text('Host')),
        bottomNavigationBar: bottomNavigationBar,
      ),
    );
  }

  tearDown(() {
    AppSnackBar.instance.attachExtraBottomOffset(null);
    AppSnackBar.instance.updateBottomBarHeight(0.0);
    AppSnackBar.instance.clear();
  });

  testWidgets('rapid calls keep only the latest SnackBar with no queue backlog', (tester) async {
    await tester.pumpWidget(buildHost(themeMode: ThemeMode.dark));

    AppSnackBar.instance.showSuccess('First message');
    AppSnackBar.instance.showInfo('Second message');
    AppSnackBar.instance.showSuccess('Final message');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Final message'), findsOneWidget);
    expect(find.text('First message'), findsNothing);
    expect(find.text('Second message'), findsNothing);

    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Final message'), findsNothing);
  });

  testWidgets('renders action button, invokes callback, and dismisses', (tester) async {
    await tester.pumpWidget(buildHost(themeMode: ThemeMode.light));

    bool tapped = false;
    AppSnackBar.instance.showWarning(
      'Notifications are disabled.',
      actionLabel: 'Settings',
      onAction: () => tapped = true,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Notifications are disabled.'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(tapped, isTrue);
    expect(find.text('Notifications are disabled.'), findsNothing);
  });

  testWidgets('adapts to ThemeData ColorScheme and respects AppSnackBarTheme overrides', (tester) async {
    const Color extSurface = Color(0xFF192734);
    const Color hostInfo = Color(0xFFE91E63);

    await tester.pumpWidget(
      buildHost(
        themeMode: ThemeMode.dark,
        darkThemeData: ThemeData.dark(useMaterial3: true).copyWith(
          extensions: const [
            AppSnackBarTheme(surfaceColor: extSurface),
          ],
        ),
        hostDarkTheme: const AppSnackBarTheme(infoColor: hostInfo),
      ),
    );

    AppSnackBar.instance.showInfo('Themed info', duration: const Duration(seconds: 5));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    final Icon iconWidget = tester.widget<Icon>(find.byIcon(Icons.info_rounded));
    expect(iconWidget.color, hostInfo);

    final Iterable<Container> containers = tester.widgetList<Container>(find.byType(Container));
    expect(
      containers.any((c) => c.decoration is BoxDecoration && (c.decoration as BoxDecoration).color == extSurface),
      isTrue,
    );

    AppSnackBar.instance.clear();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  });

  testWidgets('floats above measured bottom bar and responds to attachExtraBottomOffset', (tester) async {
    final extraLift = ValueNotifier<double>(0.0);
    addTearDown(extraLift.dispose);
    AppSnackBar.instance.attachExtraBottomOffset(extraLift);

    await tester.pumpWidget(
      buildHost(
        themeMode: ThemeMode.light,
        bottomNavigationBar: const AppSnackBarBottomBarMeasurer(
          child: SizedBox(height: 60),
        ),
      ),
    );
    await tester.pump();

    AppSnackBar.instance.showInfo('Floating', duration: const Duration(seconds: 10));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(tester.widget<AnimatedPositioned>(find.byType(AnimatedPositioned)).bottom, closeTo(76.0, 0.5));

    extraLift.value = 64.0;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(tester.widget<AnimatedPositioned>(find.byType(AnimatedPositioned)).bottom, closeTo(140.0, 0.5));

    AppSnackBar.instance.clear();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  });
}
