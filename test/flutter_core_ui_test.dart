import 'package:flutter/material.dart';
import 'package:flutter_core_ui/flutter_core_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget wrapApp(
    Widget child, {
    ThemeMode themeMode = ThemeMode.light,
    CoreUiTheme? coreUiTheme,
    double? textScale,
    Size? surfaceSize,
  }) {
    final ThemeData light = ThemeData.light(useMaterial3: true).copyWith(
      extensions: coreUiTheme != null ? [coreUiTheme] : const [],
    );
    final ThemeData dark = ThemeData.dark(useMaterial3: true).copyWith(
      extensions: coreUiTheme != null ? [coreUiTheme] : const [],
    );
    return MaterialApp(
      theme: light,
      darkTheme: dark,
      themeMode: themeMode,
      home: Builder(
        builder: (context) {
          Widget body = Scaffold(body: child);
          if (textScale != null || surfaceSize != null) {
            final mq = MediaQuery.of(context);
            body = MediaQuery(
              data: mq.copyWith(
                size: surfaceSize ?? mq.size,
                textScaler: textScale != null ? TextScaler.linear(textScale) : mq.textScaler,
              ),
              child: body,
            );
          }
          return body;
        },
      ),
    );
  }

  group('Settings group widgets', () {
    testWidgets('renders section header, navigation row, toggle row, and invokes callbacks', (tester) async {
      bool navTapped = false;
      bool toggledTo = false;

      await tester.pumpWidget(
        wrapApp(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SettingsSectionHeader(title: 'GENERAL'),
              SettingsSectionGroup(
                items: [
                  SettingsNavigationRow(
                    title: 'Language',
                    icon: Icons.language,
                    trailingValue: 'English',
                    onTap: () => navTapped = true,
                  ),
                  SettingsToggleRow(
                    title: 'Notifications',
                    icon: Icons.notifications_outlined,
                    value: false,
                    onChanged: (v) => toggledTo = v,
                  ),
                ],
              ),
            ],
          ),
        ),
      );

      expect(find.text('GENERAL'), findsOneWidget);
      expect(find.text('Language'), findsOneWidget);
      expect(find.text('English'), findsOneWidget);
      expect(find.byType(Divider), findsOneWidget);

      await tester.tap(find.text('Language'));
      expect(navTapped, isTrue);

      await tester.tap(find.text('Notifications'));
      expect(toggledTo, isTrue);
    });
  });

  group('CenteredInfoMessage', () {
    testWidgets('renders title, subtitle, primary CTA, and secondary action link', (tester) async {
      bool primaryTapped = false;
      bool secondaryTapped = false;

      await tester.pumpWidget(
        wrapApp(
          CenteredInfoMessage(
            icon: Icons.error_outline,
            message: 'Something went wrong',
            subtitle: 'Please try again later.',
            buttonText: 'Retry',
            buttonIcon: Icons.refresh_rounded,
            onButtonPressed: () => primaryTapped = true,
            secondaryButtonText: 'Report issue',
            secondaryButtonIcon: Icons.bug_report_outlined,
            onSecondaryButtonPressed: () => secondaryTapped = true,
          ),
          themeMode: ThemeMode.dark,
        ),
      );

      expect(find.text('Something went wrong'), findsOneWidget);
      expect(find.text('Please try again later.'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Report issue'), findsOneWidget);

      await tester.tap(find.text('Retry'));
      expect(primaryTapped, isTrue);

      await tester.tap(find.text('Report issue'));
      expect(secondaryTapped, isTrue);
    });
  });

  group('AdaptiveLabel', () {
    testWidgets('uses full label on wide container and compactLabel on narrow container', (tester) async {
      await tester.pumpWidget(
        wrapApp(
          const Column(
            children: [
              SizedBox(
                width: 300,
                child: AdaptiveLabel(
                  label: 'Recommended Episodes',
                  compactLabel: 'Recommended',
                ),
              ),
              SizedBox(
                width: 70,
                child: AdaptiveLabel(
                  label: 'Recommended Episodes',
                  compactLabel: 'Recommended',
                ),
              ),
            ],
          ),
          surfaceSize: const Size(420, 800),
        ),
      );

      expect(find.text('Recommended Episodes'), findsOneWidget);
      expect(find.text('Recommended'), findsOneWidget);
    });

    testWidgets('switches to compactLabel when screen is compact', (tester) async {
      await tester.pumpWidget(
        wrapApp(
          const SizedBox(
            width: 300,
            child: AdaptiveLabel(
              label: 'Recommended Episodes',
              compactLabel: 'Recommended',
            ),
          ),
          surfaceSize: const Size(320, 640),
        ),
      );

      expect(find.text('Recommended'), findsOneWidget);
      expect(find.text('Recommended Episodes'), findsNothing);
    });
  });

  group('ResponsiveContentContainer & ScreenBreakpoints', () {
    testWidgets('caps child width at maxWidth on wide viewports', (tester) async {
      await tester.pumpWidget(
        wrapApp(
          const ResponsiveContentContainer(
            maxWidth: 500,
            child: SizedBox(key: Key('inner'), height: 40),
          ),
          surfaceSize: const Size(900, 800),
        ),
      );

      final size = tester.getSize(find.byKey(const Key('inner')));
      expect(size.width, lessThanOrEqualTo(500));
    });

    test('computeScreenUtilDesignSize keeps phone size below tablet breakpoint and caps tablet scale', () {
      expect(
        ScreenBreakpoints.computeScreenUtilDesignSize(const Size(390, 844)),
        ScreenBreakpoints.phoneDesignSize,
      );
      final tabletDesign = ScreenBreakpoints.computeScreenUtilDesignSize(const Size(1024, 1366));
      expect(tabletDesign.width, greaterThan(ScreenBreakpoints.phoneDesignSize.width));
    });
  });

  group('AppShimmer, Skeleton & CoreUiTheme', () {
    testWidgets('Skeleton uses CoreUiTheme.skeletonColor and AppShimmer wraps cleanly', (tester) async {
      const customSkeleton = Color(0xFF123456);
      await tester.pumpWidget(
        wrapApp(
          const AppShimmer(
            child: Skeleton(width: 120, height: 24),
          ),
          coreUiTheme: const CoreUiTheme(skeletonColor: customSkeleton),
        ),
      );

      final container = tester.widget<Container>(find.byType(Container).first);
      final decoration = container.decoration as BoxDecoration;
      expect(decoration.color, customSkeleton);

      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(ShaderMask), findsOneWidget);
    });
  });
}
