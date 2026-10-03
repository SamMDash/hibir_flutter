import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:hibir/constants/theme.dart';
import 'package:hibir/widgets/calculator_widgets.dart';
import 'package:hibir/providers/theme_provider.dart';
import 'package:hibir/providers/content_provider.dart';
import 'package:provider/provider.dart';

void main() {
  tearDownAll(() {
    WidgetsBinding.instance.resetTestValues();
  });

  group('AppTheme Design Tokens — Contract Tests', () {
    test('spacing tokens match the HIBIR design system spec', () {
      expect(AppTheme.spaceXs, 4);
      expect(AppTheme.spaceSm, 8);
      expect(AppTheme.spaceMd, 12);
      expect(AppTheme.spaceLg, 16);
      expect(AppTheme.spaceXl, 24);
      expect(AppTheme.spaceXxl, 32);
    });

    test('radius tokens and minTapTarget match accessibility contract', () {
      expect(AppTheme.radiusSm, 8);
      expect(AppTheme.radiusMd, 12);
      expect(AppTheme.radiusLg, 16);
      expect(AppTheme.radiusXl, 24);
      expect(AppTheme.minTapTarget, 48);
    });

    test('specialty indicator colors are locked at their palette values', () {
      expect(AppTheme.obgynColor.value, 0xFFEC4899);
      expect(AppTheme.medicineColor.value, 0xFF3B82F6);
      expect(AppTheme.surgeryColor.value, 0xFFEF4444);
      expect(AppTheme.pediatricsColor.value, 0xFFA855F7);
    });

    test('status colors are stable for badges and banners', () {
      expect(AppTheme.successColor.value, 0xFF10B981);
      expect(AppTheme.warningColor.value, 0xFFF59E0B);
      expect(AppTheme.errorColor.value, 0xFFEF4444);
      expect(AppTheme.infoColor.value, 0xFF1976D2);
    });

    test('lightTheme uses Material3 with a valid scheme and scaffold surface', () {
      final theme = AppTheme.lightTheme;
      final scheme = ColorScheme.fromSeed(
        seedColor: const Color(0xFF1976D2),
        brightness: Brightness.light,
      );

      expect(theme, isNotNull);
      expect(theme.useMaterial3, isTrue);
      expect(theme.colorScheme, isNotNull);
      expect(theme.scaffoldBackgroundColor, scheme.surface);
    });

    test('darkTheme uses Material3 with a valid scheme and scaffold surface', () {
      final theme = AppTheme.darkTheme;
      final scheme = ColorScheme.fromSeed(
        seedColor: const Color(0xFF1976D2),
        brightness: Brightness.dark,
      );

      expect(theme, isNotNull);
      expect(theme.useMaterial3, isTrue);
      expect(theme.colorScheme, isNotNull);
      expect(theme.scaffoldBackgroundColor, scheme.surface);
    });
  });

  group('Liquid Glass Integration — Shell Composition', () {
    testWidgets('Light theme GlassScaffold + GlassAppBar renders title and body', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Builder(
            builder: (context) {
              return GlassScaffold(
                backgroundColor: Theme.of(context).colorScheme.surface,
                appBar: GlassAppBar(
                  title: const Text('Test'),
                  adaptiveBrightness: true,
                ),
                body: const Text('body content'),
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Test'), findsOneWidget);
      expect(find.text('body content'), findsOneWidget);
      expect(find.byType(GlassScaffold), findsOneWidget);
      expect(find.byType(GlassAppBar), findsOneWidget);
    });

    testWidgets('Dark theme GlassScaffold + GlassAppBar renders without errors', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          themeMode: ThemeMode.dark,
          darkTheme: AppTheme.darkTheme,
          home: Builder(
            builder: (context) {
              return GlassScaffold(
                backgroundColor: Theme.of(context).colorScheme.surface,
                appBar: GlassAppBar(
                  title: const Text('Dark Test'),
                  adaptiveBrightness: true,
                ),
                body: const Text('dark body content'),
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Dark Test'), findsOneWidget);
      expect(find.text('dark body content'), findsOneWidget);
      expect(find.byType(GlassScaffold), findsOneWidget);
      expect(find.byType(GlassAppBar), findsOneWidget);
    });
  });

  group('Clinical Content Rule — Opaque Surface Contract', () {
    testWidgets('CalculatorInputField renders inside a plain Card under GlassScaffold', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Builder(
            builder: (context) {
              return GlassScaffold(
                backgroundColor: Theme.of(context).colorScheme.surface,
                appBar: GlassAppBar(
                  title: const Text('Opaque Surface Test'),
                  adaptiveBrightness: true,
                ),
                body: Padding(
                  padding: const EdgeInsets.all(AppTheme.spaceLg),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppTheme.spaceMd),
                      child: CalculatorInputField(
                        controller: controller,
                        label: 'Weight',
                        hintText: 'e.g. 12.5',
                        suffixText: 'kg',
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(GlassScaffold), findsOneWidget);
      expect(find.byType(Card), findsOneWidget);
      expect(find.byType(CalculatorInputField), findsOneWidget);
      expect(find.text('Weight'), findsOneWidget);
      expect(find.text('e.g. 12.5'), findsOneWidget);
      expect(find.text('kg'), findsOneWidget);
    });

    testWidgets('CalculatorActionRow renders with 2 buttons and theme passes through', (tester) async {
      var calculateCount = 0;
      var resetCount = 0;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Builder(
            builder: (context) {
              return GlassScaffold(
                backgroundColor: Theme.of(context).colorScheme.surface,
                appBar: GlassAppBar(
                  title: const Text('Action Row Test'),
                  adaptiveBrightness: true,
                ),
                body: Padding(
                  padding: const EdgeInsets.all(AppTheme.spaceLg),
                  child: CalculatorActionRow(
                    onCalculate: () => calculateCount++,
                    onReset: () => resetCount++,
                  ),
                ),
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      final rowButtons = find.descendant(
        of: find.byType(CalculatorActionRow),
        matching: find.byType(ButtonStyleButton),
      );
      expect(rowButtons, findsNWidgets(2));
      expect(find.text('Calculate'), findsOneWidget);
      expect(find.text('Reset'), findsOneWidget);

      await tester.tap(find.text('Calculate'));
      await tester.tap(find.text('Reset'));
      expect(calculateCount, 1);
      expect(resetCount, 1);
    });
  });

  group('Theme Mode Provider — Accessibility', () {
    testWidgets('ThemeProvider toggles ThemeMode from system to light to dark', (tester) async {
      late ThemeProvider capturedProvider;

      await tester.pumpWidget(
        ChangeNotifierProvider<ThemeProvider>(
          create: (_) {
            final provider = ThemeProvider();
            capturedProvider = provider;
            return provider;
          },
          child: Consumer<ThemeProvider>(
            builder: (context, provider, _) {
              return MaterialApp(
                theme: AppTheme.lightTheme,
                darkTheme: AppTheme.darkTheme,
                themeMode: provider.themeMode,
                home: Scaffold(
                  body: Center(
                    child: Text('mode=${provider.themeMode.name}'),
                  ),
                ),
              );
            },
          ),
        ),
      );
      await tester.pump();

      expect(capturedProvider.themeMode, ThemeMode.system);
      expect(find.text('mode=system'), findsOneWidget);

      capturedProvider.setTheme(ThemeMode.light);
      await tester.pumpAndSettle();
      expect(capturedProvider.themeMode, ThemeMode.light);
      expect(find.text('mode=light'), findsOneWidget);

      capturedProvider.setTheme(ThemeMode.dark);
      await tester.pumpAndSettle();
      expect(capturedProvider.themeMode, ThemeMode.dark);
      expect(find.text('mode=dark'), findsOneWidget);
    });
  });
}
