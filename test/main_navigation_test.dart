import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:hibir/widgets/main_navigation.dart';
import 'package:hibir/widgets/hibir_glass_components.dart';
import 'package:hibir/constants/theme.dart';
import 'package:hibir/providers/theme_provider.dart';
import 'package:hibir/providers/content_provider.dart';
import 'package:provider/provider.dart';

Widget createNavigationApp({
  Size size = const Size(390, 844),
  TextScaler textScaler = TextScaler.noScaling,
  TextDirection textDirection = TextDirection.ltr,
  bool highContrast = false,
  bool disableAnimations = false,
}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ChangeNotifierProvider(create: (_) => ContentProvider()),
    ],
    child: MaterialApp(
      theme: AppTheme.lightTheme,
      home: MediaQuery(
        data: MediaQueryData(
          size: size,
          padding: const EdgeInsets.only(top: 44, bottom: 34),
          textScaler: textScaler,
          highContrast: highContrast,
          disableAnimations: disableAnimations,
        ),
        child: Directionality(
          textDirection: textDirection,
          child: const MainNavigationScreen(),
        ),
      ),
    ),
  );
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  group('MainNavigationScreen FAB & Navigation Tabs Tests', () {
    testWidgets('Renders 4 navigation tabs and floating action button for More', (tester) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(createNavigationApp());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Verify the 4 primary tabs are present (GlassTabBar renders layered base and indicator)
      expect(find.text('Favorites'), findsWidgets);
      expect(find.text('ObGyn'), findsWidgets);
      expect(find.text('Pediatrics'), findsWidgets);
      expect(find.text('Protocols'), findsWidgets);

      // Verify the FAB is rendered with 'More' label and grid icon
      expect(find.byWidgetPredicate(
        (widget) =>
            widget is HibirGlassActionButton &&
            widget.tooltip == 'Open all modules',
      ), findsOneWidget);
      expect(find.byIcon(Icons.grid_view_rounded), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(HibirGlassActionButton),
          matching: find.text('More'),
        ),
        findsWidgets,
      );
    });

    testWidgets('Bottom bar uses the package liquid indicator without a flat color wash', (tester) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(createNavigationApp());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      final bar = tester.widget<GlassTabBar>(find.byType(GlassTabBar));
      expect(bar.showIndicator, isTrue);
      expect(bar.indicatorColor, isNull);
      expect(bar.enableBlend, isTrue);
    });

    testWidgets('Wide layout places the navigation rail on a liquid glass surface', (tester) async {
      tester.view.physicalSize = const Size(1200, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        createNavigationApp(size: const Size(1200, 900)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.ancestor(of: find.text('Clinical Companion'), matching: find.byType(GlassContainer)), findsOneWidget);
      expect(find.text('Clinical Companion'), findsOneWidget);
      expect(find.text('Primary'), findsOneWidget);
    });


    testWidgets(
      'navigation remains usable with large text, RTL, high contrast and reduced motion',
      (tester) async {
        tester.view.physicalSize = const Size(400, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        await tester.pumpWidget(
          createNavigationApp(
            textScaler: TextScaler.linear(1.8),
            textDirection: TextDirection.rtl,
            highContrast: true,
            disableAnimations: true,
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.text('Favorites'), findsWidgets);
        expect(find.text('ObGyn'), findsWidgets);
        expect(find.text('Pediatrics'), findsWidgets);
        expect(find.text('Protocols'), findsWidgets);
        final moreAction = find.byWidgetPredicate(
          (widget) =>
              widget is HibirGlassActionButton &&
              widget.tooltip == 'Open all modules',
        );
        expect(moreAction, findsOneWidget);
        expect(tester.getTopLeft(moreAction).dx, lessThan(100));
        expect(tester.takeException(), isNull);

        await tester.tap(find.byWidgetPredicate(
          (widget) =>
              widget is HibirGlassActionButton &&
              widget.tooltip == 'Open all modules',
        ));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        expect(find.text('All Modules'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('Tab labels do not have double underline decoration', (tester) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(createNavigationApp());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Inspect Text widgets for tab labels across both base and indicator layers
      final tabLabels = ['Favorites', 'ObGyn', 'Pediatrics', 'Protocols'];
      for (final label in tabLabels) {
        final textFinder = find.text(label);
        expect(textFinder, findsWidgets);
        final Iterable<Text> textWidgets = tester.widgetList<Text>(textFinder);
        for (final textWidget in textWidgets) {
          if (textWidget.style != null && textWidget.style!.decoration != null) {
            expect(textWidget.style!.decoration, isNot(TextDecoration.underline));
            expect(textWidget.style!.decoration, equals(TextDecoration.none));
          }
        }
      }
    });

    testWidgets('Tapping the More FAB opens All Modules sheet', (tester) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(createNavigationApp());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Tap the More FAB
      await tester.tap(
        find.byWidgetPredicate(
          (widget) =>
              widget is HibirGlassActionButton &&
              widget.tooltip == 'Open all modules',
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      // Verify the All Modules sheet is shown
      expect(find.text('All Modules'), findsOneWidget);
      expect(find.text('Internal Medicine'), findsOneWidget);
      expect(find.text('Surgery'), findsOneWidget);
      expect(find.text('History & Calculations Log'), findsOneWidget);
      expect(find.byType(GlassContainer), findsAtLeastNWidgets(1));

      // Close the sheet
      await tester.tap(find.byTooltip('Close'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('All Modules'), findsNothing);
    });

    testWidgets('Dragging the More FAB moves its position on the screen', (tester) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(createNavigationApp());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      final fabFinder = find.byWidgetPredicate(
        (widget) =>
            widget is HibirGlassActionButton &&
            widget.tooltip == 'Open all modules',
      );
      expect(fabFinder, findsOneWidget);

      final initialTopLeft = tester.getTopLeft(fabFinder);

      // Drag FAB up and left
      await tester.drag(fabFinder, const Offset(-100, -150));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      final newTopLeft = tester.getTopLeft(fabFinder);
      expect(newTopLeft.dx, lessThan(initialTopLeft.dx));
      expect(newTopLeft.dy, lessThan(initialTopLeft.dy));

      // Drag it back down and right
      await tester.drag(fabFinder, const Offset(80, 100));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      final finalTopLeft = tester.getTopLeft(fabFinder);
      expect(finalTopLeft.dx, greaterThan(newTopLeft.dx));
      expect(finalTopLeft.dy, greaterThan(newTopLeft.dy));
    });
  });
}
